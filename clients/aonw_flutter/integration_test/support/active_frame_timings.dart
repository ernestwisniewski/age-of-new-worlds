import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'performance_shell.dart';

/// Measures consecutive live frames without the timeline helper's idle flush.
/// Engine timestamps exclude batched warmup timings, including late delivery.
Future<Map<String, dynamic>> measureActiveFrameTimings(
  WidgetTester tester, {
  required int warmupFrames,
  required int timedFrames,
  void Function()? beforeFrame,
}) async {
  final binding = tester.binding;
  final timings = <FrameTiming>[];
  void collect(List<FrameTiming> batch) => timings.addAll(batch);
  binding.addTimingsCallback(collect);
  try {
    final warmupStart = binding.currentSystemFrameTimeStamp.inMicroseconds;
    await checkPerformanceWindow();
    for (var frame = 0; frame < warmupFrames; frame++) {
      beforeFrame?.call();
      await _pumpLiveFrame(tester);
    }
    final start = binding.currentSystemFrameTimeStamp.inMicroseconds;
    for (var frame = 0; frame < timedFrames; frame++) {
      beforeFrame?.call();
      await _pumpLiveFrame(tester);
    }
    final end = binding.currentSystemFrameTimeStamp.inMicroseconds;
    await checkPerformanceWindow();
    for (var attempt = 0; attempt < 40; attempt++) {
      if (timings.isNotEmpty && _vsync(timings.last) >= end) break;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    return summarizeActiveFrameTimings(
      timings,
      warmupStart: warmupStart,
      start: start,
      end: end,
      warmupFrames: warmupFrames,
      timedFrames: timedFrames,
    );
  } finally {
    binding.removeTimingsCallback(collect);
  }
}

Map<String, dynamic> summarizeActiveFrameTimings(
  List<FrameTiming> timings, {
  required int warmupStart,
  required int start,
  required int end,
  required int warmupFrames,
  required int timedFrames,
}) {
  final warmup = timings
      .where((frame) => _vsync(frame) > warmupStart && _vsync(frame) <= start)
      .toList();
  final measured = timings
      .where((frame) => _vsync(frame) > start && _vsync(frame) <= end)
      .toList();
  expect(warmup.length, greaterThanOrEqualTo(warmupFrames));
  expect(measured.length, greaterThanOrEqualTo(timedFrames));
  // The scheduler boundary can fall between rasterized frames. Check the
  // entire delivered batch for coverage, but score only the interval above.
  expect(
    _vsync(timings.last),
    greaterThanOrEqualTo(end),
    reason: 'Missing final raster timing',
  );
  final initial = FrameTimingSummarizer(warmup).summary;
  return {
    ...FrameTimingSummarizer(measured).summary,
    'frame_misses': _misses(measured, start),
    'warmup_frame_misses': _misses(warmup, warmupStart),
    'warmup_frame_count': warmup.length,
    'warmup_worst_build_millis': initial['worst_frame_build_time_millis'],
    'warmup_worst_raster_millis': initial['worst_frame_rasterizer_time_millis'],
  };
}

// Capture phase-local positions after sampling so a late stall is visible
// even when p99 stays low. Match the budget used by FrameTimingSummarizer.
List<Map<String, int>> _misses(List<FrameTiming> frames, int start) => [
  for (final (index, frame) in frames.indexed)
    if (frame.buildDuration > kBuildBudget ||
        frame.rasterDuration > kBuildBudget)
      {
        'frame': index + 1,
        'vsync_offset_micros': _vsync(frame) - start,
        'build_micros': frame.buildDuration.inMicroseconds,
        'raster_micros': frame.rasterDuration.inMicroseconds,
      },
];

int _vsync(FrameTiming timing) =>
    timing.timestampInMicroseconds(FramePhase.vsyncStart);

Future<void> _pumpLiveFrame(WidgetTester tester) async {
  // benchmarkLive only delays a pump. Keep the 60 Hz input cadence, but
  // never count a tick without a frame, even when the GPU stalls at startup.
  await Future.wait<void>([
    tester.binding.endOfFrame,
    tester.pump(const Duration(microseconds: 16667)),
  ]).timeout(
    const Duration(seconds: 5),
    onTimeout: () => throw TestFailure(
      'No live frame arrived within five seconds; check the macOS test window.',
    ),
  );
}

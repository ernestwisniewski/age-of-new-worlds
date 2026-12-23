import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import '../../integration_test/support/active_frame_timings.dart';

void main() {
  test('keeps warm-up stalls and measured misses in separate intervals', () {
    final summary = _summary([
      _frame(10, 500),
      _frame(20, 389),
      _frame(30, 92),
      _frame(40, 4),
      _frame(50, 5),
      _frame(60, 44),
      _frame(70, 600),
    ]);
    expect(summary['warmup_frame_count'], 2);
    expect(summary['warmup_worst_raster_millis'], 389);
    expect(summary['frame_count'], 3);
    expect(summary['worst_frame_rasterizer_time_millis'], 44);
    expect(summary['missed_frame_rasterizer_budget_count'], 1);
    expect(summary['warmup_frame_misses'], [
      {
        'frame': 1,
        'vsync_offset_micros': 10,
        'build_micros': 0,
        'raster_micros': 389000,
      },
      {
        'frame': 2,
        'vsync_offset_micros': 20,
        'build_micros': 0,
        'raster_micros': 92000,
      },
    ]);
    expect(summary['frame_misses'], [
      {
        'frame': 3,
        'vsync_offset_micros': 30,
        'build_micros': 0,
        'raster_micros': 44000,
      },
    ]);
  });

  test('a slow build and raster share a single diagnostic entry', () {
    final summary = _summary([
      _frame(20, 16),
      _frame(30, 1),
      _frame(40, 4, buildMillis: 17),
      _frame(50, 20, buildMillis: 18),
      _frame(60, 16, buildMillis: 16),
    ]);
    expect(summary['warmup_frame_misses'], isEmpty);
    expect(summary['missed_frame_build_budget_count'], 2);
    expect(summary['missed_frame_rasterizer_budget_count'], 1);
    expect(summary['frame_misses'], [
      {
        'frame': 1,
        'vsync_offset_micros': 10,
        'build_micros': 17000,
        'raster_micros': 4000,
      },
      {
        'frame': 2,
        'vsync_offset_micros': 20,
        'build_micros': 18000,
        'raster_micros': 20000,
      },
    ]);
  });

  test('elapsed time cannot replace a missing warm-up frame', () {
    expect(
      () => _summary([_frame(30, 1), _frame(40, 1), _frame(60, 1)]),
      throwsA(isA<TestFailure>()),
    );
  });

  test('a batch can straddle the end without scoring the next frame', () {
    final summary = _summary([
      _frame(20, 1),
      _frame(30, 1),
      _frame(40, 4),
      _frame(50, 5),
      _frame(70, 600),
    ]);
    expect(summary['frame_count'], 2);
    expect(summary['worst_frame_rasterizer_time_millis'], 5);
  });

  test('a fast display cannot hide a delayed final raster timing', () {
    expect(
      () => _summary([
        _frame(20, 1),
        _frame(30, 1),
        _frame(40, 1),
        _frame(50, 1),
      ]),
      throwsA(isA<TestFailure>()),
    );
  });
}

Map<String, dynamic> _summary(List<FrameTiming> timings) =>
    summarizeActiveFrameTimings(
      timings,
      warmupStart: 10,
      start: 30,
      end: 60,
      warmupFrames: 2,
      timedFrames: 2,
    );

FrameTiming _frame(int vsync, int rasterMillis, {int buildMillis = 0}) {
  final built = vsync + buildMillis * 1000;
  final finish = built + rasterMillis * 1000;
  return FrameTiming(
    vsyncStart: vsync,
    buildStart: vsync,
    buildFinish: built,
    rasterStart: built,
    rasterFinish: finish,
    rasterFinishWallTime: finish,
  );
}

import 'package:flutter_test/flutter_test.dart';

import '../../test_live/web/paint_intervals.dart';

void main() {
  test(
    'computes FPS from elapsed time and nearest-rank p95 from distinct paints',
    () {
      final paints = PaintIntervals()
        ..record(0)
        ..record(100000)
        ..reset();
      for (var i = 0; i < 20; i++) {
        paints
          ..record(i * 16000)
          ..record(i * 16000);
      }
      paints.record(344000);
      expect(
        paints.summary(),
        '58.1 paint FPS, p95 16.0 ms, 1/20 gaps >33.33 ms',
      );
    },
  );

  test('rejects missing samples and non-monotonic timestamps', () {
    final paints = PaintIntervals()..record(42);
    expect(paints.summary, throwsStateError);
    expect(() => paints.record(41), throwsStateError);
  });
}

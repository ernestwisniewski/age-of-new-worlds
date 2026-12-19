/// Count unique Flame paints, excluding duplicate paints in a Flutter frame.
final class PaintIntervals {
  final _intervals = <int>[];
  int? _last;

  void reset() {
    _last = null;
    _intervals.clear();
  }

  void record(int micros) {
    final last = _last;
    if (last == micros) return;
    if (last != null) {
      if (micros < last) throw StateError('Frame clock moved backwards');
      _intervals.add(micros - last);
    }
    _last = micros;
  }

  String summary() {
    final n = _intervals.length;
    if (n < 2) throw StateError('Not enough map paints');
    final sorted = _intervals.toList()..sort();
    final elapsed = sorted.reduce((a, b) => a + b);
    final fps = n * 1000000 / elapsed;
    final p95 = sorted[(n * 0.95).ceil() - 1] / 1000;
    final slow = sorted.where((us) => us > 33333).length;
    return '${fps.toStringAsFixed(1)} paint FPS, '
        'p95 ${p95.toStringAsFixed(1)} ms, $slow/$n gaps >33.33 ms';
  }
}

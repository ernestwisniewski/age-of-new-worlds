part of 'research_tree.dart';

final class _ResearchTreeEdges extends CustomPainter {
  _ResearchTreeEdges({
    required this.options,
    required this.bounds,
    required this.path,
    required this.phase,
  }) : super(repaint: phase);

  final List<ResearchOptionView> options;
  final Map<TechnologyIdView, Rect> bounds;
  final ResearchTreePath path;
  final Animation<double> phase;

  @override
  void paint(Canvas canvas, Size size) {
    final byId = {for (final option in options) option.technology: option};
    final selected = <Path>[];
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (final option in options) {
      final active = option.availability == TechnologyAvailabilityView.active;
      for (final parent in option.prerequisites) {
        final complete =
            byId[parent]!.availability == TechnologyAvailabilityView.unlocked;
        final line = _connector(bounds[parent]!, bounds[option.technology]!);
        paint.color = AonwColorTokens.brand.withAlpha(
          active || complete ? 150 : 58,
        );
        canvas.drawPath(line, paint);
        if (path.connects(parent, option.technology)) selected.add(line);
      }
    }
    if (selected.isNotEmpty) _highlight(canvas, selected);
  }

  void _highlight(Canvas canvas, List<Path> selected) {
    final glow = Paint()
      ..color = AonwColorTokens.scienceAccent.withAlpha(102)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.2
      ..strokeCap = StrokeCap.round;
    final line = Paint()
      ..color = AonwColorTokens.scienceAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    for (final connector in selected) {
      final metric = connector.computeMetrics().first;
      for (
        var offset = -20.0 * phase.value;
        offset < metric.length;
        offset += 20
      ) {
        final end = math.min(offset + 12, metric.length);
        if (end <= 0) continue;
        final dash = metric.extractPath(math.max(0, offset), end);
        canvas.drawPath(dash, glow);
        canvas.drawPath(dash, line);
      }
    }
  }

  @override
  bool shouldRepaint(_ResearchTreeEdges oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.path.target != path.target ||
      !identical(oldDelegate.options, options) ||
      !mapEquals(oldDelegate.bounds, bounds);
}

// The horizontal lane for a long connection stays between rows, even when
// several intermediate columns contain nodes. A same-column dependency
// (e.g. Storage → Medicine) goes around the outside of its column.
Path _connector(Rect from, Rect to) {
  final start = from.centerRight;
  final end = to.centerLeft;
  final path = Path()..moveTo(start.dx, start.dy);
  if (from.left == to.left) {
    final x = start.dx + 12;
    return path
      ..lineTo(x, start.dy)
      ..lineTo(x, end.dy)
      ..lineTo(to.right, end.dy);
  }
  if (end.dx - start.dx > from.width) {
    final y = start.dy <= end.dy
        ? from.bottom + _rowGap / 2
        : from.top - _rowGap / 2;
    return path
      ..lineTo(start.dx + 18, start.dy)
      ..lineTo(start.dx + 18, y)
      ..lineTo(end.dx - 18, y)
      ..lineTo(end.dx - 18, end.dy)
      ..lineTo(end.dx, end.dy);
  }
  final x = (start.dx + end.dx) / 2;
  return path
    ..lineTo(x, start.dy)
    ..lineTo(x, end.dy)
    ..lineTo(end.dx, end.dy);
}

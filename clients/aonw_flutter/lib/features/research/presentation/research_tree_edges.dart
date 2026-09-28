part of 'research_tree.dart';

final class _ResearchTreeEdges extends CustomPainter {
  const _ResearchTreeEdges({
    required this.options,
    required this.bounds,
    required this.colors,
    required this.path,
  });

  final List<ResearchOptionView> options;
  final Map<TechnologyIdView, Rect> bounds;
  final ColorScheme colors;
  final ResearchTreePath path;

  @override
  void paint(Canvas canvas, Size size) {
    final byId = {for (final option in options) option.technology: option};
    for (final option in options) {
      for (final parent in option.prerequisites) {
        _drawEdge(canvas, byId[parent]!, option);
      }
    }
  }

  void _drawEdge(
    Canvas canvas,
    ResearchOptionView parent,
    ResearchOptionView option,
  ) {
    final end = bounds[option.technology]!.centerLeft;
    final start = bounds[parent.technology]!.centerRight;
    final middle = (start.dx + end.dx) / 2;
    final highlighted = path.connects(parent.technology, option.technology);
    final complete = parent.availability == TechnologyAvailabilityView.unlocked;
    final blocked =
        option.availability == TechnologyAvailabilityView.lockedByTechnology;
    final paint = Paint()
      ..color = _color(highlighted, complete, blocked)
      ..style = PaintingStyle.stroke
      ..strokeWidth = highlighted ? 3 : 2;
    final curve = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(middle, start.dy, middle, end.dy, end.dx, end.dy);
    if (highlighted && !complete) {
      _drawDashed(canvas, curve, paint);
    } else {
      canvas.drawPath(curve, paint);
    }
    final arrow = Path()
      ..moveTo(end.dx - 7, end.dy - 5)
      ..lineTo(end.dx, end.dy)
      ..lineTo(end.dx - 7, end.dy + 5);
    canvas.drawPath(arrow, paint);
  }

  Color _color(bool highlighted, bool complete, bool blocked) {
    if (!highlighted) {
      return colors.outline.withValues(alpha: path.target == null ? 1 : 0.35);
    }
    if (blocked) return colors.error;
    return complete ? colors.tertiary : colors.primary;
  }

  @override
  bool shouldRepaint(_ResearchTreeEdges oldDelegate) =>
      oldDelegate.colors != colors ||
      oldDelegate.path.target != path.target ||
      !identical(oldDelegate.options, options) ||
      !_sameBounds(oldDelegate.bounds, bounds);
}

void _drawDashed(Canvas canvas, Path path, Paint paint) {
  for (final metric in path.computeMetrics()) {
    for (var offset = 0.0; offset < metric.length; offset += 12) {
      canvas.drawPath(
        metric.extractPath(offset, math.min(offset + 7, metric.length)),
        paint,
      );
    }
  }
}

bool _sameBounds(
  Map<TechnologyIdView, Rect> left,
  Map<TechnologyIdView, Rect> right,
) =>
    left.length == right.length &&
    left.entries.every((entry) => right[entry.key] == entry.value);

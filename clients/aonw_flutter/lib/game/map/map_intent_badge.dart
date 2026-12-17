part of 'map_target_feedback_painter.dart';

// MapIntentMarker from the original client draws a 24 px touch badge
// around an 18 px glyph coordinate system.
void _paintIntentBadge(
  ui.Canvas canvas,
  ui.Offset center,
  MapTargetFeedbackKind kind,
  ui.Color color,
) {
  const size = 24.0;
  final rect = ui.RRect.fromRectAndRadius(
    ui.Rect.fromCenter(center: center, width: size, height: size),
    const ui.Radius.circular(size * .38),
  );
  final glow = ui.Color.lerp(color, MapPalette.unitGoldLight, .68)!;
  canvas
    ..drawRRect(
      ui.RRect.fromRectAndRadius(
        rect.outerRect.inflate(3),
        const ui.Radius.circular(size * .5),
      ),
      ui.Paint()
        ..color = glow.withAlpha(30)
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 4),
    )
    ..drawRRect(
      rect.shift(const ui.Offset(0, 1.5)),
      ui.Paint()..color = MapPalette.intentBadgeShadow,
    )
    ..drawRRect(rect, ui.Paint()..color = MapPalette.intentBadgeFill)
    ..drawRRect(rect, _stroke(MapPalette.intentBadgeBorder, 1.5))
    ..drawRRect(
      rect.deflate(1.4),
      ui.Paint()
        ..color = MapPalette.intentBadgeHighlight
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 1,
    )
    ..save()
    ..translate(center.dx, center.dy)
    ..scale(size / 18);
  _paintGlyph(canvas, kind);
  canvas.restore();
}

void _paintGlyph(ui.Canvas canvas, MapTargetFeedbackKind kind) {
  final stroke = _stroke(MapPalette.intentBadgeGlyph, 1.8);
  switch (kind) {
    case MapTargetFeedbackKind.inspect:
      canvas
        ..drawCircle(const ui.Offset(-1.2, -1.2), 3.8, stroke)
        ..drawLine(const ui.Offset(2, 2), const ui.Offset(5.1, 5.1), stroke);
    case MapTargetFeedbackKind.attack:
      canvas
        ..drawLine(const ui.Offset(-4.2, 0), const ui.Offset(4.2, 0), stroke)
        ..drawLine(const ui.Offset(0, -4.2), const ui.Offset(0, 4.2), stroke)
        ..drawCircle(ui.Offset.zero, 2.7, stroke);
    case MapTargetFeedbackKind.founding || MapTargetFeedbackKind.expansion:
      final roof = ui.Path()
        ..moveTo(-5, -.8)
        ..lineTo(0, -5.4)
        ..lineTo(5, -.8);
      final base = ui.RRect.fromRectAndRadius(
        const ui.Rect.fromLTWH(-3.9, -.7, 7.8, 5.5),
        const ui.Radius.circular(1.2),
      );
      canvas
        ..drawPath(roof, stroke)
        ..drawRRect(base, stroke)
        ..drawLine(const ui.Offset(-5, 5.2), const ui.Offset(5, 5.2), stroke);
    case MapTargetFeedbackKind.workedHex:
      final leaf = _stroke(MapPalette.intentBadgeGlyph, 1.5);
      canvas
        ..drawLine(const ui.Offset(0, 5.2), const ui.Offset(0, -5.7), stroke)
        ..drawLine(const ui.Offset(0, -1.2), const ui.Offset(-4.8, -4.1), leaf)
        ..drawLine(const ui.Offset(0, .9), const ui.Offset(5, -2), leaf)
        ..drawLine(const ui.Offset(0, 3), const ui.Offset(-4.4, .6), leaf);
    case MapTargetFeedbackKind.trade || MapTargetFeedbackKind.worker:
      canvas
        ..drawLine(
          const ui.Offset(-3.5, 2.5),
          const ui.Offset(3.5, -2.5),
          stroke,
        )
        ..drawLine(const ui.Offset(-1.5, 3), const ui.Offset(3.8, 3), stroke);
    case MapTargetFeedbackKind.move:
      canvas
        ..drawLine(const ui.Offset(-5, 0), const ui.Offset(5, 0), stroke)
        ..drawLine(const ui.Offset(2, -3), const ui.Offset(5, 0), stroke)
        ..drawLine(const ui.Offset(2, 3), const ui.Offset(5, 0), stroke);
  }
}

void _paintUnavailable(ui.Canvas canvas, ui.Offset center) {
  final stroke = _stroke(MapPalette.unitDanger.withAlpha(245), 1.8);
  canvas
    ..save()
    ..translate(center.dx, center.dy)
    ..scale(1.4)
    ..drawLine(const ui.Offset(-4.2, -4.2), const ui.Offset(4.2, 4.2), stroke)
    ..drawLine(const ui.Offset(4.2, -4.2), const ui.Offset(-4.2, 4.2), stroke)
    ..restore();
}

// Pending and unverified queries are distinct from an authoritative target.
void _paintStatus(
  ui.Canvas canvas,
  ui.Offset center,
  MapTargetFeedbackStatus status,
) {
  if (status == MapTargetFeedbackStatus.available) return;
  final color = switch (status) {
    MapTargetFeedbackStatus.pending => MapPalette.unitWarning,
    MapTargetFeedbackStatus.blocked => MapPalette.unitDanger,
    MapTargetFeedbackStatus.informational => MapPalette.unitInfo,
    _ => MapPalette.unitGoldLight,
  };
  final stroke = _stroke(color, 2);
  canvas
    ..drawCircle(center, 5.5, ui.Paint()..color = MapPalette.intentBadgeFill)
    ..drawCircle(center, 5.5, stroke)
    ..save()
    ..translate(center.dx, center.dy);
  switch (status) {
    case MapTargetFeedbackStatus.available || MapTargetFeedbackStatus.selected:
      canvas
        ..drawLine(const ui.Offset(-2.5, 0), const ui.Offset(-.5, 2), stroke)
        ..drawLine(const ui.Offset(-.5, 2), const ui.Offset(2.5, -2), stroke);
    case MapTargetFeedbackStatus.blocked:
      canvas.drawLine(const ui.Offset(-3, 3), const ui.Offset(3, -3), stroke);
    case MapTargetFeedbackStatus.pending:
      canvas
        ..drawLine(ui.Offset.zero, const ui.Offset(0, -3), stroke)
        ..drawLine(ui.Offset.zero, const ui.Offset(2, 1), stroke);
    case MapTargetFeedbackStatus.informational:
      canvas
        ..drawCircle(const ui.Offset(0, -2.5), .6, stroke)
        ..drawLine(const ui.Offset(0, 0), const ui.Offset(0, 3), stroke);
  }
  canvas.restore();
}

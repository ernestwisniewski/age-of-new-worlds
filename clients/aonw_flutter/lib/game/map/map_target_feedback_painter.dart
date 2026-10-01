import 'dart:ui' as ui;

import '../../features/map/presentation/map_palette.dart';
import '../../features/map/presentation/map_target_feedback.dart';

/// A shared visual vocabulary for pointer and persistent touch previews.
/// This painter consumes presentation decisions and never inspects game state.
void paintMapTargetFeedback(
  ui.Canvas canvas,
  ui.Path hex,
  ui.Offset center,
  MapTargetFeedbackView feedback,
) {
  final color = _feedbackColor(feedback);
  final stroke = ui.Paint()
    ..color = color
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 2
    ..strokeCap = ui.StrokeCap.round
    ..strokeJoin = ui.StrokeJoin.round;
  canvas
    ..drawPath(hex, ui.Paint()..color = color.withValues(alpha: 0.07))
    ..drawPath(hex, stroke);
  _paintBadge(canvas, center, stroke);
  canvas.save();
  canvas.translate(center.dx, center.dy);
  _paintKind(canvas, stroke, feedback.kind);
  canvas.restore();
  _paintStatus(canvas, center.translate(10, 10), stroke, feedback.status);
}

ui.Color _feedbackColor(MapTargetFeedbackView feedback) {
  if (feedback.status == MapTargetFeedbackStatus.available ||
      feedback.status == MapTargetFeedbackStatus.selected) {
    return switch (feedback.kind) {
      MapTargetFeedbackKind.attack => MapPalette.unitDanger,
      MapTargetFeedbackKind.trade => MapPalette.unitGoldLight,
      _ => _statusColor(feedback.status),
    };
  }
  return _statusColor(feedback.status);
}

ui.Color _statusColor(MapTargetFeedbackStatus status) => switch (status) {
  MapTargetFeedbackStatus.informational => MapPalette.unitInfo,
  MapTargetFeedbackStatus.available => MapPalette.unitSuccess,
  MapTargetFeedbackStatus.selected => MapPalette.unitGoldLight,
  MapTargetFeedbackStatus.pending => MapPalette.unitWarning,
  MapTargetFeedbackStatus.blocked => MapPalette.unitDanger,
};

void _paintBadge(ui.Canvas canvas, ui.Offset center, ui.Paint stroke) {
  final rect = ui.RRect.fromRectAndRadius(
    ui.Rect.fromCenter(center: center, width: 26, height: 26),
    const ui.Radius.circular(8),
  );
  canvas
    ..drawRRect(
      rect.shift(const ui.Offset(0, 2)),
      ui.Paint()..color = MapPalette.intentBadgeShadow,
    )
    ..drawRRect(rect, ui.Paint()..color = MapPalette.intentBadgeFill)
    ..drawRRect(rect, stroke);
}

void _paintKind(ui.Canvas canvas, ui.Paint stroke, MapTargetFeedbackKind kind) {
  switch (kind) {
    case MapTargetFeedbackKind.inspect:
      canvas
        ..drawCircle(const ui.Offset(-1, -1), 4, stroke)
        ..drawLine(const ui.Offset(2, 2), const ui.Offset(6, 6), stroke);
    case MapTargetFeedbackKind.move:
      _paintArrow(canvas, stroke);
    case MapTargetFeedbackKind.attack:
      _paintAttack(canvas, stroke);
    case MapTargetFeedbackKind.founding:
      _paintFounding(canvas, stroke);
    case MapTargetFeedbackKind.expansion:
      _paintExpansion(canvas, stroke);
    case MapTargetFeedbackKind.workedHex:
      _paintWorkedHex(canvas, stroke);
    case MapTargetFeedbackKind.worker:
      _paintWorker(canvas, stroke);
    case MapTargetFeedbackKind.trade:
      _paintTrade(canvas, stroke);
  }
}

void _paintArrow(ui.Canvas canvas, ui.Paint stroke) {
  canvas
    ..drawLine(const ui.Offset(-6, 0), const ui.Offset(6, 0), stroke)
    ..drawLine(const ui.Offset(2, -4), const ui.Offset(6, 0), stroke)
    ..drawLine(const ui.Offset(2, 4), const ui.Offset(6, 0), stroke);
}

void _paintAttack(ui.Canvas canvas, ui.Paint stroke) {
  canvas
    ..drawLine(const ui.Offset(-5, 5), const ui.Offset(5, -5), stroke)
    ..drawLine(const ui.Offset(5, 5), const ui.Offset(-5, -5), stroke)
    ..drawLine(const ui.Offset(-6, 2), const ui.Offset(-2, 6), stroke)
    ..drawLine(const ui.Offset(2, 6), const ui.Offset(6, 2), stroke);
}

void _paintFounding(ui.Canvas canvas, ui.Paint stroke) {
  canvas
    ..drawLine(const ui.Offset(-6, 0), const ui.Offset(0, -5), stroke)
    ..drawLine(const ui.Offset(0, -5), const ui.Offset(6, 0), stroke)
    ..drawRect(const ui.Rect.fromLTRB(-4, 0, 4, 6), stroke)
    ..drawLine(const ui.Offset(0, 3), const ui.Offset(0, 6), stroke);
}

void _paintExpansion(ui.Canvas canvas, ui.Paint stroke) {
  canvas
    ..drawRect(const ui.Rect.fromLTRB(-5, -5, 1, 1), stroke)
    ..drawLine(const ui.Offset(2, 4), const ui.Offset(7, 4), stroke)
    ..drawLine(const ui.Offset(4.5, 1.5), const ui.Offset(4.5, 6.5), stroke);
}

void _paintWorkedHex(ui.Canvas canvas, ui.Paint stroke) {
  canvas
    ..drawLine(const ui.Offset(0, 6), const ui.Offset(0, -6), stroke)
    ..drawLine(const ui.Offset(0, -2), const ui.Offset(-4, -5), stroke)
    ..drawLine(const ui.Offset(0, 1), const ui.Offset(4, -2), stroke)
    ..drawLine(const ui.Offset(0, 3), const ui.Offset(-4, 0), stroke);
}

void _paintWorker(ui.Canvas canvas, ui.Paint stroke) {
  canvas
    ..drawLine(const ui.Offset(-4, 6), const ui.Offset(3, -4), stroke)
    ..drawLine(const ui.Offset(-2, -5), const ui.Offset(6, 0), stroke)
    ..drawLine(const ui.Offset(-2, -5), const ui.Offset(-5, -2), stroke);
}

void _paintTrade(ui.Canvas canvas, ui.Paint stroke) {
  canvas.save();
  canvas.translate(0, -3);
  _paintArrow(canvas, stroke);
  canvas.translate(0, 6);
  canvas.scale(-1, 1);
  _paintArrow(canvas, stroke);
  canvas.restore();
}

void _paintStatus(
  ui.Canvas canvas,
  ui.Offset center,
  ui.Paint stroke,
  MapTargetFeedbackStatus status,
) {
  canvas
    ..drawCircle(center, 5.5, ui.Paint()..color = MapPalette.intentBadgeFill)
    ..drawCircle(center, 5.5, stroke);
  canvas.save();
  canvas.translate(center.dx, center.dy);
  switch (status) {
    case MapTargetFeedbackStatus.available || MapTargetFeedbackStatus.selected:
      canvas
        ..drawLine(const ui.Offset(-2.5, 0), const ui.Offset(-0.5, 2), stroke)
        ..drawLine(const ui.Offset(-0.5, 2), const ui.Offset(2.5, -2), stroke);
    case MapTargetFeedbackStatus.blocked:
      canvas.drawLine(const ui.Offset(-3, 3), const ui.Offset(3, -3), stroke);
    case MapTargetFeedbackStatus.pending:
      canvas
        ..drawLine(ui.Offset.zero, const ui.Offset(0, -3), stroke)
        ..drawLine(ui.Offset.zero, const ui.Offset(2, 1), stroke);
    case MapTargetFeedbackStatus.informational:
      canvas
        ..drawCircle(const ui.Offset(0, -2.5), 0.6, stroke)
        ..drawLine(const ui.Offset(0, 0), const ui.Offset(0, 3), stroke);
  }
  canvas.restore();
}

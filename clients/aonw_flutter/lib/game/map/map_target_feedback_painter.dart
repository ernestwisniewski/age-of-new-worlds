import 'dart:ui' as ui;

import '../../features/map/presentation/map_palette.dart';
import '../../features/map/presentation/map_target_feedback.dart';

part 'map_intent_badge.dart';

final _attackFill = ui.Paint()..color = MapPalette.attackTargetFill;
final _attackHatch = ui.Paint()
  ..color = MapPalette.attackTargetHatch
  ..strokeWidth = 1
  ..style = ui.PaintingStyle.stroke;

/// Legal targets are hatched across the entire tile, below the hover marker.
/// The original board painted these lines before the vertical projection.
void paintAttackTarget(ui.Canvas canvas, ui.Path hex) {
  final bounds = hex.getBounds();
  final center = bounds.center;
  final reach = bounds.width + bounds.height;
  canvas
    ..drawPath(hex, _attackFill)
    ..save()
    ..clipPath(hex);
  for (var shift = 0.0; shift <= bounds.width; shift += 9) {
    canvas.drawLine(
      center.translate(shift - reach, bounds.height),
      center.translate(shift + reach, -bounds.height),
      _attackHatch,
    );
    if (shift > 0) {
      canvas.drawLine(
        center.translate(-shift - reach, bounds.height),
        center.translate(-shift + reach, -bounds.height),
        _attackHatch,
      );
    }
  }
  canvas.restore();
}

/// Uses the legacy board's hover glyphs. All availability information comes
/// from the recipient's current queries, including rejected and pending moves.
void paintMapTargetFeedback(
  ui.Canvas canvas,
  ui.Path hex,
  ui.Offset center,
  MapTargetFeedbackView feedback, {
  ui.Color? actorColor,
  double inspectionPulse = 0,
}) {
  final kind = feedback.kind;
  final status = feedback.status;
  if (kind == MapTargetFeedbackKind.move) {
    if (status == MapTargetFeedbackStatus.blocked) {
      _paintUnavailable(canvas, center);
      return;
    }
    if (status == MapTargetFeedbackStatus.available ||
        status == MapTargetFeedbackStatus.selected) {
      _paintMoveTarget(canvas, hex, center);
      return;
    }
  }

  final color = _feedbackColor(feedback, actorColor);
  _paintHoverHex(canvas, hex, feedback, color);
  _paintIntentBadge(
    canvas,
    center,
    kind,
    color,
    size: kind == MapTargetFeedbackKind.inspect ? 24 + 2 * inspectionPulse : 24,
  );
  if (kind != MapTargetFeedbackKind.inspect) {
    _paintStatus(canvas, center.translate(10, 10), status);
  }
}

void _paintHoverHex(
  ui.Canvas canvas,
  ui.Path hex,
  MapTargetFeedbackView feedback,
  ui.Color color,
) {
  final inspect = feedback.kind == MapTargetFeedbackKind.inspect;
  final attack =
      feedback.kind == MapTargetFeedbackKind.attack &&
      feedback.status == MapTargetFeedbackStatus.available;
  if (!inspect) {
    canvas.drawPath(
      hex,
      ui.Paint()
        ..color = attack ? MapPalette.attackHoverFill : color.withAlpha(90),
    );
  }
  canvas
    ..drawPath(
      hex,
      _stroke(
        attack
            ? MapPalette.attackHoverGlow
            : color.withAlpha(inspect ? 60 : 90),
        5,
      )..strokeCap = ui.StrokeCap.butt,
    )
    ..drawPath(
      hex,
      _stroke(
        attack
            ? MapPalette.attackHoverLine
            : color.withAlpha(inspect ? 180 : 220),
        2.8,
      ),
    );
}

ui.Color _feedbackColor(MapTargetFeedbackView feedback, ui.Color? actorColor) {
  switch (feedback.status) {
    case MapTargetFeedbackStatus.informational:
      return MapPalette.unitInfo;
    case MapTargetFeedbackStatus.pending:
      return MapPalette.unitWarning;
    case MapTargetFeedbackStatus.blocked:
      return MapPalette.unitDanger;
    case MapTargetFeedbackStatus.available || MapTargetFeedbackStatus.selected:
      return _kindColor(feedback.kind, actorColor);
  }
}

ui.Color _kindColor(MapTargetFeedbackKind kind, ui.Color? actorColor) =>
    switch (kind) {
      MapTargetFeedbackKind.attack => MapPalette.unitDanger,
      MapTargetFeedbackKind.trade ||
      MapTargetFeedbackKind.expansion => MapPalette.unitGold,
      MapTargetFeedbackKind.founding => actorColor ?? MapPalette.unitGoldLight,
      MapTargetFeedbackKind.workedHex => MapPalette.unitSuccess,
      MapTargetFeedbackKind.move => MapPalette.roadMarking,
      _ => MapPalette.unitInfo,
    };

ui.Paint _stroke(ui.Color color, double width) => ui.Paint()
  ..color = color
  ..style = ui.PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = ui.StrokeCap.round
  ..strokeJoin = ui.StrokeJoin.round;

void _paintMoveTarget(ui.Canvas canvas, ui.Path hex, ui.Offset center) {
  canvas
    ..drawPath(
      hex,
      _stroke(MapPalette.moveHoverGlow, 5)
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 2.8),
    )
    ..drawPath(hex, _stroke(MapPalette.roadMarking, 2))
    ..drawCircle(
      center,
      7,
      ui.Paint()
        ..color = MapPalette.moveHoverHalo
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 4),
    )
    ..drawCircle(center, 3.2, ui.Paint()..color = MapPalette.roadMarking);
}

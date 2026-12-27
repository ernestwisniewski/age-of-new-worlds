part of 'map_selection_layer.dart';

final _moveBacking = _moveStroke(MapPalette.moveTargetBacking, 4.8);
final _moveAccent = _moveStroke(MapPalette.moveTargetTick, 2.4);
final _withdrawalBacking = _moveStroke(MapPalette.withdrawalBacking, 6);
final _withdrawalAccent = _moveStroke(MapPalette.withdrawalTarget, 3);
final _blockedBacking = ui.Paint()..color = MapPalette.unitBackground;
final _blockedRim = _moveStroke(MapPalette.foreignUnit, 1.8);

ui.Paint _moveStroke(ui.Color color, double width) => ui.Paint()
  ..color = color
  ..style = ui.PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = ui.StrokeCap.round
  ..strokeJoin = ui.StrokeJoin.round;

/// One path for the whole query. Inset corners leave the terrain, resources
/// and the continuous selection and hover outlines unobstructed.
ui.Path? _moveTargetTicks(
  MapStaticRenderCache cache,
  List<MapHexCoordinate> targets,
  Set<MapHexCoordinate> withdrawals,
) {
  if (targets.length == withdrawals.length) return null;
  final path = ui.Path();
  for (final target in targets) {
    if (withdrawals.contains(target)) continue;
    final corners = mapProjectedTopFaceCorners(cache, target, scale: .76);
    for (var i = 0; i < corners.length; i++) {
      final corner = _boardPoint(corners[i]);
      final before = _boardPoint(corners[(i - 1) % corners.length]);
      final after = _boardPoint(corners[(i + 1) % corners.length]);
      final start = ui.Offset.lerp(corner, before, .18)!;
      final end = ui.Offset.lerp(corner, after, .18)!;
      path
        ..moveTo(start.dx, start.dy)
        ..lineTo(corner.dx, corner.dy)
        ..lineTo(end.dx, end.dy);
    }
  }
  return path;
}

/// A continuous rim and a check along its lower edge distinguish a withdrawal
/// from an ordinary move even without color. Keep the center free for hover.
ui.Path? _withdrawalMarkers(
  MapStaticRenderCache cache,
  Set<MapHexCoordinate> targets,
) {
  if (targets.isEmpty) return null;
  final path = ui.Path();
  for (final target in targets) {
    final center = _boardPoint(mapProjectedTopFaceCenter(cache, target));
    path
      ..addPath(_boardPath(cache, target, scale: .76), ui.Offset.zero)
      ..moveTo(center.dx - 8, center.dy + 22)
      ..lineTo(center.dx - 2, center.dy + 31)
      ..lineTo(center.dx + 8, center.dy + 15);
  }
  return path;
}

void _paintMoveMarkers(ui.Canvas canvas, ui.Path? ticks, ui.Path? withdrawals) {
  if (ticks != null) {
    canvas
      ..drawPath(ticks, _moveBacking)
      ..drawPath(ticks, _moveAccent);
  }
  if (withdrawals != null) {
    canvas
      ..drawPath(withdrawals, _withdrawalBacking)
      ..drawPath(withdrawals, _withdrawalAccent);
  }
}

void _paintBlockedBacking(ui.Canvas canvas, ui.Offset center) {
  final marker = ui.Rect.fromCenter(
    center: center,
    width: 24,
    height: 21 / _perspective,
  );
  canvas
    ..drawOval(marker, _blockedBacking)
    ..drawOval(marker, _blockedRim);
}

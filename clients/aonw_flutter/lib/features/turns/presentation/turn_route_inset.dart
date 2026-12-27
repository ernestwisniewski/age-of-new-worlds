import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/geometry/odd_q_flat_top_geometry.dart';
import '../../map/presentation/map_palette.dart';
import '../../map/read_model/map_scene.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import 'turn_route_alternative.dart';
import 'turn_route_monitor.dart';

/// The old and proposed orders share the same scale. Only the engine knows
/// the path of a prospective merchant journey, so show its city alone.
final class TurnRouteInset extends StatelessWidget {
  const TurnRouteInset({
    required this.scene,
    required this.risk,
    required this.alternative,
    super.key,
  });

  final MapScene scene;
  final TurnRouteRisk risk;
  final TurnRouteAlternative alternative;

  @override
  Widget build(BuildContext context) {
    final unit = risk.unit;
    final order = (unit.queuedRoute ?? unit.merchantRoute)!;
    final start = order.stepTurns.indexOf(1);
    // A warning names a turn. Only the last tile for that turn is a stop.
    final danger = <MapHexCoordinate>{};
    for (final turn in {risk.promise?.turn, risk.threatTurn}.nonNulls) {
      final index = order.stepTurns.lastIndexOf(turn - scene.player.turn + 1);
      if (index > start) danger.add(order.steps[index].coordinate);
    }
    return Semantics(
      image: true,
      label: context.aonwL10n.saferRouteMapKey,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AonwRadii.panel),
        child: ColoredBox(
          color: AonwColorTokens.background,
          child: CustomPaint(
            key: const ValueKey('turn-route-inset'),
            size: const Size(double.infinity, 102),
            painter: _RoutesPainter(
              scene,
              danger,
              [for (final step in order.steps.skip(start)) step.coordinate],
              [
                if (alternative.route case final route?)
                  for (final step in route.steps) step.coordinate
                else
                  alternative.target,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _RoutesPainter extends CustomPainter {
  _RoutesPainter(this.scene, this.danger, this.current, this.proposed);

  final Set<MapHexCoordinate> danger;

  final MapScene scene;
  final List<MapHexCoordinate> current;
  final List<MapHexCoordinate> proposed;
  static const _grid = AonwOddQFlatTopGeometry(cols: 1, rows: 1);

  Offset _center(MapHexCoordinate hex) {
    final point = _grid.center(hex);
    return Offset(point.x, point.y);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final hexes = {...current, ...proposed};
    var bounds = Rect.fromPoints(_center(current.first), _center(current.last));
    for (final hex in hexes) {
      final center = _center(hex);
      bounds = bounds.expandToInclude(Rect.fromPoints(center, center));
    }
    final scale = math.min(
      21.0,
      math.min(
        size.width / (bounds.width + 2.5),
        size.height / (bounds.height + 2.5),
      ),
    );
    final offset = size.center(Offset.zero) - bounds.center * scale;
    Offset position(MapHexCoordinate hex) => offset + _center(hex) * scale;

    _terrain(canvas, size, offset, scale);
    const old = AonwColorTokens.warning;
    const next = MapPalette.withdrawalTarget;
    _line(canvas, current.map(position), old, 4);
    _line(canvas, proposed.map(position), next, 2.5);
    _marker(canvas, position(current.first), MapPalette.route, 4);
    _marker(canvas, position(current.last), old, 7);
    _marker(canvas, position(proposed.last), next, 5);
    for (final stop in danger) {
      _warning(canvas, position(stop));
    }
  }

  void _terrain(Canvas canvas, Size size, Offset offset, double scale) {
    // Limit work for transcontinental routes regardless of map dimensions.
    if (scale < 4) return;
    final corner = _grid.hexAt((x: -offset.dx / scale, y: -offset.dy / scale));
    final cols = (size.width / scale / 1.5).ceil() + 2;
    final rows =
        (size.height / scale / AonwOddQFlatTopGeometry.sqrt3).ceil() + 2;
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final point = _grid.corner((col: 0, row: 0), i);
      final vertex = Offset(point.x, point.y) * (scale - 0.6);
      if (i == 0) {
        path.moveTo(vertex.dx, vertex.dy);
      } else {
        path.lineTo(vertex.dx, vertex.dy);
      }
    }
    path.close();
    final fill = Paint();
    for (var col = corner.col - 1; col <= corner.col + cols; col++) {
      for (var row = corner.row - 1; row <= corner.row + rows; row++) {
        final hex = (col: col, row: row);
        if (!scene.map.contains(hex) ||
            scene.player.fog.visibilityAt(hex) !=
                MapFogVisibilityView.visible) {
          continue;
        }
        final terrain = scene.map.tileAt(hex)!.displayTerrain;
        fill.color = MapPalette.terrain(terrain).withAlpha(145);
        canvas.drawPath(path.shift(offset + _center(hex) * scale), fill);
      }
    }
  }

  void _line(
    Canvas canvas,
    Iterable<Offset> points,
    Color color,
    double width,
  ) {
    final path = Path()..addPolygon(points.toList(), false);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      path,
      pen
        ..color = MapPalette.selectionBacking
        ..strokeWidth = width + 2,
    );
    canvas.drawPath(
      path,
      pen
        ..color = color
        ..strokeWidth = width,
    );
  }

  void _warning(Canvas canvas, Offset point) {
    final ink = Paint()..color = AonwColorTokens.background;
    canvas.drawCircle(point, 9, ink);
    canvas.drawCircle(point, 7.5, Paint()..color = AonwColorTokens.warning);
    canvas.drawLine(
      point - const Offset(0, 4),
      point + const Offset(0, 1),
      ink
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(point + const Offset(0, 4), 1.2, ink);
  }

  void _marker(Canvas canvas, Offset point, Color color, double radius) {
    final fill = Paint()..color = AonwColorTokens.background;
    canvas.drawCircle(point, radius + 1.5, fill);
    canvas.drawCircle(point, radius, fill..color = color);
    canvas.drawCircle(
      point,
      radius * 0.45,
      fill..color = AonwColorTokens.background,
    );
  }

  @override
  bool shouldRepaint(_RoutesPainter oldDelegate) =>
      scene != oldDelegate.scene ||
      danger != oldDelegate.danger ||
      current != oldDelegate.current ||
      proposed != oldDelegate.proposed;
}

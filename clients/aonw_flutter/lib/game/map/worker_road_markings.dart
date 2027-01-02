part of 'worker_infrastructure_layer.dart';

enum _RoadStroke { road, dashes, link, blockade, damage }

final _damagePaints = [
  _roadPaint(MapPalette.roadEdge, 7),
  _roadPaint(MapPalette.roadDamage, 3.5),
];

final _roadPasses = [
  (_RoadStroke.road, _roadPaint(MapPalette.roadEdge, 9)),
  (_RoadStroke.road, _roadPaint(MapPalette.roadAsphalt, 7)),
  (_RoadStroke.dashes, _roadPaint(MapPalette.roadMarking, 1.5)),
  (_RoadStroke.link, _roadPaint(MapPalette.roadConnected, 2.5)),
  (_RoadStroke.blockade, _roadPaint(MapPalette.roadEdge, 5)),
  (_RoadStroke.blockade, _roadPaint(MapPalette.roadBlockade, 3)),
  for (final paint in _damagePaints) (_RoadStroke.damage, paint),
];

ui.Paint _roadPaint(ui.Color color, double width) => ui.Paint()
  ..color = color
  ..strokeWidth = width
  ..strokeCap = ui.StrokeCap.round
  ..style = ui.PaintingStyle.stroke
  ..isAntiAlias = true;

/// Keep the original road surface beneath all markings. The engine supplies
/// connectivity, so adjacent foreign roads never extend an owned link.
final class _RoadPaths {
  final regions = MapPathRegionBuilder<_RoadStroke>(padding: 10);
  final roadPath = ui.Path();
  final markingPath = ui.Path();

  // Keep the broken line below the unit and improvement sprites. It is
  // independent of the road edges, including on an isolated damaged hex.
  void addDamage(ui.Offset center) {
    final x = center.dx;
    final y = center.dy + 37;
    final fracture = ui.Path()
      ..moveTo(x - 15, y)
      ..lineTo(x - 7, y)
      ..moveTo(x + 2, y - 7)
      ..lineTo(x - 2, y)
      ..lineTo(x + 2, y)
      ..lineTo(x - 2, y + 7)
      ..moveTo(x + 7, y)
      ..lineTo(x + 15, y);
    regions.add(_RoadStroke.damage, fracture);
  }

  void add(
    ui.Offset start,
    ui.Offset end,
    RoadNetworkStatusView? source,
    RoadNetworkStatusView? target, {
    bool ownCity = false,
  }) {
    final road = ui.Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);
    roadPath.addPath(road, ui.Offset.zero);
    regions.add(_RoadStroke.road, road);
    if (source == RoadNetworkStatusView.blockaded ||
        target == RoadNetworkStatusView.blockaded) {
      _barrier(start, end, source == RoadNetworkStatusView.blockaded);
    } else if (source == RoadNetworkStatusView.connected &&
        (target == RoadNetworkStatusView.connected || ownCity)) {
      regions.add(_RoadStroke.link, road);
    } else {
      final marking = ui.Path();
      _addDashedLine(marking, start, end);
      markingPath.addPath(marking, ui.Offset.zero);
      regions.add(_RoadStroke.dashes, marking);
    }
  }

  // Put paired crossbars near the hex boundary, clear of the occupying sprite.
  void _barrier(ui.Offset start, ui.Offset end, bool blockedAtStart) {
    final delta = end - start;
    if (delta.distance == 0) return;
    final along = delta / delta.distance;
    final across = ui.Offset(-along.dy, along.dx) * 6;
    final center = start + delta * (blockedAtStart ? 0.41 : 0.59);
    final bars = ui.Path();
    for (final point in [center - along * 3, center + along * 3]) {
      bars
        ..moveTo(point.dx - across.dx, point.dy - across.dy)
        ..lineTo(point.dx + across.dx, point.dy + across.dy);
    }
    regions.add(_RoadStroke.blockade, bars);
  }

  static void _addDashedLine(ui.Path path, ui.Offset start, ui.Offset end) {
    const dashLength = 6.0;
    const gapLength = 5.0;
    final delta = end - start;
    final length = delta.distance;
    if (length == 0) return;
    final direction = delta / length;
    for (var offset = 0.0; offset < length; offset += dashLength + gapLength) {
      final finish = math.min(offset + dashLength, length);
      final dashStart = start + direction * offset;
      final dashEnd = start + direction * finish;
      path
        ..moveTo(dashStart.dx, dashStart.dy)
        ..lineTo(dashEnd.dx, dashEnd.dy);
    }
  }
}

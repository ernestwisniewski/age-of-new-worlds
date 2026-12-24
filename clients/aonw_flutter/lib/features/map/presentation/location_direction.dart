import 'dart:math' as math;

import '../../../l10n/l10n.dart';
import '../read_model/map_view.dart';
import 'geometry/odd_q_flat_top_geometry.dart';

/// Nearest compass point in map space. The odd column offset matters even
/// when two tiles have the same row. Only the centers, not map bounds, matter.
String locationDirection(
  AonwLocalizations l10n,
  MapHexCoordinate origin,
  MapHexCoordinate target,
) {
  if (origin == target) return l10n.locationDirection('here');
  const grid = AonwOddQFlatTopGeometry(cols: 1, rows: 1);
  const clockwise = [
    'east',
    'southEast',
    'south',
    'southWest',
    'west',
    'northWest',
    'north',
    'northEast',
  ];
  final from = grid.center(origin);
  final to = grid.center(target);
  final angle = math.atan2(to.y - from.y, to.x - from.x);
  final octant = (angle / (math.pi / 4)).round() % clockwise.length;
  return l10n.locationDirection(clockwise[octant]);
}

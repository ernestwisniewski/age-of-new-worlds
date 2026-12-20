import 'dart:ui';

import '../../read_model/map_view.dart';
import '../camera/map_viewport_projection.dart';
import '../geometry/odd_q_flat_top_geometry.dart';

Path aonwHexPath(
  AonwOddQFlatTopGeometry geometry,
  MapHexCoordinate coordinate,
) {
  final first = geometry.corner(coordinate, 0);
  final path = Path()..moveTo(first.x, first.y);
  for (var corner = 1; corner < 6; corner++) {
    final point = geometry.corner(coordinate, corner);
    path.lineTo(point.x, point.y);
  }
  return path..close();
}

Path aonwMapClipPath(
  MapView map,
  AonwOddQFlatTopGeometry geometry, {
  bool translateToOrigin = false,
}) {
  final bounds = geometry.bounds;
  final offset = translateToOrigin ? Offset(-bounds.x, -bounds.y) : Offset.zero;
  final path = Path();
  for (final tile in map.tiles) {
    path.addPath(aonwHexPath(geometry, tile.coordinate), offset);
  }
  return path;
}

Path aonwProjectedHexPath(
  MapViewportProjection projection,
  MapHexCoordinate coordinate,
) {
  final first = projection.hexCorner(coordinate, 0);
  final path = Path()..moveTo(first.x, first.y);
  for (var corner = 1; corner < 6; corner++) {
    final point = projection.hexCorner(coordinate, corner);
    path.lineTo(point.x, point.y);
  }
  return path..close();
}

Path aonwProjectedMapClipPath(MapView map, MapViewportProjection projection) {
  final path = Path();
  for (final tile in map.tiles) {
    path.addPath(
      aonwProjectedHexPath(projection, tile.coordinate),
      Offset.zero,
    );
  }
  return path;
}

/// Trace only the outer edges of a complete odd-q rectangle, clockwise.
/// The stagger between columns connects each pair of horizontal edges.
Path aonwProjectedRegionOutline(
  MapViewportProjection projection, {
  required int firstCol,
  required int firstRow,
  required int lastCol,
  required int lastRow,
}) {
  final points = <Offset>[];
  void corner(int col, int row, int index) {
    final point = projection.hexCorner((col: col, row: row), index);
    points.add(Offset(point.x, point.y));
  }

  for (var col = firstCol; col <= lastCol; col++) {
    corner(col, firstRow, 4);
    corner(col, firstRow, 5);
  }
  for (var row = firstRow; row <= lastRow; row++) {
    corner(lastCol, row, 0);
    if (row < lastRow) corner(lastCol, row, 1);
  }
  for (var col = lastCol; col >= firstCol; col--) {
    corner(col, lastRow, 1);
    corner(col, lastRow, 2);
  }
  for (var row = lastRow; row >= firstRow; row--) {
    corner(firstCol, row, 3);
    if (row > firstRow) corner(firstCol, row, 4);
  }
  return Path()..addPolygon(points, true);
}

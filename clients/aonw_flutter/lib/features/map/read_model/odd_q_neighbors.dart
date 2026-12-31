import 'map_view.dart';

/// Odd-q adjacency is independent of the renderer's dimensions and zoom.
List<MapHexCoordinate> oddQNeighbors(MapHexCoordinate hex) {
  final offsets = hex.col.isOdd ? _oddNeighborOffsets : _evenNeighborOffsets;
  return List.unmodifiable([
    for (final offset in offsets)
      (col: hex.col + offset.$1, row: hex.row + offset.$2),
  ]);
}

const _evenNeighborOffsets = <(int, int)>[
  (1, -1),
  (1, 0),
  (0, 1),
  (-1, 0),
  (-1, -1),
  (0, -1),
];
const _oddNeighborOffsets = <(int, int)>[
  (1, 0),
  (1, 1),
  (0, 1),
  (-1, 1),
  (-1, 0),
  (0, -1),
];

/// Hex distance after converting odd-q offsets to axial coordinates.
int oddQDistance(MapHexCoordinate from, MapHexCoordinate to) {
  final dq = to.col - from.col;
  final dr = (to.row - to.col ~/ 2) - (from.row - from.col ~/ 2);
  return (dq.abs() + dr.abs() + (dq + dr).abs()) ~/ 2;
}

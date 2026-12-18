part of 'static_map_layers.dart';

final class MapTerrainRegion {
  MapTerrainRegion(this.clip, List<(MapTerrain, ui.Path)> tiles)
    : _tiles = List.unmodifiable(tiles),
      bounds = clip.intersect(
        tiles
            .map((tile) => tile.$2.getBounds())
            .reduce((left, right) => left.expandToInclude(right))
            .inflate(5),
      );

  final List<(MapTerrain, ui.Path)> _tiles;
  final ui.Rect bounds;
  final ui.Rect clip;

  ui.Picture _record(Map<MapTerrain, ui.Paint> paints) {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    for (final (terrain, path) in _tiles) {
      canvas.drawPath(path, paints[terrain]!);
    }
    return recorder.endRecording();
  }
}

List<MapTerrainRegion> _buildTerrainRegions(
  MapView map,
  Map<MapHexCoordinate, ui.Path> tilePaths,
) {
  const span = 512.0;
  final regions = <(int, int), List<(MapTerrain, ui.Path)>>{};
  // The archived renderer paints one hex at a time in increasing center Y.
  // Keep the shared edge antialiased even on uniform terrain and batch
  // recorded drawing commands instead of merging neighboring polygons.
  int line(MapTileView tile) =>
      tile.coordinate.row * 2 + tile.coordinate.col % 2;
  final tiles = map.tiles.toList()..sort((a, b) => line(a).compareTo(line(b)));
  for (final tile in tiles) {
    final path = tilePaths[tile.coordinate]!;
    // Retain complete neighboring hexes for antialiasing at the minimum zoom.
    final bounds = path.getBounds().inflate(5);
    for (
      var x = (bounds.left / span).floor();
      x <= (bounds.right / span).floor();
      x++
    ) {
      for (
        var y = (bounds.top / span).floor();
        y <= (bounds.bottom / span).floor();
        y++
      ) {
        (regions[(x, y)] ??= []).add((tile.displayTerrain, path));
      }
    }
  }
  return List.unmodifiable([
    for (final entry in regions.entries)
      MapTerrainRegion(
        ui.Rect.fromLTWH(entry.key.$1 * span, entry.key.$2 * span, span, span),
        entry.value,
      ),
  ]);
}

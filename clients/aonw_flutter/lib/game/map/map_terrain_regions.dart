part of 'static_map_layers.dart';

// One logical pixel in map coordinates at the minimum 0.2× zoom.
const _terrainBleed = 5.0;

final class MapTerrainRegion {
  MapTerrainRegion(this.clip, List<(MapTerrain, ui.Path)> tiles)
    : _tiles = List.unmodifiable(tiles),
      bounds = clip.intersect(
        tiles
            .map((tile) => tile.$2.getBounds())
            .reduce((left, right) => left.expandToInclude(right))
            .inflate(_terrainBleed),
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
  // Only the antialias margin extends past the map origin. Keep it in the
  // first region so a clip snapped to a half pixel cannot cut the coast.
  double start(int index) => index == 0 ? -_terrainBleed : index * span;

  final regions = <(int, int), List<(MapTerrain, ui.Path)>>{};
  // The archived renderer paints one hex at a time in increasing center Y.
  // Keep the shared edge antialiased even on uniform terrain and batch
  // recorded drawing commands instead of merging neighboring polygons.
  int line(MapTileView tile) =>
      tile.coordinate.row * 2 + tile.coordinate.col % 2;
  final tiles = map.tiles.toList()..sort((a, b) => line(a).compareTo(line(b)));
  for (final tile in tiles) {
    final path = tilePaths[tile.coordinate]!;
    // Truncation includes the small negative margin in region zero.
    final bounds = path.getBounds().inflate(_terrainBleed);
    for (var x = bounds.left ~/ span; x <= bounds.right ~/ span; x++) {
      for (var y = bounds.top ~/ span; y <= bounds.bottom ~/ span; y++) {
        (regions[(x, y)] ??= []).add((tile.displayTerrain, path));
      }
    }
  }
  return List.unmodifiable([
    for (final entry in regions.entries)
      MapTerrainRegion(
        ui.Rect.fromLTRB(
          start(entry.key.$1),
          start(entry.key.$2),
          (entry.key.$1 + 1) * span,
          (entry.key.$2 + 1) * span,
        ),
        entry.value,
      ),
  ]);
}

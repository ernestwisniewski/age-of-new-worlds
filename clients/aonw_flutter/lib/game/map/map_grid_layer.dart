part of 'static_map_layers.dart';

// Match HexTileGeometryLayout in aonw. Shared edges belong to the higher
// tile, and on level ground only the three lower edges are painted.
MapPathRegions<int> _gridRegions(
  MapView map,
  MapViewportProjection projection,
) {
  final regions = MapPathRegionBuilder<int>(
    padding: 5 / MapViewportProjection.perspectiveY,
    regionHeight:
        MapPathRegionBuilder.span / MapViewportProjection.perspectiveY,
  );
  for (final tile in map.tiles) {
    final coordinate = tile.coordinate;
    final neighbors = projection.geometry.neighbors(coordinate);
    final paths = <int, ui.Path>{};
    for (var edge = 0; edge < 6; edge++) {
      final neighbor = map.tileAt(neighbors[(edge + 1) % 6]);
      final delta = tile.height - (neighbor?.height ?? 0);
      if (neighbor != null && !_ownsEdge(edge, delta)) continue;
      final key = edge < 3 && delta > 0 ? edge + 1 : 0;
      final a = projection.hexCorner(coordinate, edge);
      final b = projection.hexCorner(coordinate, (edge + 1) % 6);
      (paths[key] ??= ui.Path())
        ..moveTo(a.x, a.y / MapViewportProjection.perspectiveY)
        ..lineTo(b.x, b.y / MapViewportProjection.perspectiveY);
    }
    paths.forEach(regions.add);
  }
  return regions.build();
}

bool _ownsEdge(int edge, int delta) => delta > 0 || (delta == 0 && edge < 3);

final class MapGridLayerComponent extends Component with HasVisibility {
  MapGridLayerComponent() : super(priority: 20) {
    isVisible = false;
  }

  final _paint = ui.Paint()
    ..color = MapPalette.grid
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 0.8;
  final _wallFills = [
    (
      0,
      ui.Paint()
        ..color = MapPalette.elevationWallRight
        ..isAntiAlias = false,
    ),
    (
      1,
      ui.Paint()
        ..color = MapPalette.elevationWallBottom
        ..isAntiAlias = false,
    ),
    (
      2,
      ui.Paint()
        ..color = MapPalette.elevationWallLeft
        ..isAntiAlias = false,
    ),
  ];
  var _graphicWalls = false;
  bool useTileSurface = false;
  MapStaticRenderCache? _cache;
  var _cacheUpdateCount = 0;
  var _gridVisible = false;
  var _renderedRegionCount = 0;
  late final _grid = [for (var index = 0; index < 4; index++) (index, _paint)];
  late final _rims = [
    for (final (face, fill) in _wallFills)
      (
        face + 1,
        ui.Paint()
          ..color = fill.color
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = _paint.strokeWidth,
      ),
  ];
  late final _gridAndRims = [(0, _paint), ..._rims];

  @visibleForTesting
  int get debugRenderedRegionCount => _renderedRegionCount;

  @visibleForTesting
  int get debugCacheUpdateCount => _cacheUpdateCount;

  @visibleForTesting
  bool get debugGridVisible => _gridVisible;

  @visibleForTesting
  MapStaticRenderIdentity? get debugIdentity => _cache?.identity;

  bool setGridVisible(bool visible) {
    if (_gridVisible == visible) return false;
    _gridVisible = visible;
    _updateVisibility();
    return true;
  }

  bool setGraphicWalls(bool visible) {
    if (_graphicWalls == visible) return false;
    _graphicWalls = visible;
    _updateVisibility();
    return true;
  }

  void applyCache(MapStaticRenderCache cache) {
    if (_cache?.identity == cache.identity) return;
    _cache = cache;
    _cacheUpdateCount += 1;
    _updateVisibility();
  }

  void clearCache() {
    _cache = null;
    isVisible = false;
  }

  void _updateVisibility() {
    isVisible = _cache != null && (_gridVisible || _graphicWalls);
  }

  @override
  void render(ui.Canvas canvas) {
    _renderedRegionCount = 0;
    final cache = _cache;
    if (cache == null || !isVisible) return;
    canvas.save();
    if (useTileSurface) {
      canvas.translate(0, MapViewportProjection.topFaceOffsetY);
    }
    if (_graphicWalls) {
      renderMapPathRegions(canvas, cache.elevationWallRegions, _wallFills);
    }
    // The original HexGrid scaled the whole canvas, including stroke widths.
    canvas.scale(1, MapViewportProjection.perspectiveY);
    _renderedRegionCount = renderMapPathRegions(
      canvas,
      cache.gridRegions,
      _graphicWalls ? (_gridVisible ? _gridAndRims : _rims) : _grid,
    );
    canvas.restore();
  }
}

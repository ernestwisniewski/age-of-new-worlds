import 'dart:async';
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';

import '../../features/map/presentation/camera/map_viewport_projection.dart';
import '../../features/map/presentation/geometry/odd_q_flat_top_geometry.dart';
import '../../features/map/presentation/layers/map_canvas_paths.dart';
import '../../features/map/presentation/map_palette.dart';
import '../../features/map/read_model/map_reference_bundle.dart';
import '../../features/map/read_model/map_view.dart';
import '../../features/map/read_model/map_view_mode.dart';
import 'map_canvas_clip.dart';
import 'map_path_regions.dart';

part 'map_grid_layer.dart';
part 'map_terrain_regions.dart';

typedef MapStaticRenderIdentity = ({
  String mapId,
  String contentHash,
  int cols,
  int rows,
});

typedef MapElevationWallPaths = ({ui.Path right, ui.Path bottom, ui.Path left});

final class MapStaticRenderCache {
  MapStaticRenderCache._({
    required this.identity,
    required this.geometry,
    required this.projection,
    required this.tilePaths,
    required MapView map,
    required this.clipPath,
    required this.size,
  }) : _map = map;

  factory MapStaticRenderCache.build(MapView map) {
    final geometry = AonwOddQFlatTopGeometry(
      cols: map.cols,
      rows: map.rows,
      radius: aonwMapHexRadius,
    );
    final bounds = geometry.bounds;
    final projection = MapViewportProjection(geometry);
    final tilePaths = <MapHexCoordinate, ui.Path>{};
    final clipPath = ui.Path();
    for (final tile in map.tiles) {
      final hex = aonwProjectedHexPath(projection, tile.coordinate);
      tilePaths[tile.coordinate] = hex;
      clipPath.addPath(hex, ui.Offset.zero);
    }
    return MapStaticRenderCache._(
      identity: (
        mapId: map.mapId,
        contentHash: map.contentHash,
        cols: map.cols,
        rows: map.rows,
      ),
      geometry: geometry,
      projection: projection,
      tilePaths: Map.unmodifiable(tilePaths),
      map: map,
      clipPath: clipPath,
      size: ui.Size(
        bounds.width,
        bounds.height * MapViewportProjection.perspectiveY,
      ),
    );
  }

  final MapStaticRenderIdentity identity;
  final AonwOddQFlatTopGeometry geometry;
  final MapViewportProjection projection;
  final Map<MapHexCoordinate, ui.Path> tilePaths;
  final MapView _map;
  final ui.Path clipPath;
  ui.Path get gridPath => clipPath;
  final ui.Size size;

  // Graphic mode needs only the reference imagery until the player enables
  // elevation walls, the grid or tile mode. Keep each batch across toggles.
  late final terrainRegions = _buildTerrainRegions(_map, tilePaths);
  late final gridRegions = _gridRegions(_map, projection);
  late final _walls = _buildElevationWallPaths(_map, projection);
  MapElevationWallPaths get elevationWallPaths => _walls.paths;
  MapPathRegions<int> get elevationWallRegions => _walls.regions;

  // MapView guarantees a complete odd-q rectangle. Its staggered outer edges
  // lie within one hex radius of the projected bounds. Interior views need
  // no map-wide clip, even with a conservative perspective viewport.
  bool needsReferenceClip(ui.Rect viewport) =>
      viewport.left < geometry.radius ||
      viewport.top < geometry.radius ||
      viewport.right > size.width - geometry.radius ||
      viewport.bottom > size.height - geometry.radius;
}

final class MapTerrainLayerComponent extends Component with HasVisibility {
  MapTerrainLayerComponent() : super(priority: 0) {
    isVisible = false;
  }

  final _pictures = <MapTerrainRegion, ui.Picture>{};
  final _paints = <MapTerrain, ui.Paint>{
    for (final terrain in MapTerrain.values)
      terrain: ui.Paint()..color = MapPalette.terrain(terrain),
  };
  final _wallPasses = [
    (0, ui.Paint()..color = MapPalette.elevationWallRight),
    (1, ui.Paint()..color = MapPalette.elevationWallBottom),
    (2, ui.Paint()..color = MapPalette.elevationWallLeft),
  ];
  MapStaticRenderCache? _cache;
  var _cacheUpdateCount = 0;
  var _elevationWallsVisible = false;
  var _viewMode = MapViewMode.graphic;
  var _renderedRegionCount = 0;
  var _renderedWallRegionCount = 0;

  @visibleForTesting
  int get debugRenderedWallRegionCount => _renderedWallRegionCount;

  @visibleForTesting
  int get debugRenderedRegionCount => _renderedRegionCount;

  @visibleForTesting
  int get debugCachedPictureCount => _pictures.length;

  @visibleForTesting
  int get debugCacheUpdateCount => _cacheUpdateCount;

  @visibleForTesting
  MapStaticRenderIdentity? get debugIdentity => _cache?.identity;

  @visibleForTesting
  bool get debugElevationWallsVisible => _elevationWallsVisible;

  @visibleForTesting
  MapViewMode get debugViewMode => _viewMode;

  bool setWalls(bool visible) {
    if (_elevationWallsVisible == visible) return false;
    _elevationWallsVisible = visible;
    return true;
  }

  bool setViewMode(MapViewMode mode) {
    if (_viewMode == mode) return false;
    _viewMode = mode;
    _updateVisibility();
    return true;
  }

  void applyCache(MapStaticRenderCache cache) {
    if (_cache?.identity == cache.identity) return;
    _disposePictures();
    _cache = cache;
    _cacheUpdateCount += 1;
    _updateVisibility();
  }

  void clearCache() {
    _disposePictures();
    _cache = null;
    isVisible = false;
  }

  void _disposePictures() {
    for (final picture in _pictures.values) {
      picture.dispose();
    }
    _pictures.clear();
  }

  @override
  void onRemove() {
    _disposePictures();
    super.onRemove();
  }

  void _updateVisibility() {
    isVisible = _cache != null && _viewMode.showsTerrain;
  }

  @override
  void render(ui.Canvas canvas) {
    _renderedRegionCount = 0;
    _renderedWallRegionCount = 0;
    final cache = _cache;
    if (cache == null) return;
    canvas.save();
    canvas.translate(0, MapViewportProjection.topFaceOffsetY);
    if (_elevationWallsVisible) {
      _renderedWallRegionCount = renderMapPathRegions(
        canvas,
        cache.elevationWallRegions,
        _wallPasses,
      );
    }
    final clip = mapCanvasClipBounds(canvas);
    for (final region in cache.terrainRegions) {
      if (!region.bounds.overlaps(clip)) continue;
      canvas.save();
      canvas.clipRect(region.clip, doAntiAlias: false);
      canvas.drawPicture(_pictures[region] ??= region._record(_paints));
      canvas.restore();
      _renderedRegionCount++;
    }
    canvas.restore();
  }
}

final class MapReferenceLayerComponent extends Component
    with HasGameReference<FlameGame>, HasVisibility {
  MapReferenceLayerComponent() : super(priority: 10) {
    isVisible = false;
  }

  final _paint = ui.Paint()..filterQuality = ui.FilterQuality.medium;
  MapStaticRenderCache? _cache;
  MapReferenceBundle? _reference;
  List<_DecodedReferencePage> _pages = const [];
  List<_DecodedReferencePage> _clippedPages = const [];
  ui.Picture? _clippedPicture;
  final _imageKeys = <String>[];
  var _loadGeneration = 0;
  var _cacheUpdateCount = 0;
  var _visibilityUpdateCount = 0;
  var _referenceVisible = true;

  @visibleForTesting
  int get debugCacheUpdateCount => _cacheUpdateCount;

  @visibleForTesting
  int get debugVisibilityUpdateCount => _visibilityUpdateCount;

  bool get hasDecodedPages => _pages.isNotEmpty;

  @visibleForTesting
  int get debugDecodedPageCount => _pages.length;

  @visibleForTesting
  ui.Picture? get debugClippedPicture => _clippedPicture;

  @visibleForTesting
  MapStaticRenderIdentity? get debugIdentity => _cache?.identity;

  void applyReference({
    required MapStaticRenderCache cache,
    required MapReferenceBundle reference,
    required bool visible,
  }) {
    final identityChanged = _cache?.identity != cache.identity;
    if (identityChanged) {
      _clearDecodedPages();
      _cache = cache;
      _reference = reference;
      _cacheUpdateCount += 1;
      if (isLoaded) unawaited(_loadPages());
    }
    if (_referenceVisible != visible || identityChanged) {
      _referenceVisible = visible;
      _visibilityUpdateCount += 1;
      isVisible = visible;
      _refreshGameWidget();
    }
  }

  void clearCache() {
    _clearDecodedPages();
    _cache = null;
    _reference = null;
    isVisible = false;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _loadPages();
  }

  @override
  void render(ui.Canvas canvas) {
    final cache = _cache;
    if (cache == null || _pages.isEmpty) return;
    final clip = mapWorldClipBounds(canvas);
    if (!cache.needsReferenceClip(clip)) {
      for (final page in _pages) {
        if (page.destination.inflate(1).overlaps(clip)) _drawPage(canvas, page);
      }
      return;
    }

    // Web paths replay their commands each frame. Record the original clip
    // and only the visible page draws in world coordinates, without baking
    // the camera transform or allocating another raster image.
    final visible = [
      for (final page in _pages)
        if (page.destination.inflate(1).overlaps(clip)) page,
    ];
    if (visible.isEmpty) return;
    if (!listEquals(visible, _clippedPages)) {
      final recorder = ui.PictureRecorder();
      final recording = ui.Canvas(recorder)..clipPath(cache.clipPath);
      for (final page in visible) {
        _drawPage(recording, page);
      }
      _clippedPicture?.dispose();
      _clippedPicture = recorder.endRecording();
      _clippedPages = visible;
    }
    canvas.drawPicture(_clippedPicture!);
  }

  void _drawPage(ui.Canvas canvas, _DecodedReferencePage page) {
    canvas.drawImageRect(page.image, page.source, page.destination, _paint);
  }

  @override
  void onRemove() {
    clearCache();
    super.onRemove();
  }

  Future<void> _loadPages() async {
    final reference = _reference;
    if (reference == null || reference.pages.isEmpty) {
      _pages = const [];
      return;
    }
    final generation = ++_loadGeneration;
    final decoded = <_DecodedReferencePage>[];
    for (final page in reference.pages) {
      final key =
          'map-reference/${reference.mapId}/${reference.mapContentHash}/${page.file}';
      if (!_imageKeys.contains(key)) _imageKeys.add(key);
      final image = await game.images.fetchOrGenerate(
        key,
        () => _decodeImage(page),
      );
      if (generation != _loadGeneration) return;
      decoded.add((
        image: image,
        source: ui.Rect.fromLTWH(
          0,
          0,
          page.pixelWidth.toDouble(),
          page.pixelHeight.toDouble(),
        ),
        destination: ui.Rect.fromLTWH(
          page.destination.x,
          page.destination.y * MapViewportProjection.perspectiveY,
          page.destination.width,
          page.destination.height * MapViewportProjection.perspectiveY,
        ),
      ));
    }
    if (generation != _loadGeneration) return;
    _pages = List.unmodifiable(decoded);
    _refreshGameWidget();
  }

  void _clearDecodedPages() {
    _loadGeneration += 1;
    _clippedPicture?.dispose();
    _clippedPicture = null;
    _clippedPages = const [];
    _pages = const [];
    if (isLoaded) {
      for (final key in _imageKeys) {
        game.images.clear(key);
      }
    }
    _imageKeys.clear();
  }

  void _refreshGameWidget() {
    if (isMounted && game.isAttached && game.paused) {
      game.stepEngine(stepTime: 0);
    }
  }
}

typedef _DecodedReferencePage = ({
  ui.Image image,
  ui.Rect source,
  ui.Rect destination,
});

Future<ui.Image> _decodeImage(MapReferencePage page) async {
  final codec = await ui.instantiateImageCodec(page.bytes);
  try {
    final image = (await codec.getNextFrame()).image;
    if (image.width != page.pixelWidth || image.height != page.pixelHeight) {
      image.dispose();
      throw FormatException(
        'Map bundle page size does not match: ${page.file}',
      );
    }
    return image;
  } finally {
    codec.dispose();
  }
}

({MapElevationWallPaths paths, MapPathRegions<int> regions})
_buildElevationWallPaths(MapView map, MapViewportProjection projection) {
  final regions = MapPathRegionBuilder<int>();
  final paths = (right: ui.Path(), bottom: ui.Path(), left: ui.Path());
  final heights = {for (final tile in map.tiles) tile.coordinate: tile.height};
  for (final tile in map.tiles) {
    final coordinate = tile.coordinate;
    final bottomRight = coordinate.col.isOdd
        ? (col: coordinate.col + 1, row: coordinate.row + 1)
        : (col: coordinate.col + 1, row: coordinate.row);
    final bottom = (col: coordinate.col, row: coordinate.row + 1);
    final bottomLeft = coordinate.col.isOdd
        ? (col: coordinate.col - 1, row: coordinate.row + 1)
        : (col: coordinate.col - 1, row: coordinate.row);
    final corners = [
      for (var corner = 0; corner < 4; corner += 1)
        projection.hexCorner(coordinate, corner),
    ];
    _addElevationWall(
      paths.right,
      regions,
      0,
      from: corners[0],
      to: corners[1],
      heightDelta: tile.height - (heights[bottomRight] ?? 0),
    );
    _addElevationWall(
      paths.bottom,
      regions,
      1,
      from: corners[1],
      to: corners[2],
      heightDelta: tile.height - (heights[bottom] ?? 0),
    );
    _addElevationWall(
      paths.left,
      regions,
      2,
      from: corners[2],
      to: corners[3],
      heightDelta: tile.height - (heights[bottomLeft] ?? 0),
    );
  }
  return (paths: paths, regions: regions.build());
}

void _addElevationWall(
  ui.Path target,
  MapPathRegionBuilder<int> regions,
  int face, {
  required AonwPoint from,
  required AonwPoint to,
  required int heightDelta,
}) {
  if (heightDelta <= 0) return;
  final depth = (3 + heightDelta * 2) * MapViewportProjection.perspectiveY;
  final wall = ui.Path()
    ..moveTo(from.x, from.y)
    ..lineTo(to.x, to.y)
    ..lineTo(to.x, to.y + depth)
    ..lineTo(from.x, from.y + depth)
    ..close();
  target.addPath(wall, ui.Offset.zero);
  regions.add(face, wall);
}

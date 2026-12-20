import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../features/map/presentation/camera/map_viewport_projection.dart';
import '../../features/map/presentation/map_palette.dart';
import '../../features/map/read_model/map_view.dart';
import '../../features/map/read_model/player_map_view.dart';
import 'map_canvas_clip.dart';
import 'map_path_regions.dart';
import 'static_map_layers.dart';

part 'fog_shader.dart';

/// Recipient-safe fog rendered between map infrastructure and interaction
/// overlays, following the Flame layer order.
final class MapFogLayerComponent extends Component with HasVisibility {
  MapFogLayerComponent() : super(priority: 27) {
    isVisible = false;
  }

  final _mist = _FogShader();
  MapStaticRenderCache? _map;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _mist.load();
  }

  // Fully hidden areas are opaque. Only mist and the transition to a
  // revealed tile need another frame. Include the shader's blur footprint.
  ui.Rect _exploredBounds = ui.Rect.zero;

  bool needsAnimation(ui.Rect viewport) =>
      isVisible &&
      (_hiddenHexCount > 0 || _discoveredHexCount > 0) &&
      _mist.canAnimate &&
      !_exploredBounds.isEmpty &&
      _exploredBounds.overlaps(viewport);

  void advanceMist(double dt) => _mist.advance(dt);

  void setReducedMotion(bool enabled) => _mist.setReducedMotion(enabled);

  @visibleForTesting
  int get debugMaskBuilds => _mist.builds;
  @visibleForTesting
  ui.Size? get debugMaskSize => _mist.maskSize;

  final _hiddenPaint = ui.Paint()
    ..color = MapPalette.fogHidden
    ..style = ui.PaintingStyle.fill
    ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 3.2);
  final _discoveredPaint = ui.Paint()
    ..color = MapPalette.fogDiscovered
    ..style = ui.PaintingStyle.fill
    ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 2.4);

  MapStaticRenderIdentity? _cacheIdentity;
  MapFogView? _fog;
  ui.Path? _hiddenPath;
  ui.Path? _discoveredPath;
  var _hiddenHexCount = 0;
  var _discoveredHexCount = 0;
  var _pathBuildCount = 0;
  MapPathRegions<int> _regions = MapPathRegions<int>.empty();
  var _renderedRegionCount = 0;
  late final _passes = [(0, _hiddenPaint), (1, _discoveredPaint)];

  @visibleForTesting
  int get debugRenderedRegionCount => _renderedRegionCount;

  @visibleForTesting
  int get debugHiddenHexCount => _hiddenHexCount;

  @visibleForTesting
  int get debugDiscoveredHexCount => _discoveredHexCount;

  @visibleForTesting
  int get debugPathBuildCount => _pathBuildCount;

  @visibleForTesting
  int get debugHiddenPathMetricCount =>
      _hiddenPath?.computeMetrics().length ?? 0;

  @visibleForTesting
  int get debugDiscoveredPathMetricCount =>
      _discoveredPath?.computeMetrics().length ?? 0;

  void applyFog(MapStaticRenderCache cache, MapFogView fog) {
    if (_cacheIdentity == cache.identity && _fogViewsEqual(_fog, fog)) return;
    _mist.invalidate(resetTime: _cacheIdentity != cache.identity);
    _cacheIdentity = cache.identity;
    _fog = fog;
    if (!fog.enabled) {
      _clearPaths();
      return;
    }

    _map = cache;
    // Include the complete blur kernel on both sides of a regional clip.
    final regions = MapPathRegionBuilder<int>(padding: 20);
    final hiddenPath = ui.Path();
    final discoveredPath = ui.Path();
    ui.Rect? explored;
    var hiddenHexCount = 0;
    var discoveredHexCount = 0;
    for (final entry in cache.tilePaths.entries) {
      final visibility = fog.visibilityAt(entry.key);
      if (visibility != MapFogVisibilityView.hidden) {
        final bounds = entry.value.getBounds();
        explored = explored?.expandToInclude(bounds) ?? bounds;
      }
      switch (visibility) {
        case MapFogVisibilityView.hidden:
          hiddenPath.addPath(entry.value, ui.Offset.zero);
          regions.add(0, entry.value);
          hiddenHexCount += 1;
        case MapFogVisibilityView.discovered:
          discoveredPath.addPath(entry.value, ui.Offset.zero);
          regions.add(1, entry.value);
          discoveredHexCount += 1;
        case MapFogVisibilityView.visible:
          break;
      }
    }
    _exploredBounds = explored?.inflate(_FogShader._kernel) ?? ui.Rect.zero;
    _mist.configure(cache, _exploredBounds);
    _regions = regions.build();
    _hiddenPath = hiddenPath;
    _discoveredPath = discoveredPath;
    _hiddenHexCount = hiddenHexCount;
    _discoveredHexCount = discoveredHexCount;
    _pathBuildCount += 1;
    // With fog enabled the mask also darkens the outside of the board.
    // Keep that static edge even after revealing the very last hex.
    isVisible = cache.tilePaths.isNotEmpty;
  }

  void clearLayer() {
    _cacheIdentity = null;
    _fog = null;
    _clearPaths();
  }

  @override
  void onRemove() {
    clearLayer();
    super.onRemove();
  }

  void _clearPaths() {
    _map = null;
    _exploredBounds = ui.Rect.zero;
    _mist.invalidate(resetTime: true);
    _regions = MapPathRegions<int>.empty();
    _renderedRegionCount = 0;
    _hiddenPath = null;
    _discoveredPath = null;
    _hiddenHexCount = 0;
    _discoveredHexCount = 0;
    isVisible = false;
  }

  @override
  void render(ui.Canvas canvas) {
    final cache = _map;
    // The archived visibility mask stays on the base grid in both modes.
    // Tile relief affects the painted top faces and picking separately.
    _renderedRegionCount = cache != null && _mist.render(canvas, cache, _fog!)
        ? 0
        : renderMapPathRegions(canvas, _regions, _passes);
  }
}

bool _fogViewsEqual(MapFogView? first, MapFogView second) {
  if (identical(first, second)) return true;
  if (first == null || first.enabled != second.enabled) return false;
  return _coordinatesEqual(first.discoveredHexes, second.discoveredHexes) &&
      _coordinatesEqual(first.visibleHexes, second.visibleHexes);
}

bool _coordinatesEqual(
  List<MapHexCoordinate> first,
  List<MapHexCoordinate> second,
) {
  if (identical(first, second)) return true;
  if (first.length != second.length) return false;
  for (var index = 0; index < first.length; index += 1) {
    if (first[index] != second[index]) return false;
  }
  return true;
}

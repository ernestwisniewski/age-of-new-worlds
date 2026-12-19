import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../design_system/aonw_tokens.dart';
import '../../features/map/presentation/map_palette.dart';
import '../../features/map/read_model/map_view.dart';
import '../../features/map/read_model/player_map_view.dart';
import '../../features/map/read_model/player_victory_view.dart';
import 'map_canvas_clip.dart';
import 'map_marker_density.dart';
import 'static_map_layers.dart';
import 'tile_marker_stack.dart';

part 'objective_marker_painter.dart';

/// Authored sites become visible on discovery. Only the recipient projection
/// can supply a controller, contest or hold progress.
final class MapObjectiveLayerComponent extends TileMarkerLayer {
  MapObjectiveLayerComponent() : super(depth: 15);

  final _objectivesById = <String, MapObjectiveComponent>{};
  ({String mapId, String contentHash})? _mapIdentity;
  var _createdCount = 0;
  var _removedCount = 0;
  double _scale = 1;
  double _elapsed = 0;
  bool _reducedMotion = false;

  @visibleForTesting
  int get debugObjectiveCount => _objectivesById.length;
  @visibleForTesting
  int get debugCreatedCount => _createdCount;
  @visibleForTesting
  int get debugRemovedCount => _removedCount;
  @visibleForTesting
  int get debugSharedPaintCount => _ObjectivePainter.sharedPaintCount;
  @visibleForTesting
  MapObjectiveComponent? debugComponentForObjective(String objectiveId) =>
      _objectivesById[objectiveId];

  void setMarkerZoom(double zoom) {
    final scale = MapMarkerDensity(zoom).badgeScale;
    if (scale == _scale) return;
    _scale = scale;
    for (final marker in _objectivesById.values) {
      marker.scale.setAll(scale);
    }
  }

  void setReducedMotion(bool enabled) {
    _reducedMotion = enabled;
    if (enabled) {
      _elapsed = 0;
      for (final marker in _objectivesById.values) {
        marker._pulse = 0.5;
      }
    }
  }

  bool hasVisibleMarkers(ui.Rect bounds) =>
      isVisible &&
      _objectivesById.values.any(
        (marker) => bounds.overlaps(marker._worldBounds),
      );

  void advancePulse(double dt) {
    if (_reducedMotion || !dt.isFinite || dt <= 0) return;
    _elapsed = (_elapsed + dt) % 1.4;
    final value = 0.5 + 0.5 * math.sin(_elapsed / 1.4 * math.pi * 2);
    for (final marker in _objectivesById.values) {
      marker._pulse = value;
    }
  }

  void applyMap(MapView map, MapStaticRenderCache cache, PlayerMapView player) {
    final identity = (mapId: map.mapId, contentHash: map.contentHash);
    if (_mapIdentity != identity) {
      clearLayer();
      _mapIdentity = identity;
    }
    for (final objective in map.objectives) {
      final hex = objective.coordinate;
      final visibility = player.fog.visibilityAt(hex);
      if (visibility == MapFogVisibilityView.hidden) {
        _remove(objective.id);
        continue;
      }
      final visible = visibility == MapFogVisibilityView.visible;
      final center = cache.projection.hexTopFaceCenter(hex);
      final occupied = visible && player.unitsAt(hex).isNotEmpty;
      final marker = _objectivesById.putIfAbsent(objective.id, () {
        final created = MapObjectiveComponent._(objective);
        placeOnTile(created, hex);
        add(created);
        _createdCount++;
        return created;
      });
      marker.position.setValues(
        center.x + (occupied ? 22 : 0),
        center.y - (occupied ? 49 : 31),
      );
      marker.scale.setAll(_scale);
      final progress = visible
          ? player.victory.mapObjectives
                .where((entry) => entry.objectiveId == objective.id)
                .firstOrNull
          : null;
      marker._painter.update(progress, player.participants);
    }
    isVisible = _objectivesById.isNotEmpty;
  }

  void _remove(String id) {
    final marker = _objectivesById.remove(id);
    if (marker == null) return;
    marker.isVisible = false;
    marker.removeFromParent();
    _removedCount++;
  }

  void clearLayer() {
    for (final id in _objectivesById.keys.toList()) {
      _remove(id);
    }
    _mapIdentity = null;
    _elapsed = 0;
    isVisible = false;
  }
}

final class MapObjectiveComponent extends PositionComponent with HasVisibility {
  MapObjectiveComponent._(this._objective)
    : _painter = _ObjectivePainter(_objective),
      super(size: Vector2(38, 36), anchor: Anchor.center);

  // The widest glow is 47 units across with a 9-unit blur.
  static const _visualBounds = ui.Rect.fromLTRB(-33, -17, 71, 69);
  final MapObjectiveView _objective;
  final _ObjectivePainter _painter;
  var _paintCount = 0;
  double _pulse = 0.5;

  ui.Rect get _worldBounds => ui.Rect.fromLTRB(
    position.x - 52 * scale.x,
    position.y - 35 * scale.y,
    position.x + 52 * scale.x,
    position.y + 51 * scale.y,
  );

  @visibleForTesting
  int get debugPaintCount => _paintCount;
  @visibleForTesting
  MapObjectiveView get debugObjective => _objective;
  @visibleForTesting
  double get debugPulse => _pulse;

  @override
  void render(ui.Canvas canvas) {
    if (!mapCanvasClipBounds(canvas).overlaps(_visualBounds)) return;
    _paintCount++;
    _painter.paint(canvas, _pulse);
  }
}

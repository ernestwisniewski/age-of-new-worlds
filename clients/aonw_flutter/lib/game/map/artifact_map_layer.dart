import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../design_system/aonw_tokens.dart';
import '../../features/artifacts/presentation/artifact_glyph.dart';
import '../../features/artifacts/read_model/artifact_view.dart';
import '../../features/map/read_model/map_view.dart';
import '../../features/map/read_model/player_map_view.dart';
import '../presentation/flame_scene_patch.dart';
import 'map_canvas_clip.dart';
import 'map_marker_density.dart';
import 'static_map_layers.dart';

part 'artifact_marker_painter.dart';

final class MapArtifactLayerComponent extends Component with HasVisibility {
  MapArtifactLayerComponent() : super(priority: 47) {
    isVisible = false;
  }

  final _artifactsById = <String, MapArtifactComponent>{};
  double _worldScale = 1;
  bool _reducedMotion = false;
  var _createdCount = 0;
  var _updatedCount = 0;
  var _removedCount = 0;

  @visibleForTesting
  int get debugArtifactCount => _artifactsById.length;

  @visibleForTesting
  int get debugCreatedCount => _createdCount;

  @visibleForTesting
  int get debugUpdatedCount => _updatedCount;

  @visibleForTesting
  int get debugRemovedCount => _removedCount;

  @visibleForTesting
  int get debugSharedPaintCount => _ArtifactMarkerPainter.sharedPaintCount;

  @visibleForTesting
  MapArtifactComponent? debugComponentForArtifact(String artifactId) =>
      _artifactsById[artifactId];

  void setMarkerZoom(double zoom) {
    final scale = MapMarkerDensity(zoom).badgeScale;
    if (_worldScale == scale) return;
    _worldScale = scale;
    for (final marker in _artifactsById.values) {
      marker.scale.setAll(scale);
    }
  }

  void setReducedMotion(bool enabled) {
    if (_reducedMotion == enabled) return;
    _reducedMotion = enabled;
    if (!enabled) return;
    for (final marker in _artifactsById.values) {
      marker._elapsed = 0;
    }
  }

  bool hasVisibleMarkers(ui.Rect bounds) =>
      !_reducedMotion &&
      isVisible &&
      _artifactsById.values.any(
        (marker) => marker._worldBounds.overlaps(bounds),
      );

  void advancePulse(double dt) {
    if (_reducedMotion || !dt.isFinite || dt <= 0) return;
    for (final marker in _artifactsById.values) {
      marker._advancePulse(dt);
    }
  }

  void applyPatch(FlameScenePatch patch, MapStaticRenderCache cache) {
    for (final artifactId in patch.removedArtifactIds) {
      _remove(artifactId);
    }
    // A unit can move onto a stationary artifact, or fog and selection
    // can change without any artifact upserts.
    final player = patch.snapshot.player;
    final selected = patch.snapshot.interaction.selected;
    final changed = patch.artifactUpserts.toSet();
    for (final artifact in player.artifacts) {
      final coordinate = _visibleCoordinate(artifact.location);
      if (coordinate == null ||
          player.fog.visibilityAt(coordinate) != MapFogVisibilityView.visible) {
        _remove(artifact.id);
        continue;
      }
      final center = _center(
        cache,
        coordinate,
        occupied: player.unitsAt(coordinate).isNotEmpty,
      );
      var component = _artifactsById[artifact.id];
      if (component == null) {
        component = MapArtifactComponent(artifact: artifact, center: center);
        component.scale.setAll(_worldScale);
        _artifactsById[artifact.id] = component;
        add(component);
        _createdCount += 1;
      } else {
        component.applyArtifact(artifact, center: center);
        if (changed.contains(artifact)) _updatedCount += 1;
      }
      component
        ..priority = coordinate.row * cache.identity.cols + coordinate.col
        .._selected = selected == coordinate;
    }
    isVisible = _artifactsById.isNotEmpty;
  }

  void clearLayer() {
    for (final id in _artifactsById.keys.toList()) {
      _remove(id);
    }
    isVisible = false;
  }

  void _remove(String artifactId) {
    final component = _artifactsById.remove(artifactId);
    if (component == null) return;
    component.isVisible = false;
    component.removeFromParent();
    _removedCount += 1;
  }

  static MapHexCoordinate? _visibleCoordinate(ArtifactLocationView location) =>
      switch (location) {
        MapArtifactLocationView(:final coordinate) => coordinate,
        ExcavationArtifactLocationView(:final coordinate) => coordinate,
        CarriedArtifactLocationView() || StoredArtifactLocationView() => null,
      };

  static ui.Offset _center(
    MapStaticRenderCache cache,
    MapHexCoordinate coordinate, {
    required bool occupied,
  }) {
    final center = cache.projection.hexTopFaceCenter(coordinate);
    final position = ui.Offset(center.x, center.y - 7);
    return occupied ? position.translate(-24, -24) : position;
  }
}

final class MapArtifactComponent extends PositionComponent with HasVisibility {
  MapArtifactComponent({
    required WorldArtifactView artifact,
    required ui.Offset center,
  }) : _artifact = artifact,
       super(
         position: Vector2(center.dx, center.dy),
         size: Vector2(34, 36),
         anchor: Anchor.center,
       );

  static const _period = 1.25;
  // Include the largest ellipse and its three-sigma blur beyond the stone.
  static const _halfWidth = 69.0;
  static const _halfHeight = 63.0;
  static final _visualBounds = ui.Rect.fromCenter(
    center: _ArtifactMarkerPainter.center,
    width: _halfWidth * 2,
    height: _halfHeight * 2,
  );

  WorldArtifactView _artifact;
  bool _selected = false;
  double _elapsed = 0;
  var _paintCount = 0;

  ui.Rect get _worldBounds => ui.Rect.fromCenter(
    center: position.toOffset(),
    width: _halfWidth * 2 * scale.x,
    height: _halfHeight * 2 * scale.y,
  );

  double get _pulse => 0.5 + math.sin((_elapsed / _period) * math.pi * 2) * 0.5;

  void _advancePulse(double dt) {
    _elapsed = (_elapsed + dt) % _period;
  }

  @visibleForTesting
  int get debugPaintCount => _paintCount;

  @visibleForTesting
  WorldArtifactView get debugArtifact => _artifact;

  @visibleForTesting
  bool get debugSelected => _selected;

  @visibleForTesting
  double get debugPulse => _pulse;

  void applyArtifact(WorldArtifactView artifact, {required ui.Offset center}) {
    _artifact = artifact;
    if (position.x != center.dx || position.y != center.dy) {
      position.setValues(center.dx, center.dy);
    }
  }

  @override
  void render(ui.Canvas canvas) {
    if (!mapCanvasClipBounds(canvas).overlaps(_visualBounds)) return;
    _paintCount++;
    _ArtifactMarkerPainter.paint(
      canvas,
      _artifact.kind,
      selected: _selected,
      pulse: _pulse,
    );
  }
}

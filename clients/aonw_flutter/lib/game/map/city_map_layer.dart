import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle;

import '../../design_system/assets/sprite_frame_id.dart';
import '../../design_system/assets/sprite_frame_repository.dart';
import '../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../features/artifacts/read_model/artifact_view.dart';
import '../../features/cities/read_model/city_view.dart';
import '../../features/map/presentation/map_palette.dart';
import '../presentation/flame_scene_patch.dart';
import 'city_sprite_mip_cache.dart';
import 'map_canvas_clip.dart';
import 'map_marker_density.dart';
import 'map_sprite_catalog.dart';
import 'map_sprite_frame_binding.dart';
import 'map_sprite_painter.dart';
import 'marker_health_bar.dart';
import 'static_map_layers.dart';
import 'tile_marker_stack.dart';

part 'city_marker_label.dart';

final class MapCityLayerComponent extends TileMarkerLayer {
  MapCityLayerComponent() : super(depth: 18);

  final _citiesById = <String, MapCityComponent>{};
  final selectionPulses = MapSelectionPulses();
  var _createdCount = 0;
  var _updatedCount = 0;
  var _removedCount = 0;
  bool _reducedMotion = false;
  final _mips = CitySpriteMipCache();
  double devicePixelRatio = 1;
  double _zoom = 1;
  double _worldScale = 1;

  void setMarkerZoom(double zoom) {
    _zoom = zoom;
    final scale = MapMarkerDensity(zoom).worldScale;
    if (_worldScale == scale) return;
    _worldScale = scale;
    for (final city in _citiesById.values) {
      city.scale.setAll(scale);
    }
  }

  void setReducedMotion(bool enabled) {
    _reducedMotion = enabled;
    for (final city in _citiesById.values) {
      city._pulse
        ..reducedMotion = enabled
        ..update(0);
    }
  }

  @visibleForTesting
  int get debugCityCount => _citiesById.length;

  @visibleForTesting
  int get debugCreatedCount => _createdCount;

  @visibleForTesting
  int get debugUpdatedCount => _updatedCount;

  @visibleForTesting
  int get debugRemovedCount => _removedCount;

  @visibleForTesting
  int get debugSharedPaintCount => MapCityComponent.sharedPaintCount;

  @visibleForTesting
  MapCityComponent? debugComponentForCity(String cityId) => _citiesById[cityId];

  /// Resolve only painted nameplates, starting with Flame's topmost marker.
  String? cityIdAtLabel(ui.Offset worldPoint) {
    if (!isVisible || !worldPoint.isFinite) return null;
    final point = Vector2(worldPoint.dx, worldPoint.dy);
    final local = Vector2.zero();
    for (final marker in children.reversed().whereType<MapCityComponent>()) {
      if (marker.isRemoving || marker._label == null) continue;
      marker.parentToLocal(point, output: local);
      final offset = ui.Offset(local.x, local.y);
      if (!marker._paintedClip.contains(offset)) continue;
      if (marker._label!.contains(offset)) return marker._city.id;
      // A closer city can cover a nameplate when zoomed out.
      if (MapCityComponent._path.contains(offset) ||
          (marker._hasHealthBar &&
              MapCityComponent._healthBar.contains(offset))) {
        return null;
      }
    }
    return null;
  }

  void applyPatch(FlameScenePatch patch, MapStaticRenderCache cache) {
    _mips.clear();
    selectionPulses.clear();
    for (final cityId in patch.removedCityIds) {
      final component = _citiesById.remove(cityId);
      if (component != null) {
        component.disposePresentation();
        component.removeFromParent();
        _removedCount += 1;
      }
    }
    for (final city in patch.cityUpserts) {
      final center = _center(cache, city);
      final existing = _citiesById[city.id];
      if (existing == null) {
        final component = MapCityComponent(
          city: city,
          actorPlayerId: patch.snapshot.player.actorPlayerId,
          center: center,
        );
        placeOnTile(component, city.center);
        _citiesById[city.id] = component;
        add(component);
        _createdCount += 1;
      } else {
        placeOnTile(existing, city.center);
        existing.applyCity(
          city,
          actorPlayerId: patch.snapshot.player.actorPlayerId,
          center: center,
        );
        _updatedCount += 1;
      }
    }
    isVisible = _citiesById.isNotEmpty;
    if (isVisible) _refreshMarkers(patch);
  }

  // Selection, ownership colours and stored artifacts may change even if
  // no city payload was updated in this patch.
  void _refreshMarkers(FlameScenePatch patch) {
    final player = patch.snapshot.player;
    final colors = {
      for (final owner in player.participants)
        owner.id: ui.Color(owner.colorValue),
    };
    final storage = {
      for (final artifact in player.artifacts)
        if (artifact.location case StoredArtifactLocationView(:final cityId))
          cityId,
    };
    final selection = patch.snapshot.interaction.city?.cityId;
    final highlightedOwner = _citiesById[selection]?._city.ownerPlayerId;
    for (final marker in _citiesById.values) {
      final city = marker._city;
      marker.scale.setAll(_worldScale);
      marker._ownerColor =
          colors[city.ownerPlayerId] ??
          (marker._controlled
              ? MapPalette.controlledCity
              : MapPalette.foreignCity);
      // Like the territory borders, every disclosed city in the selected
      // empire shares the highlight. Reset hidden pulses even when paused.
      marker._pulse
        ..active = city.ownerPlayerId == highlightedOwner
        ..reducedMotion = _reducedMotion
        ..update(0);
      selectionPulses.track(
        marker,
        MapCityComponent._visualBounds,
        marker._pulse,
      );
      marker._storedArtifact = storage.contains(city.id);
    }
  }

  @override
  void onRemove() {
    clearLayer();
    super.onRemove();
  }

  void clearLayer() {
    _mips.clear();
    selectionPulses.clear();
    for (final component in _citiesById.values) {
      component.disposePresentation();
      component.removeFromParent();
    }
    _citiesById.clear();
    isVisible = false;
  }

  static ui.Offset _center(MapStaticRenderCache cache, CityView city) {
    final center = cache.projection.hexTopFaceCenter(city.center);
    return ui.Offset(center.x, center.y);
  }
}

final class MapCityComponent extends PositionComponent
    with HasGameReference<FlameGame> {
  MapCityComponent({
    required CityView city,
    required String actorPlayerId,
    required ui.Offset center,
  }) : _city = city,
       _controlled = city.ownerPlayerId == actorPlayerId,
       super(
         position: Vector2(center.dx, center.dy),
         size: Vector2(_width, _height),
         anchor: Anchor.center,
       );

  static const _width = 120.0;
  static final _height = 60 * math.sqrt(3) * 0.62;
  static final _fill = ui.Paint();
  static final _stroke = ui.Paint()..style = ui.PaintingStyle.stroke;
  static final _surface = ui.Paint()..color = const ui.Color(0x1E101620);
  static final _glow = ui.Paint()
    ..color = const ui.Color(0x828C6926)
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 6.2
    ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 4.4);
  static final _halo = ui.Paint()
    ..color = const ui.Color(0x468C6926)
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 5
    ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 2.9);
  static const sharedPaintCount = 5;

  CityView _city;
  bool _controlled;
  final _pulse = MapMarkerPulse();
  var _ownerColor = MapPalette.controlledCity;
  bool _storedArtifact = false;
  _CityMarkerLabel? _label;
  ui.Rect _paintedClip = ui.Rect.zero;

  bool get _hasHealthBar => (_city.baseHitPoints ?? 0) > 0;
  int? get _population => _controlled ? _city.ownedDetails?.population : null;
  @visibleForTesting
  int? get debugPopulation => _population;
  @visibleForTesting
  bool get debugSelected => _pulse.active;
  @visibleForTesting
  bool get debugStoredArtifact => _storedArtifact;
  @visibleForTesting
  ui.Color get debugOwnerColor => _ownerColor;
  @visibleForTesting
  double get debugPulse => _pulse.value;

  @override
  void update(double dt) {
    super.update(dt);
    _pulse.update(dt);
  }

  late final _sprite = MapSpriteFrameBinding(
    id: _frameId,
    onLoaded: _refreshGameWidget,
  );

  static final _bounds = ui.Rect.fromLTWH(0, 0, _width, _height);
  static final _path = MapSpritePainter.flatTopHexPath(_bounds);
  // The archived width is capped at 62 px for a 120 px city.
  static final _healthBar = MapMarkerHealthBar.shape(
    centerX: _bounds.center.dx,
    top: _bounds.top,
    width: 62,
  );
  // Include the raised label, selection glow and the badge left of the hex.
  static final _visualBounds = ui.Rect.fromLTRB(
    -18,
    -28 - MapMarkerHealthBar.verticalFootprint,
    _width + 16,
    _height + 16,
  );
  var _paintCount = 0;

  @visibleForTesting
  int get debugPaintCount => _paintCount;

  @visibleForTesting
  CityView get debugCity => _city;

  @visibleForTesting
  SpriteFrame? get debugSpriteFrame => _sprite.frame;

  @visibleForTesting
  bool get debugSpriteVisible => _sprite.visible;

  void applyCity(
    CityView city, {
    required String actorPlayerId,
    required ui.Offset center,
  }) {
    final frameChanged = _frameId != MapSpriteCatalog.city(city);
    final controlled = city.ownerPlayerId == actorPlayerId;
    if (_city.name != city.name ||
        _city.isCapital != city.isCapital ||
        _controlled != controlled ||
        _hasHealthBar != ((city.baseHitPoints ?? 0) > 0) ||
        _population != (controlled ? city.ownedDetails?.population : null)) {
      _label?.dispose();
      _label = null;
    }
    _city = city;
    _controlled = controlled;
    position.setValues(center.dx, center.dy);
    if (frameChanged) _sprite.replaceFrame(_frameId, releaseAtlas: true);
  }

  @override
  void render(ui.Canvas canvas) {
    final clip = mapCanvasClipBounds(canvas);
    _paintedClip = clip;
    _sprite.setVisible(clip.overlaps(_visualBounds.inflate(128)));
    if (!clip.overlaps(_visualBounds)) return;
    _paintCount++;
    // Clip the backing and sprite together so their lower edges share the
    // same coverage at the fractional projected hex height.
    canvas
      ..save()
      ..clipPath(_path)
      ..drawRect(_bounds, _surface);
    final frame = _sprite.frame;
    if (frame == null) {
      AonwToolbarIconData.cityFilled.paint(
        canvas,
        color: MapPalette.unitGoldLight,
        size: 34,
        topLeft: _bounds.center.translate(-17, -17),
      );
    } else {
      final layer = parent;
      if (layer is! MapCityLayerComponent ||
          !layer._mips.paint(
            canvas,
            frame,
            _city,
            destination: _bounds,
            physicalScale:
                layer._zoom * layer._worldScale * layer.devicePixelRatio,
          )) {
        MapSpritePainter.paint(canvas, frame, destination: _bounds);
      }
    }
    canvas.restore();
    if (_pulse.active) {
      canvas
        ..drawPath(_path, _glow)
        ..drawPath(_path, _halo);
    }
    canvas.drawPath(
      _path,
      _stroke
        ..color = _pulse.active
            ? MapPalette.unitGoldBorder
            : const ui.Color(0xB4D4B46A)
        ..strokeWidth = 2.8,
    );
    if (_hasHealthBar) {
      // The reference uses public base health, even if a private artifact
      // raises the effective maximum. Unset current HP means full health.
      final base = _city.baseHitPoints!;
      final fraction = ((_city.hitPoints ?? base) / base).clamp(0.0, 1.0);
      MapMarkerHealthBar.paint(
        canvas,
        _healthBar,
        fraction,
        fillPaint: _fill,
        strokePaint: _stroke,
      );
    }
    if (_storedArtifact) _paintStoredArtifact(canvas);
    final label = _label ??= _CityMarkerLabel(
      _city.name,
      _population,
      _bounds.center.dx,
      hasHealthBar: _hasHealthBar,
      isCapital: _city.isCapital,
    );
    label.paint(canvas, _ownerColor, _pulse);
  }

  void _paintStoredArtifact(ui.Canvas canvas) {
    const center = ui.Offset(-9, 11);
    canvas
      ..drawCircle(
        center.translate(0, 1.2),
        8.6,
        _fill..color = const ui.Color(0x82000000),
      )
      ..drawCircle(
        center,
        7,
        _fill..color = MapPalette.unitBackground.withAlpha(220),
      )
      ..drawCircle(
        center,
        7,
        _stroke
          ..color = MapPalette.unitGoldLight
          ..strokeWidth = 1.1,
      )
      ..drawCircle(
        center,
        5.5,
        _fill..color = MapPalette.unitGold.withAlpha(245),
      );
    AonwToolbarIconData.artifact.paint(
      canvas,
      topLeft: center.translate(-4.8, -4.8),
      size: 9.6,
      color: MapPalette.unitBackground,
    );
  }

  SpriteFrameId get _frameId => MapSpriteCatalog.city(_city);

  void disposePresentation() {
    _label?.dispose();
    _label = null;
    _sprite.dispose();
  }

  @override
  void onRemove() {
    disposePresentation();
    super.onRemove();
  }

  void _refreshGameWidget() {
    if (isMounted && game.isAttached && game.paused) {
      game.stepEngine(stepTime: 0);
    }
  }
}

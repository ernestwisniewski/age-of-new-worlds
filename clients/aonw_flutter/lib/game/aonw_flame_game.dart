import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../features/map/presentation/camera/map_camera_transform.dart';
import '../features/map/presentation/geometry/odd_q_flat_top_geometry.dart';
import '../features/map/presentation/input/map_action_palette_intent.dart';
import '../features/map/presentation/input/map_gamepad_input.dart';
import '../features/map/presentation/input/map_hex_selection_palette_intent.dart';
import '../features/map/presentation/input/map_viewport_intent.dart';
import '../features/map/presentation/map_hex_selection_palette_view.dart';
import '../features/map/presentation/map_render_snapshot.dart';
import '../features/map/read_model/city_planning_view.dart';
import '../features/map/read_model/map_feedback_view.dart';
import '../features/map/read_model/map_view.dart';
import 'input/flame_map_input_surface.dart';
import 'map/artifact_map_layer.dart';
import 'map/city_founding_preview_layer.dart';
import 'map/city_management_overlay_layer.dart';
import 'map/city_map_layer.dart';
import 'map/city_planning_layer.dart';
import 'map/city_territory_layer.dart';
import 'map/flame_map_camera.dart';
import 'map/fog_map_layer.dart';
import 'map/gameplay_map_layers.dart';
import 'map/map_action_palette_layer.dart';
import 'map/map_city_production_layer.dart';
import 'map/map_clipped_viewport.dart';
import 'map/map_cloud_layer.dart';
import 'map/map_display_options.dart';
import 'map/map_effect_host.dart';
import 'map/map_era_tint_layer.dart';
import 'map/map_event_feedback_layer.dart';
import 'map/map_hex_selection_palette_layer.dart';
import 'map/map_movement_camera.dart';
import 'map/map_movement_presentation.dart';
import 'map/map_threat_overlay_layer.dart';
import 'map/map_tile_details_layer.dart';
import 'map/objective_map_layer.dart';
import 'map/static_map_layers.dart';
import 'map/worker_infrastructure_layer.dart';
import 'presentation/flame_scene_patch.dart';
import 'presentation/flame_scene_sink.dart';
import 'presentation/map_camera_selection.dart';
import 'presentation/map_movement_camera_visibility.dart';

part 'aonw_flame_game_camera.dart';
part 'aonw_flame_game_movement_camera.dart';
part 'aonw_flame_game_effects.dart';
part 'aonw_flame_game_input.dart';
part 'aonw_world.dart';
part 'aonw_flame_game_display.dart';

base class AonwFlameGame extends FlameGame<AonwWorld>
    implements FlameSceneSink {
  Completer<void>? _commandEffectsCompletion;
  AonwFlameGame({
    AonwWorld? world,
    CameraComponent? camera,
    MapHexIntentSink? onHexIntent,
    MapActionPaletteIntentSink? onActionPaletteIntent,
    MapHexSelectionPaletteIntentSink? onHexSelectionPaletteIntent,
  }) : super(
         world: world ?? AonwWorld(),
         camera: camera ?? CameraComponent(viewport: MapClippedViewport()),
       ) {
    // Route and application visibility are coordinated by the Flutter owner.
    pauseWhenBackgrounded = false;
    pauseEngine();
    _hexIntentSink = onHexIntent;
    _actionPaletteIntentSink = onActionPaletteIntent;
    _hexSelectionPaletteIntentSink = onHexSelectionPaletteIntent;
    mapCamera = FlameMapCameraController(
      this.camera,
      onZoomChanged: _handleZoomChanged,
      onTransformChanged: _handleMapCameraTransform,
      onActivityChanged: _handleCameraActivity,
    );
    inputSurface = FlameMapInputSurface(
      onIntent: _handleViewportIntent,
      requestFrame: _requestInputFrame,
    );
    this.camera.viewport.add(inputSurface);
    this.world.effectHost.onActivityChanged = _handleEffectActivity;
    this.world.effectHost.onCombatCameraOffset = mapCamera.setCombatOffset;
    this.world.effectHost.onMovementStart = _startMovementCamera;
    this.world.unitLayer.onAnimationFrame = _requestInputFrame;
    this.world.routeLayer.onActivityChanged = _handleRouteActivity;
    this.world.routeLayer.onFrameRequested = _requestInputFrame;
    this.world.cloudLayer.onActivityChanged = _handleCloudActivity;
    this.world.eraTintLayer.onActivityChanged = _handleEraTintActivity;
    this.world.eventFeedbackLayer.onActivityChanged =
        _handleEventFeedbackActivity;
    this.world.eventFeedbackLayer.onSound = (sound) {
      if (!_disposed && _viewportActive && isAttached) _soundSink?.call(sound);
    };
    this.world.cityProductionLayer.onActivityChanged =
        _handleProductionActivity;
  }
  late final FlameMapCameraController mapCamera;
  final _zoom = ValueNotifier<double?>(null);
  ValueListenable<double?> get zoom => _zoom;
  late final FlameMapInputSurface inputSurface;
  MapHexIntentSink? _hexIntentSink;
  void Function(MapSoundKindView sound)? _soundSink;
  MapActionPaletteIntentSink? _actionPaletteIntentSink;
  MapHexSelectionPaletteIntentSink? _hexSelectionPaletteIntentSink;
  AonwPoint? _lastHoverScreenPosition;
  MapHexCoordinate? _lastHoveredHex;
  MapHexCoordinate? _longPressedHex;
  var _hasHoveredHex = false;
  var _mountCount = 0;
  var _removeCount = 0;
  var _disposed = false;
  var _viewportActive = false;
  var _continuousRendering = false;
  var _effectsActive = false;
  var _cloudsActive = false;
  var _eraTintActive = false;
  var _eventFeedbackActive = false;
  var _productionActive = false;
  var _routeActive = false;
  var _reducedMotion = false;
  var _smoothCameraMovement = true;
  var _cameraActive = false;
  String? _lastCameraSelection;
  MapMovementCameraOptions _movementCameraOptions =
      defaultMapMovementCameraOptions;
  MapMovementCamera? _movementCamera;
  bool _startedMovementCameraInScene = false;
  var _foundingPreviewActive = false;
  var _inputFrameScheduled = false;
  var _keyboardPanX = 0.0;
  var _keyboardPanY = 0.0;
  static const _keyboardPanSpeed = 200.0;
  static const _gamepadPanSpeed = 520.0;
  static const _gamepadZoomSpeed = 1.35;
  FlameSceneSink get sceneSink => this;
  @visibleForTesting
  int get debugMountCount => _mountCount;
  @visibleForTesting
  int get debugRemoveCount => _removeCount;
  @visibleForTesting
  bool get debugDisposed => _disposed;
  @visibleForTesting
  bool get debugViewportActive => _viewportActive;
  @visibleForTesting
  bool get debugEffectsActive => _effectsActive;

  bool get hasActiveUnitEffects => _effectsActive;
  @visibleForTesting
  MapHexCoordinate? debugHexAtScreen(AonwPoint screenPoint) =>
      mapCamera.hexAtScreen(screenPoint);
  @visibleForTesting
  AonwPoint? debugScreenForHex(MapHexCoordinate coordinate) =>
      mapCamera.screenForHex(coordinate);
  @override
  void replaceScene(MapRenderSnapshot snapshot) {
    final previous = world._scene;
    _startedMovementCameraInScene = false;
    world.replaceScene(snapshot);
    _setFoundingPreviewActive(world.cityFoundingPreviewLayer.isVisible);
    _synchronizeMapCamera(previous, snapshot);
    _requestInputFrame();
  }

  @override
  void replaceCursor(MapHexCoordinate? coordinate) {
    world.replaceCursor(coordinate);
    _requestInputFrame();
  }

  @override
  void clearScene() {
    world.clearScene();
    _zoom.value = null;
    _setFoundingPreviewActive(false);
    mapCamera.clear();
    _lastCameraSelection = null;
    _lastHoverScreenPosition = null;
    _lastHoveredHex = null;
    _hasHoveredHex = false;
    _requestInputFrame();
  }

  void setViewportActive(bool active) {
    if (_disposed || active == _viewportActive) return;
    _viewportActive = active;
    world.eventFeedbackLayer.setAudioActive(active);
    world.cloudLayer.setViewportActive(active);
    world.cityProductionLayer.setViewportActive(active);
    world.unitLayer.setViewportActive(active);
    world.routeLayer.setViewportActive(active);
    inputSurface.setEnabled(active);
    if (!active) {
      mapCamera.cancelMotion();
      _lastHoverScreenPosition = null;
      _keyboardPanX = 0;
      _keyboardPanY = 0;
      _longPressedHex = null;
      world.selectionLayer.applyInspection(null);
      world.hexSelectionPaletteLayer.clearLayer();
    }
    _synchronizeGameLoop();
  }

  void setHexIntentSink(MapHexIntentSink? sink) {
    if (_disposed) return;
    _hexIntentSink = sink;
  }

  void setSoundSink(void Function(MapSoundKindView sound)? sink) {
    if (!_disposed) _soundSink = sink;
  }

  void setActionPaletteIntentSink(MapActionPaletteIntentSink? sink) {
    if (_disposed) return;
    _actionPaletteIntentSink = sink;
  }

  void setCameraSensitivity(double sensitivity) {
    if (_disposed) return;
    inputSurface.setCameraSensitivity(sensitivity);
  }

  void setKeyboardPanDirection({required double x, required double y}) {
    if (_disposed || !x.isFinite || !y.isFinite) return;
    final nextX = x.clamp(-1, 1).toDouble();
    final nextY = y.clamp(-1, 1).toDouble();
    if (_keyboardPanX == nextX && _keyboardPanY == nextY) return;
    _keyboardPanX = nextX;
    _keyboardPanY = nextY;
    _synchronizeGameLoop();
  }

  @visibleForTesting
  AonwPoint keyboardPanDelta(double dt) {
    final zoom = mapCamera.zoom;
    final speed = _keyboardPanSpeed * dt / zoom;
    return (x: _keyboardPanX * speed, y: _keyboardPanY * speed);
  }

  void handleViewportPointerDown(int pointerId, Vector2 position) =>
      inputSurface.handlePointerDown(pointerId, position);

  void handleViewportPointerMove(int pointerId, Vector2 position) =>
      inputSurface.handlePointerMove(pointerId, position);

  void handleViewportPointerUp(int pointerId) =>
      inputSurface.handlePointerUp(pointerId);

  void handleViewportPointerCancel(int pointerId) =>
      inputSurface.handlePointerCancel(pointerId);

  void handleViewportHover(Vector2 position) =>
      inputSurface.submitHover(position);

  void handleViewportExit() => inputSurface.submitHoverExit();

  void handleViewportTap(Vector2 position) =>
      inputSurface.submitSelect(position);

  void handleViewportPanZoomStart(Vector2 focalPoint) =>
      inputSurface.handlePanZoomStart(focalPoint);

  void handleViewportPanZoomUpdate({
    required Vector2 panDelta,
    required double scale,
    required Vector2 focalPoint,
  }) => inputSurface.handlePanZoomUpdate(
    panDelta: panDelta,
    scale: scale,
    focalPoint: focalPoint,
  );

  void handleViewportPanZoomEnd() => inputSurface.handlePanZoomEnd();

  void handleViewportScroll({
    required Vector2 focalPoint,
    required double deltaY,
  }) => inputSurface.handleScroll(focalPoint: focalPoint, deltaY: deltaY);

  void _synchronizeGameLoop() {
    final keyboardActive = _keyboardPanX != 0 || _keyboardPanY != 0;
    if (_viewportActive &&
        (_continuousRendering ||
            _effectsActive ||
            _hasAmbientAnimation ||
            _eraTintActive ||
            _eventFeedbackActive ||
            _cameraActive ||
            _foundingPreviewActive ||
            keyboardActive)) {
      resumeEngine();
    } else {
      pauseEngine();
    }
  }

  void _setFoundingPreviewActive(bool active) {
    if (_disposed || _foundingPreviewActive == active) return;
    _foundingPreviewActive = active;
    _synchronizeGameLoop();
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder.anchor = Anchor.center;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!_viewportActive) return;
    if (_keyboardPanX != 0 || _keyboardPanY != 0) {
      final delta = keyboardPanDelta(dt);
      mapCamera.applyIntent(MapPanIntent(delta));
    }
    mapCamera.update(dt);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    inputSurface.resize(size);
    mapCamera.resize(size);
  }

  @override
  void render(Canvas canvas) {
    final matrix = mapCamera.cinematicMatrix;
    if (matrix == null) {
      super.render(canvas);
      return;
    }
    canvas
      ..save()
      ..clipRect(mapCamera.cinematicClipBounds, doAntiAlias: false)
      ..transform(matrix);
    try {
      super.render(canvas);
    } finally {
      canvas.restore();
    }
  }

  @override
  Color backgroundColor() => const Color(0xFF000000);

  @override
  void onAttach() {
    super.onAttach();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (_disposed || !isAttached) return;
      if (paused) update(0);
      _synchronizeGameLoop();
    });
  }

  @override
  void onMount() {
    _mountCount += 1;
    super.onMount();
  }

  @override
  void onRemove() {
    skipEffects();
    _removeCount += 1;
    super.onRemove();
  }

  @override
  void onDispose() {
    if (!_disposed) {
      _completeCommandEffects();
      _disposed = true;
      _soundSink = null;
      clearScene();
      _zoom.dispose();
      dispose();
    }
    super.onDispose();
  }

  void _requestInputFrame() {
    if (_inputFrameScheduled || _disposed || !isAttached) return;
    _inputFrameScheduled = true;
    SchedulerBinding.instance.scheduleFrameCallback((_) {
      _inputFrameScheduled = false;
      if (!_disposed && isAttached && paused) stepEngine(stepTime: 0);
    });
  }
}

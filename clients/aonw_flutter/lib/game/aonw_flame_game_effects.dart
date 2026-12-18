part of 'aonw_flame_game.dart';

extension AonwFlameGameEffects on AonwFlameGame {
  void setContinuousRendering(bool enabled) {
    if (_disposed || enabled == _continuousRendering) return;
    _continuousRendering = enabled;
    _synchronizeGameLoop();
  }

  Future<void> waitForCommandEffects() {
    if (_disposed || !_hasCommandEffects) return Future.value();
    return (_commandEffectsCompletion ??= Completer<void>()).future;
  }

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

  // Share one low-frequency redraw across visible badges and fog. Keeping these
  // separate from command effects lets the Flame loop sleep between frames.
  void _syncAmbientFrames() {
    if (_disposed || !_viewportActive || !isAttached || _reducedMotion) {
      _stopAmbientFrames();
      return;
    }
    final bounds = mapCamera.visibleWorldBounds;
    final cities = world.cityLayer.selectionPulses..applyViewport(bounds);
    final units = world.unitLayer.selectionPulses..applyViewport(bounds);
    if (!world.objectiveLayer.hasVisibleMarkers(bounds) &&
        !world.artifactLayer.hasVisibleMarkers(bounds) &&
        !cities.visible &&
        !units.visible &&
        !world.selectionLayer.hasVisibleMagnifier(bounds) &&
        !world.fogLayer.needsAnimation(bounds)) {
      _stopAmbientFrames();
      return;
    }
    if (_ambientTimer != null) return;
    var lastTick = 0;
    const interval = Duration(milliseconds: 50);
    _ambientTimer = Timer.periodic(interval, (timer) {
      final dt = (timer.tick - lastTick) * interval.inMilliseconds / 1000;
      lastTick = timer.tick;
      world.objectiveLayer.advancePulse(dt);
      world.artifactLayer.advancePulse(dt);
      world.fogLayer.advanceMist(dt);
      world.selectionLayer.advanceInspection(dt);
      // Running Flame frames already advance marker pulses in update(dt).
      // A paused redraw steps by zero and needs the ambient clock instead.
      if (paused) {
        cities.advance(dt);
        units.advance(dt);
      }
      _requestInputFrame();
    });
  }

  void _stopAmbientFrames() {
    _ambientTimer?.cancel();
    _ambientTimer = null;
  }

  bool get _hasAmbientAnimation =>
      _cloudsActive || _productionActive || _routeActive;

  bool get _hasCommandEffects =>
      _effectsActive || _eventFeedbackActive || _eraTintActive || _cameraActive;

  void _completeCommandEffectsIfIdle() {
    if (!_hasCommandEffects) _completeCommandEffects();
  }

  void _completeCommandEffects() {
    _commandEffectsCompletion?.complete();
    _commandEffectsCompletion = null;
  }

  void setReducedMotion(bool enabled) {
    if (_disposed || _reducedMotion == enabled) return;
    _reducedMotion = enabled;
    mapCamera.setMotionEnabled(_smoothCameraMovement && !enabled);
    world.effectHost.setReducedMotion(enabled);
    world.unitLayer.setReducedMotion(enabled);
    world.cityLayer.setReducedMotion(enabled);
    world.objectiveLayer.setReducedMotion(enabled);
    world.artifactLayer.setReducedMotion(enabled);
    world.fogLayer.setReducedMotion(enabled);
    world.selectionLayer.setReducedMotion(enabled);
    _syncAmbientFrames();
    world.routeLayer.setReducedMotion(enabled);
    world.cloudLayer.setReducedMotion(enabled);
    world.eraTintLayer.setReducedMotion(enabled);
    world.eventFeedbackLayer.setReducedMotion(enabled);
    world.cityProductionLayer.setReducedMotion(enabled);
    _requestInputFrame();
  }

  void setUnitMovementAnimations(bool enabled) {
    if (_disposed || world.effectHost.movementAnimationsEnabled == enabled) {
      return;
    }
    world.effectHost.setMovementAnimations(enabled);
    _requestInputFrame();
  }

  void setUnitIdleAnimations(bool enabled) {
    if (_disposed) return;
    world.unitLayer.setIdleAnimations(enabled);
  }

  void setRouteAnimations(bool enabled) {
    if (_disposed) return;
    world.routeLayer.setAnimations(enabled);
  }

  void _handleRouteActivity(bool active) {
    if (_disposed || _routeActive == active) return;
    _routeActive = active;
    _synchronizeGameLoop();
  }

  void setCombatAnimations(bool enabled) {
    if (_disposed || world.effectHost.combatAnimationsEnabled == enabled) {
      return;
    }
    world.effectHost.setCombatAnimations(enabled);
    _requestInputFrame();
  }

  void setEffectPlaybackSpeed(double speed) {
    if (_disposed) return;
    world.effectHost.setPlaybackSpeed(speed);
    world.eraTintLayer.setPlaybackSpeed(speed);
    world.eventFeedbackLayer.setPlaybackSpeed(speed);
    world.cityProductionLayer.setPlaybackSpeed(speed);
  }

  void skipEffects() {
    if (_disposed) return;
    mapCamera.skipMotion();
    world.effectHost.skipAll();
    world.eraTintLayer.skip();
    world.eventFeedbackLayer.skip();
    world.cityProductionLayer.skip();
    _requestInputFrame();
  }

  void _handleEffectActivity(bool active) {
    if (_disposed || _effectsActive == active) return;
    _effectsActive = active;
    if (!active) _syncAmbientFrames();
    _completeCommandEffectsIfIdle();
    _synchronizeGameLoop();
  }

  void _handleCloudActivity(bool active) {
    if (_disposed || _cloudsActive == active) return;
    _cloudsActive = active;
    _synchronizeGameLoop();
  }

  void _handleEraTintActivity(bool active) {
    if (_disposed || _eraTintActive == active) return;
    _eraTintActive = active;
    _completeCommandEffectsIfIdle();
    _synchronizeGameLoop();
  }

  void _handleEventFeedbackActivity(bool active) {
    if (_disposed || _eventFeedbackActive == active) return;
    _eventFeedbackActive = active;
    _completeCommandEffectsIfIdle();
    _synchronizeGameLoop();
  }

  void _handleProductionActivity(bool active) {
    if (_disposed || _productionActive == active) return;
    _productionActive = active;
    _synchronizeGameLoop();
  }
}

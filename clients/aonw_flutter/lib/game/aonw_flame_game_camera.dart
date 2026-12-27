part of 'aonw_flame_game.dart';

extension AonwFlameGameCamera on AonwFlameGame {
  /// Route previews can finish after the scene has already painted. Request
  /// a frame even when ambient animation is paused for reduced motion.
  void focusRouteTarget(MapHexCoordinate target, {double? screenY}) {
    if (_disposed) return;
    mapCamera.centerOnHex(target);
    final center = mapCamera.viewportCenter;
    if (screenY != null && center != null) {
      mapCamera.applyIntent(MapPanIntent((x: 0, y: screenY - center.y)));
    }
    _requestInputFrame();
  }

  /// A window can move between displays without changing the map camera.
  void setMapPixelRatio(double ratio) {
    if (_disposed || _mapPixelRatio == ratio) return;
    _mapPixelRatio = ratio;
    final zoom = mapCamera.zoom;
    world.cityLayer.setMarkerZoom(zoom, devicePixelRatio: ratio);
    world.cityTerritoryLayer.setZoom(zoom, devicePixelRatio: ratio);
    _requestInputFrame();
  }

  void _handleZoomChanged(double zoom) {
    if (_disposed) return;
    world.cityTerritoryLayer.setZoom(zoom, devicePixelRatio: _mapPixelRatio);
    _zoom.value = zoom;
  }

  void _handleMapCameraTransform(MapCameraTransform transform) {
    world.cityProductionLayer.applyCamera(transform);
    world.cityLayer.setMarkerZoom(
      transform.zoom,
      devicePixelRatio: _mapPixelRatio,
    );
    world.objectiveLayer.setMarkerZoom(transform.zoom);
    world.artifactLayer.setMarkerZoom(transform.zoom);
    world.unitLayer.setMarkerZoom(
      transform.zoom,
      compactPortrait:
          transform.viewport.width <= 720 &&
          transform.viewport.height > transform.viewport.width,
    );
    _synchronizeAnimatedViewport();
    // Review gestures drive the camera directly while the game can be idle.
    if (paused && world._scene?.routeReview != null) _requestInputFrame();
  }

  void _synchronizeAnimatedViewport() {
    final bounds = mapCamera.visibleWorldBounds;
    world.unitLayer.applyAnimationViewport(
      bounds: bounds,
      zoom: mapCamera.zoom,
    );
    world.routeLayer.applyViewport(bounds);
    _syncAmbientFrames();
  }

  void setCinematicCamera(bool enabled) {
    if (_disposed || !mapCamera.setCinematicEnabled(enabled)) return;
    _synchronizeAnimatedViewport();
    final hover = _lastHoverScreenPosition;
    if (_viewportActive && hover != null) {
      inputSurface.submitHover(Vector2(hover.x, hover.y));
    }
    _requestInputFrame();
  }

  void setSmoothCameraMovement(bool enabled) {
    if (_disposed || _smoothCameraMovement == enabled) return;
    _smoothCameraMovement = enabled;
    mapCamera.setMotionEnabled(enabled && !_reducedMotion);
  }

  void _synchronizeMapCamera(
    MapRenderSnapshot? previous,
    MapRenderSnapshot snapshot,
  ) {
    final cache = world._staticRenderCacheForGame;
    if (cache == null) return;
    final mapChanged = mapCamera.replaceMap(
      cache: cache,
      authoredZoom: snapshot.map.defaultZoom,
      useTileSurface: snapshot.effectiveViewMode.showsTerrain,
    );
    final recipientChanged =
        previous?.player.actorPlayerId != snapshot.player.actorPlayerId;
    final reset =
        mapChanged ||
        recipientChanged ||
        previous?.effectEpoch != snapshot.effectEpoch ||
        snapshot.player.stamp.revision < (previous?.player.stamp.revision ?? 0);
    final selection = mapCameraSelection(snapshot);
    if (reset) {
      mapCamera.cancelMotion();
      _lastCameraSelection = selection?.key;
      if (mapChanged || recipientChanged) {
        final focus = initialMapFocus(snapshot);
        if (focus != null) mapCamera.centerOnHex(focus);
      }
      return;
    }
    if (_startedMovementCameraInScene) return;
    _focusMapCameraSelection(snapshot, cache);
  }

  void _focusMapCameraSelection(
    MapRenderSnapshot snapshot,
    MapStaticRenderCache cache,
  ) {
    final selection = mapCameraSelection(snapshot);
    if (_lastCameraSelection == selection?.key) return;
    _lastCameraSelection = selection?.key;
    if (selection == null) {
      mapCamera.cancelMotion();
      return;
    }
    final point = _selectionCameraPoint(selection, cache);
    mapCamera.smoothCenterOnWorld(point);
  }

  AonwPoint _selectionCameraPoint(
    MapCameraSelection selection,
    MapStaticRenderCache cache,
  ) {
    final unitId = selection.unitId;
    if (unitId == null) {
      return cache.projection.hexTopFaceCenter(selection.coordinate);
    }
    final point =
        world.unitLayer.componentForUnit(unitId)?.visualCenter ??
        world.unitLayer.visualCenterFor(cache, unitId, selection.coordinate);
    return (x: point.dx, y: point.dy);
  }

  void _handleCameraActivity(bool active) {
    if (_disposed || _cameraActive == active) return;
    _cameraActive = active;
    _completeCommandEffectsIfIdle();
    _synchronizeGameLoop();
  }
}

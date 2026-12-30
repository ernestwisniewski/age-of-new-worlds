part of 'map_screen.dart';

extension _MapScreenScene on _MapScreenState {
  void _synchronizeFlameScene() {
    _validateTurnReview(widget.controller.state);
    final showSupply = _syncSupplySelection();
    _gamepadCursor.observe(widget.controller.state);
    _synchronizeGamepadAvailability();
    switch (widget.controller.state) {
      case GameSessionReady(
        :final scene,
        :final interaction,
        :final commandFrame,
        :final research,
      ):
        final preview = switch (_turnReview) {
          _RouteReview(:final preview) => preview,
          _ => null,
        };
        _flameGame.sceneSink.replaceScene(
          MapRenderSnapshot(
            map: scene.map,
            routeReview: preview,
            showSupply: showSupply,
            interaction: preview == null
                ? interaction
                : MapInteractionState(
                    viewMode: interaction.viewMode,
                    lastMovementExecution: interaction.lastMovementExecution,
                  ),
            reference: scene.reference,
            player: scene.player,
            hiddenMapResources: hiddenMapResourcesFor(
              scene.player,
              research.options,
            ),
            commandFrame: commandFrame,
            effectEpoch: _sceneEpoch,
            feedbackLabels: switch (_localizations) {
              final l10n? => buildMapFeedbackLabels(
                scene.player.recentFeedback,
                l10n,
              ),
              null => const MapFeedbackLabels.empty(),
            },
            actionPalette: preview == null
                ? _actionPalette(interaction, scene)
                : null,
          ),
        );
      case GameSessionLoading() || GameSessionFailure():
        _flameGame.sceneSink.clearScene();
    }
    _focusPlanPreview();
    _focusAttackPreview();
    _synchronizeCityPlanning();
    _observeAutomaticTurn();
  }

  // Frame a new choice once. Rebuilds and panning must not pull the player
  // back. On cancellation, restore only within the original unit selection.
  void _focusPlanPreview({bool returnRequested = false}) {
    final ready = widget.controller.state;
    if (ready is! GameSessionReady ||
        ready.localHandoff.blocksGameplay ||
        _turnReview != null) {
      _planFrame = null;
      return;
    }
    _syncPlanChoice(ready, returnRequested);
  }

  void _syncPlanChoice(GameSessionReady ready, bool returnRequested) {
    final scope = (
      widget.controller,
      widget.controller.clientSessionIdentity?.instance,
      _flameGeneration,
      ready.recipient.actorPlayerId,
      ready.recipient.stamp.stateDigest,
      ready.interaction.selectedUnitId,
    );
    final old = _planFrame;
    final same = old != null && old.scope == scope;
    final move = ready.interaction.route;
    final returning = _isReturnPreview(
      move,
      same ? old.plan : null,
      returnRequested,
    );
    final plan = returning ? move : ready.interaction.worker?.previewedRoad;
    final camera = _flameGame.mapCamera;
    if (plan == null) {
      _planFrame = null;
      if (same) camera.restoreReview(old.camera);
      return;
    }
    if (same && identical(plan, old.plan)) return;
    final path = _previewPath(ready, returning);
    if (path == null) return;
    final frame = (
      scope: scope,
      plan: plan,
      camera: same ? old.camera : camera.reviewTransform,
    );
    _planFrame = frame;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _framePlan(path, frame),
    );
  }

  // Only an explicit return request may frame a move. Keep that frame
  // through rebuilds but leave manual route selection alone.
  bool _isReturnPreview(Object? move, Object? previous, bool requested) =>
      move != null && (requested || identical(move, previous));

  List<MapHexCoordinate>? _previewPath(GameSessionReady ready, bool returning) {
    if (returning) {
      final supply = ready.interaction.supplyRecoveryFor(ready.recipient);
      final route = ready.interaction.currentRouteFor(ready.recipient);
      if (supply == null || route == null || !supply.matchesRoute(route)) {
        return null;
      }
      return supply.path;
    }
    final road = selectedRoadPlan(ready.interaction, ready.recipient);
    return road == null ? null : [...road.path, road.destination];
  }

  void _framePlan(List<MapHexCoordinate> path, Object frame) {
    if (!mounted || _planFrame != frame || !_turnPresentationAvailable) return;
    final panel = _selectionDockKey.currentContext?.findRenderObject();
    final viewport = context.findRenderObject();
    if (panel is! RenderBox || viewport is! RenderBox || !panel.hasSize) {
      return;
    }
    final top = panel.localToGlobal(Offset.zero, ancestor: viewport).dy;
    _flameGame.mapCamera.frameReview(
      path,
      top: _planUpperEdge(viewport),
      bottom: viewport.size.height - top,
    );
  }

  double _planUpperEdge(RenderBox viewport) {
    var upper = 64 + MediaQuery.paddingOf(context).top;
    final legend = _supplyLegendKey.currentContext?.findRenderObject();
    if (legend is RenderBox && legend.hasSize && !legend.size.isEmpty) {
      final edge = legend
          .localToGlobal(
            legend.size.bottomLeft(Offset.zero),
            ancestor: viewport,
          )
          .dy;
      if (edge > upper) upper = edge;
    }
    return upper;
  }

  MapActionPaletteView? _actionPalette(
    MapInteractionState interaction,
    MapScene scene,
  ) {
    final l10n = _localizations;
    if (l10n == null || widget.controller.readOnly) return null;
    return buildMapActionPaletteView(
      interaction: interaction,
      player: scene.player,
      l10n: l10n,
    );
  }

  void _synchronizeFlameCursor() {
    _flameGame.sceneSink.replaceCursor(widget.controller.cursor.value);
  }
}

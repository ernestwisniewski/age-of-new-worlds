part of 'map_screen.dart';

sealed class _TurnReview {
  const _TurnReview(this.player, this.session);

  final PlayerMapView player;
  final Object session;
}

final class _EndTurnReview extends _TurnReview {
  const _EndTurnReview(super.player, super.session, this.risks);

  final List<EndTurnRisk> risks;
}

final class _RouteReview extends _TurnReview {
  _RouteReview(
    this.scene,
    Object session,
    this.risks,
    this.stopped,
    this.bypasses,
  ) : super(scene.player, session);

  final MapScene scene;
  final List<TurnRouteRisk> risks;
  final List<VisibleUnitView> stopped;
  final List<BypassAlert> bypasses;
  int get count => risks.length + stopped.length + bypasses.length;
  bool get isEmpty => count == 0;
  Set<String> otherBypasses(String id) => {
    for (final alert in bypasses)
      if (alert.worker.id != id) alert.worker.id,
  };

  MapRouteReview? preview;
  MapReviewCamera? savedCamera;
}

extension _MapScreenTurnReview on _MapScreenState {
  Object get _turnSession =>
      widget.controller.clientSessionIdentity?.instance ?? widget.controller;

  // Run after handoff and playback, before automatic navigation can select
  // a different unit or submit an otherwise empty turn.
  Future<bool> _reviewPlannedRoutes(bool Function() available) async {
    final state = widget.controller.state;
    if (state is! GameSessionReady || !_canInspectRoutes(state)) return true;
    final player = state.recipient;
    final session = _turnSession;
    final scope = (
      session,
      player.actorPlayerId,
      player.turn,
      player.stamp.revision,
    );
    if (_routeReviewPause == scope) return true;
    final pending = _remainingRouteReview;
    final remaining = pending?.scope == scope ? pending : null;
    bool active() => available() && _reviewStillCurrent(state, session);
    final bypasses = await _bypassMonitor.review(
      player,
      session: session,
      active: active,
      resume: remaining?.bypasses,
      inspect: (id) => widget.controller.inspectBypass(state, id, active),
    );
    if (bypasses == null || !active()) return true;
    _remainingRouteReview = null;
    final review = _collectAlerts(
      state.scene,
      session,
      bypasses,
      remaining?.units,
      remaining?.stopped,
    );
    if (review.isEmpty) return false;

    // Wait for a new revision or a manual action after dismissal.
    _routeReviewPause = scope;
    _showTurnReview(review);
    return true;
  }

  _RouteReview _collectAlerts(
    MapScene scene,
    Object session,
    List<BypassAlert> bypasses,
    Set<String>? units,
    Map<String, MapHexCoordinate>? stoppedIds,
  ) {
    final player = scene.player;
    final risks = units == null
        ? _routeMonitor.review(player, session: session)
        : turnRouteRisks(
            player,
          ).where((risk) => units.contains(risk.unit.id)).toList();
    final stopped = _supplyMonitor.review(
      player,
      session: session,
      resume: stoppedIds ?? const {},
    );
    return _RouteReview(scene, session, risks, stopped, bypasses);
  }

  bool _canInspectRoutes(GameSessionReady state) =>
      !state.diplomacy.commandPending &&
      !state.research.commandPending &&
      !state.interaction.selectionCommandPending &&
      !state.interaction.researchFocused &&
      state.interaction.production?.overlayOpen != true;

  void _requestManualEnd() => _reviewBeforeEnd(automatic: false);

  void _requestAutomaticEnd() => _reviewBeforeEnd(automatic: true);

  // Called only after navigation has validated an empty pending-work list.
  void _reviewBeforeEnd({required bool automatic}) {
    if (!mounted || !_turnPresentationAvailable) return;
    final controller = widget.controller;
    final state = controller.state;
    if (state is! GameSessionReady || !state.recipient.turnView.canEndTurn) {
      return;
    }
    final player = state.recipient;
    final risks = endTurnRisks(player);
    if (risks.isEmpty) {
      controller.endTurn();
      return;
    }

    // Closing a modal or selecting a spent unit wakes automatic navigation.
    // Review once per turn while risk persists, but allow a manual retry.
    final scope = (
      controller,
      controller.clientSessionIdentity?.instance,
      player.actorPlayerId,
      player.turn,
    );
    if (automatic && scope == _reviewedTurn) return;
    _reviewedTurn = scope;
    _showTurnReview(_EndTurnReview(player, _turnSession, risks));
  }

  void _validateTurnReview(GameSessionState state) {
    _checkBypassDecision(state);
    final review = _turnReview;
    if (review == null) return;
    if (!_isCurrentReview(review, state)) {
      if (review is _RouteReview) _discardRouteMap(review, state);
      _turnReview = null;
      _restoreReviewFocus();
    }
  }

  bool _isCurrentReview(_TurnReview review, GameSessionState state) =>
      state is GameSessionReady &&
      identical(review.player, state.recipient) &&
      identical(review.session, _turnSession) &&
      _canReview(state) &&
      switch (review) {
        _RouteReview() => _canInspectRoutes(state),
        _EndTurnReview() =>
          state.recipient.turnView.canEndTurn && _stillEmpty(state),
      };

  bool _canReview(GameSessionReady state) =>
      widget.interactionEnabled &&
      !widget.controller.readOnly &&
      !widget.controller.networkConnection.blocksGameplay &&
      !state.localHandoff.blocksGameplay &&
      !state.localAiTurn.blocksGameplay &&
      !state.turnAction.inFlight &&
      state.commandFrame == null;

  bool _stillEmpty(GameSessionReady state) {
    final work = state.turnAction.pendingWork.view;
    return work != null &&
        work.canActivate &&
        work.actions.isEmpty &&
        work.actorPlayerId == state.recipient.actorPlayerId &&
        work.stamp.matches(state.recipient.stamp);
  }

  Widget? _reviewDialog() {
    final review = _turnReview;
    return switch (review) {
      null => null,
      _RouteReview() => TurnRouteRiskDialog(
        key: ObjectKey(review),
        scene: review.scene,
        risks: review.risks,
        stopped: review.stopped,
        bypasses: review.bypasses,
        onBypass: (alert, cancel) =>
            unawaited(_resolveBypass(review, alert, cancel: cancel)),
        onFind: (risk, active) => _findRouteChange(review, risk, active),
        mapPreview: review.preview,
        onPreview: (preview) => _showRouteMap(review, preview),
        onFrame: (preview, top, bottom) =>
            _frameRouteMap(review, preview, top, bottom),
        onClose: () => _resolveReview(review),
        onUnit: (id) => _resolveReview(review, unitId: id),
      ),
      _EndTurnReview() => EndTurnRiskDialog(
        turn: review.player.turn,
        risks: review.risks,
        onCancel: () => _resolveReview(review),
        onConfirm: () => _resolveReview(review, confirm: true),
        onUnit: (id) => _resolveReview(review, unitId: id),
      ),
    };
  }

  void _resolveReview(
    _TurnReview review, {
    String? unitId,
    bool confirm = false,
  }) {
    if (!mounted || !identical(review, _turnReview)) return;
    _showTurnReview(null);
    _restoreReviewFocus();
    if (!_turnPresentationAvailable) return;
    final controller = widget.controller;
    final state = controller.state;
    if (!_isCurrentReview(review, state)) return;
    if (confirm && review is _EndTurnReview) {
      controller.endTurn();
    } else if (unitId != null && state is GameSessionReady) {
      _openReviewedUnit(review, state, unitId);
    }
  }

  void _openReviewedUnit(
    _TurnReview review,
    GameSessionReady state,
    String unitId,
  ) {
    if (review is _RouteReview &&
        review.stopped.any((unit) => unit.id == unitId)) {
      _findNewReturn(state, unitId);
    } else {
      _visitTurnUnit(state, unitId);
    }
  }

  void _restoreReviewFocus() {
    // When gamepad navigation is off, the modal still took keyboard focus.
    // Wait until ExcludeFocus has released the viewport.
    if (_gamepadSettings.enabled) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _turnPresentationAvailable &&
          !_gamepadNavigation.hasOpenPanel) {
        _flameFocusNode.requestFocus();
      }
    });
  }

  void _visitTurnUnit(GameSessionReady state, String unitId) {
    final unit = state.recipient.controlledUnitById(unitId);
    if (unit == null) return;
    if (state.interaction.selectedUnitId == unit.id) {
      _focusUnitMarker(_flameGame, widget.controller, unit);
    } else {
      widget.controller.selectUnit(
        unit.id,
        expectedCoordinate: unit.coordinate,
      );
    }
  }
}

// Returning to an already selected unit after Escape should restore its
// withdrawal choices without reloading the unit or replacing an open preview.
void _resumeWithdrawal(MapPresentationController controller, String id) {
  final state = controller.state;
  if (state is! GameSessionReady || controller.readOnly) return;
  final interaction = state.interaction;
  if (interaction.selectedUnitId != id ||
      interaction.moveTargeting ||
      interaction.route != null ||
      !controller.canToggleMoveTargeting ||
      state.recipient.diplomacy.messages.isEmpty) {
    return;
  }
  final targets = projectMoveTargets(
    map: state.scene.map,
    player: state.recipient,
    interaction: interaction.copyWith(moveTargeting: true),
  );
  if (targets.withdrawal != null) controller.toggleMoveTargeting();
}

void _focusUnitMarker(
  AonwFlameGame game,
  MapPresentationController controller,
  VisibleUnitView unit,
) {
  _resumeWithdrawal(controller, unit.id);
  // Stacked units can have distinct offsets from their city's center.
  final marker = game.world.unitLayer.componentForUnit(unit.id);
  if (marker == null) {
    game.mapCamera.centerOnHex(unit.coordinate);
    return;
  }
  final point = marker.visualCenter;
  game.mapCamera.smoothCenterOnWorld((x: point.dx, y: point.dy));
}

part of 'map_screen.dart';

extension _MapScreenRouteChange on _MapScreenState {
  bool _activeRouteReview(_RouteReview review) =>
      mounted &&
      identical(_turnReview, review) &&
      _routeVisible &&
      _lifecycleState == AppLifecycleState.resumed &&
      _isCurrentReview(review, widget.controller.state);

  Future<TurnRouteOffer?> _findRouteChange(
    _RouteReview review,
    TurnRouteRisk risk,
    bool Function() active,
  ) async {
    bool valid() => active() && _activeRouteReview(review);
    if (!valid() || !review.risks.contains(risk)) return null;
    final controller = widget.controller;
    final state = controller.state as GameSessionReady;
    final options = await controller.probeRouteChange(
      state,
      risk.unit.id,
      routeChangeTargets(review.scene.map, review.player, risk),
      valid,
    );
    if (options == null || !valid()) return null;
    final plans = saferRoutes(
      review.player,
      risk,
      options.routes,
      options.logistics,
    );
    return (
      alternatives: plans,
      unitsPerPoint: options.logistics.movementUnitsPerPoint,
      confirm: (TurnRouteAlternative plan) {
        if (plans.contains(plan)) {
          unawaited(_changeRoute(review, options, plan));
        }
      },
    );
  }

  Future<void> _changeRoute(
    _RouteReview review,
    RouteChangeOptions options,
    TurnRouteAlternative plan,
  ) async {
    if (!_activeRouteReview(review)) return;
    if (review.preview != null) _showRouteMap(review, null);
    _showTurnReview(null);
    _restoreReviewFocus();
    if (!_turnPresentationAvailable) return;
    final controller = widget.controller;
    final accepted = await controller.confirmRouteChange(
      options,
      route: plan.route,
      cityId: plan.cityId,
    );
    if (accepted && mounted && identical(controller, widget.controller)) {
      _resumeOtherAlerts(review, options.logistics.unitId);
    }
  }

  void _resumeOtherAlerts(_RouteReview review, String changedUnitId) {
    if (review.count < 2 || !identical(review.session, _turnSession)) {
      return;
    }
    final state = widget.controller.state;
    if (state is! GameSessionReady) return;
    final player = state.recipient;
    if (player.actorPlayerId != review.player.actorPlayerId ||
        player.turn != review.player.turn) {
      return;
    }

    // Reassess the other alerts after playback on the new snapshot. Never
    // reuse the old unit or its plan once an order has been accepted.
    _remainingRouteReview = (
      scope: (
        _turnSession,
        player.actorPlayerId,
        player.turn,
        player.stamp.revision,
      ),
      bypasses: review.otherBypasses(changedUnitId),
      stopped: {
        for (final unit in review.stopped)
          if (unit.id != changedUnitId) unit.id: unit.coordinate,
      },
      units: {
        for (final risk in review.risks)
          if (risk.unit.id != changedUnitId) risk.unit.id,
      },
    );
    _requestAutomaticTurn();
  }
}

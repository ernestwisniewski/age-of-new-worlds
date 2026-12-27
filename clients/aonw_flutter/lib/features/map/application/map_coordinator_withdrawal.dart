part of 'map_coordinator.dart';

enum WithdrawalRouteResult { previewed, unavailable, failed, cancelled }

extension MapCoordinatorWithdrawal on MapCoordinator {
  /// Probes never select a tile or issue a command. Keep the map interactive
  /// and publish only the winner if the player is still choosing this move.
  Future<WithdrawalRouteResult> previewWithdrawalRoute(
    GameSessionReady expected,
    List<MapHexCoordinate> targets,
    Comparator<RoutePlanView> compare,
  ) async {
    if (_withdrawalSearchGeneration == _interactionGeneration ||
        _withdrawalSelection(expected) == null) {
      return WithdrawalRouteResult.cancelled;
    }
    final unit = expected.recipient.controlledUnitById(
      expected.interaction.selectedUnitId!,
    )!;
    if (!_unitVisibleAt(expected, unit.coordinate) ||
        unit.queuedTarget != null ||
        unit.merchantRoute != null) {
      return WithdrawalRouteResult.cancelled;
    }
    final generation = ++_interactionGeneration;
    _withdrawalSearchGeneration = generation;
    try {
      return await _probeWithdrawalRoutes(
        expected,
        generation,
        unit,
        targets,
        compare,
      );
    } finally {
      if (_withdrawalSearchGeneration == generation) {
        _withdrawalSearchGeneration = null;
      }
    }
  }

  GameSessionReady? _withdrawalSelection(GameSessionReady expected) {
    final current = _routeProbeState(expected);
    return current != null && _choosingWithdrawal(current) ? current : null;
  }

  GameSessionReady? _routeProbeState(GameSessionReady expected) {
    final current = _availableSelectionState();
    if (current == null ||
        _disposed ||
        readOnly ||
        !identical(current.interaction, expected.interaction) ||
        !identical(current.recipient, expected.recipient) ||
        current.inspection != null ||
        !_canReadTurnWork(current)) {
      return null;
    }
    return current;
  }

  Future<WithdrawalRouteResult> _probeWithdrawalRoutes(
    GameSessionReady expected,
    int generation,
    VisibleUnitView unit,
    List<MapHexCoordinate> targets,
    Comparator<RoutePlanView> compare,
  ) async {
    RoutePlanView? best;
    for (final target in _routeCandidates(
      expected,
      targets,
      excludeReachable: true,
    )) {
      final completion = await _movement.probeRoutePlan(
        expectedRevision: expected.recipient.stamp.revision,
        unitId: unit.id,
        target: target,
      );
      final current = _withdrawalSelection(expected);
      if (current == null || generation != _interactionGeneration) {
        return WithdrawalRouteResult.cancelled;
      }
      if (!_validProbe(current, completion, target, unit)) {
        return WithdrawalRouteResult.failed;
      }
      final route = completion.result;
      if (route == null ||
          route.estimatedTurns <= 1 ||
          !_visibleRoute(current, route)) {
        continue;
      }
      if (best == null || compare(route, best) < 0) best = route;
    }
    return _publishWithdrawalRoute(generation, best);
  }

  bool _validProbe(
    GameSessionReady current,
    MovementCommandCompletion<RoutePlanView?> completion,
    MapHexCoordinate target,
    VisibleUnitView unit,
  ) {
    if (completion.resyncedPlayer != null) {
      _setState(_movementFailureState(current, completion));
    }
    if (completion.failure != null) return false;
    final route = completion.result;
    return route == null || _matchesRouteQuery(current, route, target, unit);
  }

  WithdrawalRouteResult _publishWithdrawalRoute(
    int generation,
    RoutePlanView? best,
  ) {
    if (best == null) return WithdrawalRouteResult.unavailable;
    final ready = _currentInteraction(generation);
    if (ready == null) return WithdrawalRouteResult.cancelled;
    _setState(
      ready.withInteraction(
        ready.interaction.copyWith(
          selected: best.target,
          route: best,
          withdrawalSuggested: true,
          clearMovementError: true,
        ),
      ),
    );
    return WithdrawalRouteResult.previewed;
  }
}

bool _choosingWithdrawal(GameSessionReady state) {
  final selection = state.interaction;
  return selection.moveTargeting &&
      selection.route == null &&
      !selection.researchFocused &&
      selection.selectionCommandsReady &&
      !selection.hasExclusiveOrder &&
      !_otherTargetingMode(state) &&
      _canStartMoveTargeting(state);
}

Set<MapHexCoordinate> _routeCandidates(
  GameSessionReady state,
  List<MapHexCoordinate> targets, {
  bool excludeReachable = false,
}) {
  final player = state.recipient;
  final candidates = <MapHexCoordinate>{};
  for (final target in targets) {
    if (!state.scene.map.contains(target) ||
        player.fog.visibilityAt(target) != MapFogVisibilityView.visible ||
        (excludeReachable &&
            state.interaction.reachable!.tileAt(target) != null) ||
        player.controlledUnitAt(target) != null ||
        player.hasVisibleForeignTargetAt(target)) {
      continue;
    }
    candidates.add(target);
    if (candidates.length == 8) break;
  }
  return candidates;
}

bool _matchesRouteQuery(
  GameSessionReady state,
  RoutePlanView route,
  MapHexCoordinate target,
  VisibleUnitView unit,
) =>
    route.stamp.matches(state.recipient.stamp) &&
    route.unitId == unit.id &&
    route.target == target &&
    route.steps.length >= 2 &&
    route.steps.first.coordinate == unit.coordinate &&
    route.steps.last.coordinate == route.destination &&
    _withdrawalTimingMatches(route);

bool _withdrawalTimingMatches(RoutePlanView route) {
  final turns = route.stepTurns;
  if (turns.length != route.steps.length ||
      turns.first != 1 ||
      turns.last != route.estimatedTurns) {
    return false;
  }
  for (var index = 1; index < turns.length; index++) {
    final delta = turns[index] - turns[index - 1];
    if (delta < 0 || delta > 1) return false;
  }
  return true;
}

bool _visibleRoute(GameSessionReady state, RoutePlanView route) =>
    route.target == route.destination &&
    route.steps.every(
      (step) =>
          state.scene.map.contains(step.coordinate) &&
          state.recipient.fog.visibilityAt(step.coordinate) ==
              MapFogVisibilityView.visible,
    );

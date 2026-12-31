part of 'map_coordinator.dart';

enum SupplyRecoveryResult { previewed, cancelled, failed }

extension MapCoordinatorSupplyRecovery on MapCoordinator {
  /// Validate a single ordinary movement preview before offering confirmation.
  /// A repeated tap must never turn a preview request into a move command.
  Future<SupplyRecoveryResult> previewSupplyRecovery(
    GameSessionReady expected, {
    bool Function()? active,
  }) async {
    if (!_canPreviewReturn(expected)) return SupplyRecoveryResult.cancelled;
    final proposal = expected.interaction.supplyRecoveryFor(expected.recipient);
    if (proposal == null) return SupplyRecoveryResult.cancelled;
    final unit = expected.recipient.controlledUnitById(
      expected.interaction.selectedUnitId!,
    )!;
    final generation = ++_interactionGeneration;
    _routeSearchGeneration = generation;
    try {
      final result = await _movement.probeRoutePlan(
        expectedRevision: expected.recipient.stamp.revision,
        unitId: unit.id,
        target: proposal.target,
      );
      final current = _routeProbeState(expected);
      if (current == null ||
          _interactionGeneration != generation ||
          active?.call() == false) {
        return SupplyRecoveryResult.cancelled;
      }
      return _publishSupplyRecovery(current, result, proposal, unit);
    } finally {
      if (_routeSearchGeneration == generation) _routeSearchGeneration = null;
    }
  }

  SupplyRecoveryResult _publishSupplyRecovery(
    GameSessionReady current,
    MovementCommandCompletion<RoutePlanView?> result,
    ArmySupplyRecoveryView proposal,
    VisibleUnitView unit,
  ) {
    final route = result.result;
    if (!_validProbe(current, result, proposal.target, unit) ||
        route == null ||
        !_visibleRoute(current, route) ||
        !proposal.matchesRoute(route)) {
      return SupplyRecoveryResult.failed;
    }
    _setState(
      current.withInteraction(
        current.interaction.copyWith(
          selected: route.target,
          route: route,
          moveTargeting: true,
          suggestion: MoveSuggestion.supplyRecovery,
          clearMovementError: true,
        ),
      ),
    );
    return SupplyRecoveryResult.previewed;
  }

  bool _canPreviewReturn(GameSessionReady expected) =>
      _routeSearchGeneration != _interactionGeneration &&
      _routeProbeState(expected) != null &&
      expected.interaction.route == null &&
      _canStartMoveTargeting(expected);
}

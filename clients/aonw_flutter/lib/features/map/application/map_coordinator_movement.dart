part of 'map_coordinator.dart';

extension MapCoordinatorMovement on MapCoordinator {
  bool get canConfirmMove => _moveDecision != null;

  (GameSessionReady, RoutePlanView)? get _moveDecision {
    final current = _availableSelectionState();
    if (current == null || readOnly || current.inspection != null) {
      return null;
    }
    final route = current.interaction.currentRouteFor(current.recipient);
    if (route == null) return null;
    if (current.interaction.returningToSupply) {
      final proposal = current.interaction.supplyRecoveryFor(current.recipient);
      if (proposal == null || !proposal.matchesRoute(route)) return null;
    }
    return (current, route);
  }

  Future<void> _confirmMove() async {
    final decision = _moveDecision;
    if (decision == null) return;
    final (current, route) = decision;
    await _dispatchMove(current, route);
  }

  Future<bool> _dispatchMove(
    GameSessionReady current,
    RoutePlanView route,
  ) async {
    final unitId = route.unitId;
    final generation = ++_interactionGeneration;
    _setState(
      current.withInteraction(
        current.interaction.copyWith(
          movementPending: true,
          clearMovementError: true,
        ),
      ),
    );
    final completion = await _movement.moveUnit(
      expectedRevision: current.recipient.stamp.revision,
      unitId: unitId,
      target: route.target,
      returnToSupply: current.interaction.returningToSupply,
    );
    final ready = _currentInteraction(generation);
    if (ready == null) return false;
    _completeMovement(ready, current, completion, unitId, route);
    return completion.result?.accepted ?? false;
  }

  void _completeMovement(
    GameSessionReady ready,
    GameSessionReady original,
    MovementCommandCompletion<MoveUnitResultView> completion,
    String unitId,
    RoutePlanView route,
  ) {
    if (completion.failure != null) {
      _setState(_movementFailureState(ready, completion));
    } else {
      _setState(
        _moveResultState(ready, completion.result!, unitId, route.destination),
      );
      if (completion.result!.accepted) {
        _refreshUnitOptions(unitId);
        unawaited(
          _loadMovementAvailability(
            unitId,
            retainTargeting: original.interaction.moveTargeting,
          ),
        );
      }
    }
  }

  void _refreshUnitOptions(String unitId) {
    final current = _state;
    if (current is! GameSessionReady ||
        current.recipient.controlledUnitById(unitId) == null) {
      return;
    }
    _logistics.load(
      unitId: unitId,
      readScope: _unitActionOptionsScope,
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
    );
  }
}

GameSessionReady _moveResultState(
  GameSessionReady current,
  MoveUnitResultView result,
  String unitId,
  MapHexCoordinate routeDestination,
) {
  if (!result.accepted) {
    return current.withInteraction(
      current.interaction.copyWith(
        movementPending: false,
        movementError: MapMovementFailure.rejected(result.rejectionCode!),
      ),
    );
  }
  final player = result.player!;
  final unit = player.controlledUnitById(unitId);
  final movedCoordinate = unit?.coordinate ?? routeDestination;
  return current
      .withRecipient(player)
      .withInteraction(
        current.interaction.copyWith(
          selected: movedCoordinate,
          selectedUnitId: unitId,
          clearSelectedUnit: unit == null,
          moveTargeting: false,
          clearCity: true,
          clearReachable: true,
          clearRoute: true,
          actionDeck: ActionDeckViewState(unitId: unitId),
          clearActionDeck: unit == null,
          unitLogistics: UnitLogisticsState.loading(unitId),
          clearUnitLogistics: unit == null,
          worker: unit?.kind == VisibleUnitKind.worker
              ? WorkerState.loading(unitId)
              : null,
          clearWorker: unit?.kind != VisibleUnitKind.worker,
          clearProduction: true,
          clearArtifact: true,
          clearCombat: true,
          movementPending: false,
          clearMovementError: true,
          lastMovementExecution: result.execution,
        ),
      );
}

GameSessionReady _movementFailureState<T>(
  GameSessionReady current,
  MovementCommandCompletion<T> completion,
) {
  final player = completion.resyncedPlayer;
  final synchronized = player == null ? current : current.withRecipient(player);
  return synchronized.withInteraction(
    synchronized.interaction.copyWith(
      movementPending: false,
      movementError: completion.failure!,
    ),
  );
}

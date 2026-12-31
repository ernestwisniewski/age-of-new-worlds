part of 'map_coordinator.dart';

extension _MapCoordinatorUpdates on MapCoordinator {
  void _publishState(GameSessionState value) {
    if (_disposed) return;
    final previous = _state;
    final combatState = _prepareCombatInteraction(previous, value);
    final unitOptions = _prepareUnitActionOptions(previous, combatState);
    final logisticsOptions = _prepareUnitLogisticsOptions(
      previous,
      unitOptions.state,
    );
    final worker = _prepareWorkerOptions(previous, logisticsOptions.state);
    final turnWork = _prepareTurnWork(previous, worker.state);
    final next = _prepareMerchantSelection(turnWork.state);
    _state = next;
    _changes.add(next);
    _refreshProductionInspection(previous, next);
    _refreshCityInspection(previous, next);
    if (unitOptions.load) {
      _scheduleUnitActionOptions(next as GameSessionReady);
    }
    if (logisticsOptions.load) {
      _scheduleUnitLogisticsOptions(next as GameSessionReady);
    }
    if (worker.load) _scheduleWorkerOptions(next as GameSessionReady);
    if (turnWork.load) _scheduleTurnWork(next as GameSessionReady);
    if (_shouldLoadResearch(previous, next)) {
      scheduleMicrotask(() {
        if (_disposed) return;
        _research.load(
          readState: () => _state,
          publish: _setState,
          isDisposed: () => _disposed,
        );
      });
    }
  }

  // An unrelated order can advance the revision while a worker stays selected.
  // Refresh once here for all recipient changes, including worker orders and moves.
  ({GameSessionState state, bool load}) _prepareWorkerOptions(
    GameSessionState previous,
    GameSessionState next,
  ) {
    if (next is! GameSessionReady || previous is! GameSessionReady) {
      return (state: next, load: false);
    }
    final selection = next.interaction;
    final worker = selection.worker;
    if (worker == null) return (state: next, load: false);
    final player = next.recipient;
    if (previous.recipient.actorPlayerId != player.actorPlayerId ||
        !_canQueryWorker(next, worker.unitId)) {
      return (
        state: next.withInteraction(selection.copyWith(clearWorker: true)),
        load: false,
      );
    }
    if (_sameMovementStamp(previous.recipient.stamp, player.stamp) &&
        _unitActionQueriesSuspended(previous) ==
            _unitActionQueriesSuspended(next)) {
      return (state: next, load: false);
    }
    final request = WorkerState(
      unitId: worker.unitId,
      loading: true,
      lastAutomation: worker.loading ? worker.lastAutomation : null,
    );
    return (
      state: next.withInteraction(selection.copyWith(worker: request)),
      load: !_unitActionQueriesSuspended(next),
    );
  }

  bool _canQueryWorker(GameSessionReady state, String unitId) {
    final unit = state.recipient.controlledUnitById(unitId);
    return state.interaction.selectedUnitId == unitId &&
        unit != null &&
        unit.kind == VisibleUnitKind.worker &&
        _unitVisibleAt(state, unit.coordinate);
  }

  void _scheduleWorkerOptions(GameSessionReady requested) {
    final worker = requested.interaction.worker!;
    scheduleMicrotask(() {
      final current = _state;
      if (_disposed ||
          current is! GameSessionReady ||
          !identical(current.interaction.worker, worker)) {
        return;
      }
      unawaited(
        _workers.load(
          unitId: worker.unitId,
          readState: () => _state,
          publish: _setState,
          isDisposed: () => _disposed,
        ),
      );
    });
  }
}

bool _shouldLoadResearch(GameSessionState previous, GameSessionState next) {
  if (next is! GameSessionReady ||
      !next.research.loading ||
      next.localAiTurn.inFlight) {
    return false;
  }
  final before = previous is GameSessionReady ? previous.research : null;
  return (previous is GameSessionReady && previous.localAiTurn.inFlight) ||
      before == null ||
      !before.loading ||
      before.requestedRevision != next.research.requestedRevision;
}

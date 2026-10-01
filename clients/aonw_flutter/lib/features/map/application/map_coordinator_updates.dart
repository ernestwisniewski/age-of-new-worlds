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
    final turnWork = _prepareTurnWork(previous, logisticsOptions.state);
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

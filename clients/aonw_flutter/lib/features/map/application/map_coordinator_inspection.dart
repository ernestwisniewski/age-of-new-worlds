part of 'map_coordinator.dart';

extension MapCoordinatorInspection on MapCoordinator {
  Future<ActivityHistoryView?> latestActivityForNotifications() {
    if (readOnly || !_inspectionActive()) return Future.value(null);
    final generation = _loadGeneration;
    return _activity.readLatest(
      readState: () => _state,
      isDisposed: () => !_isCurrent(generation) || !_inspectionActive(),
    );
  }

  void inspectActivity({ActivityCategoryView? category, bool earlier = false}) {
    if (!_inspectionActive()) return;
    final generation = _loadGeneration;
    unawaited(
      _activity.inspect(
        category: category,
        earlier: earlier,
        readState: () => _state,
        publish: _setState,
        isDisposed: () => !_isCurrent(generation),
      ),
    );
  }

  void closeActivity() =>
      _activity.close(readState: () => _state, publish: _setState);

  void inspectEmpire() {
    if (!_inspectionActive()) return;
    final generation = _loadGeneration;
    unawaited(
      _empire.inspect(
        readState: () => _state,
        publish: _setState,
        isDisposed: () => !_isCurrent(generation),
      ),
    );
  }

  void closeEmpireOverview() =>
      _empire.close(readState: () => _state, publish: _setState);

  void inspectHex(MapHexCoordinate coordinate) {
    if (_inspectableHex(coordinate) == null) return;
    final generation = _loadGeneration;
    unawaited(
      _hexInspection.inspect(
        coordinate: coordinate,
        readState: () => _state,
        publish: _setState,
        isDisposed: () => !_isCurrent(generation),
      ),
    );
  }

  void closeHexInspection() =>
      _hexInspection.close(readState: () => _state, publish: _setState);

  void inspectDiplomacyHistory(String counterpart, {bool earlier = false}) {
    if (!_inspectionActive()) return;
    final generation = _loadGeneration;
    unawaited(
      _diplomacyHistory.inspect(
        counterpartPlayerId: counterpart,
        earlier: earlier,
        readState: () => _state,
        publish: _setState,
        isDisposed: () => !_isCurrent(generation),
      ),
    );
  }

  void closeDiplomacyHistory() =>
      _diplomacyHistory.close(readState: () => _state, publish: _setState);
  void inspectResourceTradeOffers(String counterpart) {
    if (!_inspectionActive()) return;
    final generation = _loadGeneration;
    unawaited(
      _resourceTradeOffers.inspect(
        counterpartPlayerId: counterpart,
        readState: () => _state,
        publish: _setState,
        isDisposed: () => !_isCurrent(generation),
      ),
    );
  }

  void closeResourceTradeOffers() =>
      _resourceTradeOffers.close(readState: () => _state, publish: _setState);
}

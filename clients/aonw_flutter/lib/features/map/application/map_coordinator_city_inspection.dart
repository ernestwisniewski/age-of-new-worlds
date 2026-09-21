part of 'map_coordinator.dart';

extension MapCoordinatorCityInspection on MapCoordinator {
  void _refreshCityInspection(
    GameSessionState previous,
    GameSessionState next,
  ) {
    if (previous is! GameSessionReady ||
        next is! GameSessionReady ||
        _recipientInspectionIdentity(previous) ==
            _recipientInspectionIdentity(next)) {
      return;
    }
    final city = next.interaction.city;
    if (city?.cityId == null ||
        city!.loading ||
        city.commandPending ||
        city.failure != null) {
      return;
    }
    scheduleMicrotask(() {
      if (_disposed || !_inspectionActive()) return;
      final current = _state;
      if (current is! GameSessionReady) return;
      final selected = current.interaction.city;
      if (selected?.cityId == null ||
          selected!.loading ||
          selected.commandPending ||
          selected.inspection != null) {
        return;
      }
      _cities.inspect(
        cityId: selected.cityId!,
        readState: () => _state,
        publish: _setState,
        isDisposed: () => _disposed,
      );
    });
  }
}

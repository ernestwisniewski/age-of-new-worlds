part of 'map_coordinator.dart';

extension MapCoordinatorCityInspection on MapCoordinator {
  void inspectStabilityBuildings(String cityId) {
    final current = _turnNavigationState();
    if (current == null || current.commandFrame != null) return;
    final city = current.recipient.controlledCityById(cityId);
    if (city == null || city.ownedDetails == null) return;
    _interactionGeneration += 1;
    _selectCity(current, city.center, city, stabilityBuildings: true);
  }

  void _selectCityById(String cityId, {MapHexCoordinate? tappedAt}) {
    final current = _availableSelectionState();
    if (current == null) return;
    final city = current.recipient.cityById(cityId);
    if (city == null) return;
    if (tappedAt != null) {
      if (city.center != tappedAt) return;
      // Let the active order consume the city's hex, including merchant trips.
      if (current.interaction.moveTargeting || _otherTargetingMode(current)) {
        unawaited(_select(tappedAt));
        return;
      }
    }
    _interactionGeneration += 1;
    _selectCity(current, city.center, city);
  }

  void _selectCity(
    GameSessionReady current,
    MapHexCoordinate coordinate,
    CityView city, {
    bool stabilityBuildings = false,
  }) {
    final owned = city.ownedDetails != null;
    _setState(
      current.withInteraction(
        current.interaction.copyWith(
          researchFocused: false,
          selected: coordinate,
          clearSelectedUnit: true,
          clearReachable: true,
          clearRoute: true,
          clearActionDeck: true,
          clearUnitLogistics: true,
          clearWorker: true,
          production: owned
              ? ProductionState.loading(
                  city.id,
                  catalogOpen: stabilityBuildings,
                  stabilityOnly: stabilityBuildings,
                )
              : null,
          clearProduction: !owned,
          artifact: const ArtifactState(),
          clearCombat: true,
          city: owned
              ? CityState.loadingCity(city.id)
              : CityState(cityId: city.id),
          movementPending: false,
          moveTargeting: false,
          clearMovementError: true,
        ),
      ),
    );
    if (owned) {
      _cities.inspect(
        cityId: city.id,
        readState: () => _state,
        publish: _setState,
        isDisposed: () => _disposed,
      );
      _production.load(
        cityId: city.id,
        readState: () => _state,
        publish: _setState,
        isDisposed: () => _disposed,
      );
    }
  }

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

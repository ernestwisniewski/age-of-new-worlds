part of 'map_coordinator.dart';

extension MapCoordinatorActions on MapCoordinator {
  void inspectSelectedCity(String cityId) {
    final current = _state;
    if (current is! GameSessionReady ||
        !_inspectionActive() ||
        current.localHandoff.blocksGameplay) {
      return;
    }
    final city = current.recipient.cityById(cityId);
    if (city == null) return;
    _setState(
      current.withInteraction(
        current.interaction.copyWith(
          selected: city.center,
          clearSelectedUnit: true,
          clearReachable: true,
          clearRoute: true,
          clearActionDeck: true,
          clearUnitLogistics: true,
          clearWorker: true,
          production: city.ownedDetails == null
              ? null
              : ProductionState.loading(cityId),
          clearProduction: city.ownedDetails == null,
          artifact: const ArtifactState(),
          clearCombat: true,
          city: city.ownedDetails == null
              ? CityState(cityId: cityId)
              : CityState.loadingCity(cityId),
        ),
      ),
    );
    if (city.ownedDetails != null) {
      _cities.inspect(
        cityId: cityId,
        readState: () => _state,
        publish: _setState,
        isDisposed: () => _disposed,
      );
      _production.load(
        cityId: cityId,
        readState: () => _state,
        publish: _setState,
        isDisposed: () => _disposed,
      );
    }
  }

  void startCityManagement(CityManagementMode mode) {
    if (!_gameplayActive()) return;
    _cities.startManagement(
      mode: mode,
      readState: () => _state,
      publish: _setState,
    );
  }

  void cancelCityManagement() {
    if (!_gameplayActive()) return;
    _cities.cancelManagement(readState: () => _state, publish: _setState);
  }

  void selectCityManagementHex(MapHexCoordinate coordinate) {
    if (!_gameplayActive()) return;
    final state = _state;
    if (state is! GameSessionReady) return;
    final action = _cityManagementAction(state.interaction.city, coordinate);
    if (action != null) executeCityAction(action);
  }

  void executeCityAction(CityActionView action) {
    if (!_gameplayActive()) return;
    _cities.execute(
      action: action,
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
      onSelectionRetained: (cityId) {
        final state = _state;
        if (state is! GameSessionReady ||
            state.interaction.city?.cityId != cityId) {
          return;
        }
        _setState(
          state.withInteraction(
            state.interaction.copyWith(
              production: ProductionState.loading(cityId),
            ),
          ),
        );
        _production.load(
          cityId: cityId,
          readState: () => _state,
          publish: _setState,
          isDisposed: () => _disposed,
        );
      },
    );
  }

  void setProductionCatalogOpen(bool open) {
    // Closing leaves the city selected. Both pending reads can still finish
    // and publish their results without reopening the catalog.
    final current = _availableSelectionState(allowCityReads: !open);
    final production = current?.interaction.production;
    if (current == null ||
        production == null ||
        current.interaction.city?.managementMode != null ||
        current.interaction.city?.cityId != production.cityId ||
        current.recipient.controlledCityById(production.cityId) == null ||
        production.catalogOpen == open) {
      return;
    }
    _setState(
      current.withInteraction(
        current.interaction.copyWith(
          production: production.copyWith(
            catalogOpen: open,
            clearInspection: !open,
          ),
        ),
      ),
    );
  }

  void executeProductionAction(ProductionActionView action) {
    if (!_gameplayActive()) return;
    _production.execute(
      action: action,
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
    );
  }

  void executeArtifactAction(ArtifactActionView action) {
    if (!_gameplayActive()) return;
    _artifacts.execute(
      action: action,
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
      refreshSelection: () {
        final state = _state;
        if (state is GameSessionReady && state.interaction.selected != null) {
          unawaited(_select(state.interaction.selected, refresh: true));
        }
      },
    );
  }

  void cancelResearchSelection() {
    if (!_gameplayActive()) return;
    unawaited(
      _research.cancelSelection(
        readState: () => _state,
        publish: _setState,
        isDisposed: () => _disposed,
      ),
    );
  }

  void selectTechnology(TechnologyIdView technology) {
    if (!_gameplayActive()) return;
    _research.select(
      technology: technology,
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
    );
  }

  void refreshResearch() {
    final state = _state;
    if (state is! GameSessionReady || state.research.loading) return;
    _setState(
      state.withResearch(ResearchState.loading(state.recipient.stamp.revision)),
    );
  }

  void executeDiplomacyAction(DiplomacyActionView action) {
    if (!_gameplayActive()) return;
    _diplomacy.execute(
      action: action,
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
    );
  }

  void executeUnitAction(UnitActionKindView action) {
    if (!_gameplayActive()) return;
    _unitActions.execute(
      action: action,
      readScope: _unitActionOptionsScope,
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
      onSelectionRetained: (unitId) {
        unawaited(_loadMovementAvailability(unitId));
        _refreshUnitOptions(unitId);
      },
    );
  }

  void setWorkerActionsOpen(bool open) {
    final current = _availableSelectionState();
    final unitId = current?.interaction.selectedUnitId;
    if (unitId == null) return;
    _workers.setActionsOpen(
      unitId: unitId,
      open: open,
      readState: () => _state,
      publish: _setState,
    );
  }

  void previewWorkerImprovement(
    String unitId,
    FieldImprovementKind improvement,
  ) {
    if (_availableSelectionState() == null) return;
    _workers.previewImprovement(
      unitId: unitId,
      improvement: improvement,
      readState: () => _state,
      publish: _setState,
    );
  }

  void executeWorkerAction(WorkerActionView action) {
    if (!_gameplayActive()) return;
    if (_availableSelectionState() == null) return;
    _workers.execute(
      action: action,
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
    );
  }

  void executeUnitLogistics(UnitLogisticsActionView action) {
    if (!_gameplayActive()) return;
    _logistics.execute(
      action: action,
      readScope: _unitActionOptionsScope,
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
    );
  }

  void confirmCombat() {
    if (!_gameplayActive()) return;
    _combat.attack(
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
    );
  }

  void setCityConquestAction(CityConquestActionView action) {
    if (!_gameplayActive()) return;
    _combat.setCityConquestAction(
      action: action,
      readState: () => _state,
      publish: _setState,
    );
  }

  void endTurn() {
    if (!_gameplayActive()) return;
    _turns.endTurn(
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
      onAccepted: _completeLocalTurn,
    );
  }

  void toggleMapViewMode() {
    final current = _state;
    if (current is! GameSessionReady) return;
    setMapViewMode(current.interaction.viewMode.toggled);
  }

  void setMapViewMode(MapViewMode mode) {
    final current = _state;
    if (current is! GameSessionReady || current.interaction.viewMode == mode) {
      return;
    }
    if (mode == MapViewMode.graphic && current.scene.reference.pages.isEmpty) {
      return;
    }
    _setState(_setMapViewModeState(current, mode));
  }

  void completeTurnPresentation() {
    if (_state case final GameSessionReady current) {
      _setState(current.completeTurnPresentation());
    }
  }
}

CityActionView? _cityManagementAction(
  CityState? city,
  MapHexCoordinate coordinate,
) {
  final inspection = city?.inspection;
  if (city == null || inspection == null || city.commandPending) return null;
  return switch (city.managementMode) {
    CityManagementMode.workedHexes => _workedHexAction(inspection, coordinate),
    CityManagementMode.expansion => _expansionAction(inspection, coordinate),
    null => null,
  };
}

ToggleWorkedHexActionView? _workedHexAction(
  CityInspectionView inspection,
  MapHexCoordinate coordinate,
) => inspection.workedHexes.availableHexes.contains(coordinate)
    ? ToggleWorkedHexActionView(
        cityId: inspection.workedHexes.cityId,
        target: coordinate,
      )
    : null;

SelectCityExpansionActionView? _expansionAction(
  CityInspectionView inspection,
  MapHexCoordinate coordinate,
) =>
    inspection.expansion.candidates.any(
      (candidate) => candidate.coordinate == coordinate,
    )
    ? SelectCityExpansionActionView(
        cityId: inspection.expansion.cityId,
        target: coordinate,
      )
    : null;

extension MapCoordinatorFounding on MapCoordinator {
  void openCityFounding() {
    if (!_gameplayActive()) return;
    final state = _state;
    if (state is! GameSessionReady ||
        state.recipient.turnView.outcome.isTerminal ||
        state.localHandoff.blocksGameplay) {
      return;
    }
    final unitId = state.interaction.selectedUnitId;
    if (unitId == null) return;
    _cities.openFounding(
      founderUnitId: unitId,
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
    );
  }

  bool _activeFounding(CityState? expected) {
    final state = _state;
    return _gameplayActive() &&
        state is GameSessionReady &&
        !state.localHandoff.blocksGameplay &&
        (expected == null || identical(state.interaction.city, expected));
  }

  void toggleCityFoundingHex(
    MapHexCoordinate coordinate, [
    CityState? expected,
  ]) {
    if (!_activeFounding(expected)) return;
    _cities.toggleFoundingHex(
      coordinate: coordinate,
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
    );
  }

  void cancelCityFounding([CityState? expected]) {
    if (!_activeFounding(expected)) return;
    _cities.cancelFounding(readState: () => _state, publish: _setState);
  }

  void confirmCityFounding([CityState? expected]) {
    if (!_activeFounding(expected)) return;
    _cities.confirmFounding(
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
    );
  }
}

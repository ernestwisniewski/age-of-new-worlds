part of 'map_coordinator.dart';

extension MapCoordinatorSelection on MapCoordinator {
  Future<void> _selectUnitById(
    String unitId, {
    bool startTargeting = true,
    MapHexCoordinate? expectedCoordinate,
  }) async {
    final current = _availableSelectionState();
    if (current == null) return;
    final unit = current.recipient.visibleUnitById(unitId);
    if (unit == null || !_unitVisibleAt(current, unit.coordinate)) return;
    if (expectedCoordinate != null && unit.coordinate != expectedCoordinate) {
      return;
    }
    final controlled = current.recipient.controlledUnitById(unitId);
    if (controlled == null) {
      inspectUnit(unit.coordinate, unit.id);
      return;
    }
    final generation = ++_interactionGeneration;
    await _selectControlledUnit(
      current,
      controlled.coordinate,
      controlled,
      current.recipient.cityAt(controlled.coordinate),
      generation,
      startTargeting: startTargeting && !readOnly,
    );
  }

  GameSessionReady? _availableSelectionState() {
    final current = _state;
    if (current is! GameSessionReady ||
        !_inspectionActive() ||
        current.research.commandPending ||
        current.diplomacy.commandPending ||
        _interactionBusy(current.interaction)) {
      return null;
    }
    return current;
  }

  Future<void> _select(
    MapHexCoordinate? coordinate, {
    bool refresh = false,
  }) async {
    if (_routeLocalUnitSelection(coordinate)) return;
    final current = _availableSelectionState();
    if (current == null) return;
    final next = _selectableCoordinate(current, coordinate);
    final generation = ++_interactionGeneration;
    if (_routeCityMapSelection(current.interaction.city, next)) return;
    if (next == null) {
      _clearSelection(current);
      return;
    }

    if (!refresh && _consumeUnitTap(current, next)) return;
    final unit = current.recipient.controlledUnitAt(next);
    if (unit != null) {
      await _selectControlledUnit(
        current,
        next,
        unit,
        current.recipient.cityAt(next),
        generation,
      );
      return;
    }

    if (current.interaction case MapInteractionState(
      moveTargeting: true,
      selectedUnitId: final selectedUnitId?,
    )) {
      await _selectMoveTarget(current, next, selectedUnitId, generation);
      return;
    }

    final city = current.recipient.cityAt(next);
    if (city != null) {
      _selectCity(current, next, city);
      return;
    }

    _selectPlainHex(current, next);
  }

  Future<void> _selectMoveTarget(
    GameSessionReady current,
    MapHexCoordinate target,
    String unitId,
    int generation,
  ) async {
    if (current.recipient.hasVisibleForeignTargetAt(target)) {
      _combat.preview(
        attackerUnitId: unitId,
        defender: target,
        readState: () => _state,
        publish: _setState,
        isDisposed: () => _disposed,
      );
      return;
    }
    await _previewRoute(current, target, unitId, generation);
  }

  bool _consumeUnitTap(GameSessionReady current, MapHexCoordinate next) {
    final interaction = current.interaction;
    final unitId = interaction.selectedUnitId;
    if (unitId == null || _otherTargetingMode(current)) return false;

    if (_matchesMovePreview(current, unitId, next)) {
      confirmMove();
      return true;
    }
    if (current.recipient.controlledUnitById(unitId)?.coordinate != next) {
      return false;
    }
    if (_hasCancelableUnitPreview(interaction) ||
        interaction.movementError != null) {
      _cancelUnitPreview(current);
    } else {
      _selectPlainHex(current, next);
    }
    return true;
  }

  bool _routeCityMapSelection(CityState? city, MapHexCoordinate? coordinate) {
    if (city?.foundingOptions != null) {
      if (coordinate != null) toggleCityFoundingHex(coordinate);
      return true;
    }
    if (city?.managementMode != null) {
      if (coordinate != null) selectCityManagementHex(coordinate);
      return true;
    }
    return false;
  }

  void _clearSelection(GameSessionReady current) {
    _setState(
      current.withInteraction(
        current.interaction.copyWith(
          researchFocused: false,
          clearSelected: true,
          clearSelectedUnit: true,
          clearReachable: true,
          clearRoute: true,
          clearActionDeck: true,
          clearUnitLogistics: true,
          clearWorker: true,
          clearProduction: true,
          clearArtifact: true,
          clearCombat: true,
          clearCity: true,
          movementPending: false,
          moveTargeting: false,
          clearMovementError: true,
        ),
      ),
    );
  }

  void _selectPlainHex(GameSessionReady current, MapHexCoordinate coordinate) {
    // Movement planning can target fog, but a terrain card needs disclosure.
    if (_inspectableHex(coordinate) == null) {
      _clearSelection(current);
      return;
    }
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
          clearProduction: true,
          artifact: const ArtifactState(),
          clearCombat: true,
          clearCity: true,
          movementPending: false,
          moveTargeting: false,
          clearMovementError: true,
        ),
      ),
    );
  }

  Future<void> _selectControlledUnit(
    GameSessionReady current,
    MapHexCoordinate coordinate,
    VisibleUnitView unit,
    CityView? city,
    int generation, {
    bool startTargeting = true,
  }) async {
    final unitId = unit.id;
    final isWorker = unit.kind == VisibleUnitKind.worker;
    _setState(
      current.withInteraction(
        current.interaction.copyWith(
          researchFocused: false,
          selected: coordinate,
          selectedUnitId: unitId,
          actionDeck: ActionDeckViewState(unitId: unitId),
          unitLogistics: UnitLogisticsState.loading(unitId),
          worker: isWorker ? WorkerState.loading(unitId) : null,
          clearWorker: !isWorker,
          production: city?.ownedDetails == null
              ? null
              : ProductionState.loading(city!.id),
          clearProduction: city?.ownedDetails == null,
          artifact: const ArtifactState(),
          clearReachable: true,
          clearRoute: true,
          movementPending: true,
          moveTargeting: false,
          clearMovementError: true,
          clearCombat: true,
          city: city == null
              ? null
              : city.ownedDetails == null
              ? CityState(cityId: city.id)
              : CityState.loadingCity(city.id),
          clearCity: city == null,
        ),
      ),
    );
    final completion = await _movement.reachable(
      expectedRevision: current.recipient.stamp.revision,
      unitId: unitId,
    );
    final ready = _currentInteraction(generation);
    if (ready == null) return;
    _publishSelectedUnitReachability(
      ready,
      completion,
      startTargeting: startTargeting && !readOnly,
    );

    if (_currentInteraction(generation) == null) return;
    _loadSelectedUnitFeatures(unit, city);
  }

  void _loadSelectedUnitFeatures(VisibleUnitView unit, CityView? city) {
    _logistics.load(
      unitId: unit.id,
      readScope: _unitActionOptionsScope,
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
    );
    if (unit.kind == VisibleUnitKind.worker) {
      _workers.load(
        unitId: unit.id,
        readState: () => _state,
        publish: _setState,
        isDisposed: () => _disposed,
      );
    }
    if (city?.ownedDetails != null) {
      _cities.inspect(
        cityId: city!.id,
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

  void _publishSelectedUnitReachability(
    GameSessionReady ready,
    MovementCommandCompletion<ReachableView> completion, {
    required bool startTargeting,
  }) {
    final failure = completion.failure;
    _setState(
      failure == null
          ? ready.withInteraction(
              ready.interaction.copyWith(
                reachable: completion.result!,
                moveTargeting:
                    startTargeting &&
                    completion.result!.canStartTargeting(ready.recipient),
                movementPending: false,
              ),
            )
          : _movementFailureState(ready, completion),
    );
  }

  Future<void> _previewRoute(
    GameSessionReady current,
    MapHexCoordinate target,
    String unitId,
    int generation,
  ) async {
    _setState(
      current.withInteraction(
        current.interaction.copyWith(
          selected: target,
          clearRoute: true,
          movementPending: true,
          clearMovementError: true,
        ),
      ),
    );
    final completion = await _movement.routePlan(
      expectedRevision: current.recipient.stamp.revision,
      unitId: unitId,
      target: target,
    );
    final ready = _currentInteraction(generation);
    if (ready == null) return;
    final failure = completion.failure;
    _setState(
      failure == null
          ? ready.withInteraction(
              ready.interaction.copyWith(
                route: completion.result!,
                movementPending: false,
              ),
            )
          : _movementFailureState(ready, completion),
    );
  }
}

// A queued order is not a preview. Recompute rejected or stale previews.
bool _matchesMovePreview(
  GameSessionReady current,
  String unitId,
  MapHexCoordinate target,
) {
  final interaction = current.interaction;
  final route = interaction.route;
  return interaction.moveTargeting &&
      route != null &&
      route.unitId == unitId &&
      route.target == target &&
      interaction.movementError == null &&
      _sameMovementStamp(route.stamp, current.recipient.stamp);
}

MapHexCoordinate? _selectableCoordinate(
  GameSessionReady current,
  MapHexCoordinate? coordinate,
) => coordinate != null && current.scene.map.contains(coordinate)
    ? coordinate
    : null;

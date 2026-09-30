part of 'map_coordinator.dart';

extension MapCoordinatorAttackTargeting on MapCoordinator {
  bool get canStartAttackTargeting {
    final current = _availableSelectionState();
    return current != null &&
        _gameplayActive() &&
        !_cancellationBlocked(current) &&
        !_otherTargetingMode(current) &&
        _freshAttackOptions(current);
  }

  bool get canConfirmCombat => _gameplayActive() && _combat.canAttack(_state);

  bool _routeAttackSelection(MapHexCoordinate? coordinate) {
    final current = _state;
    if (current is! GameSessionReady ||
        current.interaction.attackTargeting == null) {
      return false;
    }
    if (_gameplayActive() && !_cancellationBlocked(current)) {
      _selectAttackTarget(current, _selectableCoordinate(current, coordinate));
    }
    return true;
  }

  void startAttackTargeting() {
    if (!canStartAttackTargeting) return;
    final current = _state as GameSessionReady;
    final unitId = current.interaction.selectedUnitId!;
    final unit = current.recipient.controlledUnitById(unitId)!;
    _interactionGeneration += 1;
    _setState(
      current.withInteraction(
        current.interaction.copyWith(
          selected: unit.coordinate,
          attackTargeting: AttackSelectionIntent(
            unitId: unitId,
            stamp: current.recipient.stamp,
          ),
          moveTargeting: false,
          movementPending: false,
          researchFocused: false,
          clearRoute: true,
          clearCombat: true,
          clearMovementError: true,
          production: current.interaction.production?.copyWith(
            catalogOpen: false,
            clearInspection: true,
          ),
        ),
      ),
    );
  }

  void cancelAttackTargeting() {
    final current = _state;
    if (current is! GameSessionReady ||
        current.interaction.attackTargeting == null ||
        !_inspectionActive() ||
        _cancellationBlocked(current)) {
      return;
    }
    _cancelUnitPreview(current);
  }

  void _selectAttackTarget(
    GameSessionReady current,
    MapHexCoordinate? coordinate,
  ) {
    if (coordinate == null || !_freshAttackOptions(current)) return;
    final intent = current.interaction.attackTargeting;
    if (intent == null ||
        intent.unitId != current.interaction.selectedUnitId ||
        !_sameMovementStamp(intent.stamp, current.recipient.stamp)) {
      return;
    }
    final target = current.interaction.actionDeck!.options!.attack.targets
        .where((target) => target.coordinate == coordinate)
        .firstOrNull;
    if (target == null) return;
    _interactionGeneration += 1;
    _combat.preview(
      attackerUnitId: intent.unitId,
      defender: coordinate,
      expectedTarget: target.target,
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
    );
  }
}

bool _freshAttackOptions(GameSessionReady current) {
  final deck = current.interaction.actionDeck;
  final options = deck?.options;
  final unitId = current.interaction.selectedUnitId;
  return deck != null &&
      !deck.loading &&
      !deck.commandPending &&
      deck.queryFailure == null &&
      options != null &&
      options.unitId == unitId &&
      !options.hasCancelableOrder &&
      current.recipient.controlledUnitById(options.unitId) != null &&
      _sameMovementStamp(options.stamp, current.recipient.stamp) &&
      options.attack.canStartTargeting;
}

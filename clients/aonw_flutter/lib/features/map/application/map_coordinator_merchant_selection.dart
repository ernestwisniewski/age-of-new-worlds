part of 'map_coordinator.dart';

extension MapCoordinatorMerchantSelection on MapCoordinator {
  bool _routeLocalUnitSelection(MapHexCoordinate? coordinate) =>
      _routeAttackSelection(coordinate) || _routeMerchantSelection(coordinate);

  bool canStartMerchantSelection(MerchantSelectionMode mode) {
    final current = _availableSelectionState();
    if (current == null ||
        !_gameplayActive() ||
        !unitLogisticsGameplayAvailable(current) ||
        _cancellationBlocked(current) ||
        _otherTargetingMode(current)) {
      return false;
    }
    final logistics = current.interaction.unitLogistics;
    final unitId = current.interaction.selectedUnitId;
    return unitId != null &&
        unitLogisticsOptionsAreCurrent(logistics, current.recipient, unitId) &&
        _merchantAvailability(logistics!.options!, mode).canStart;
  }

  bool get canCancelMerchantSelection {
    final current = _state;
    return current is GameSessionReady &&
        current.interaction.unitLogistics?.merchantSelection != null &&
        _inspectionActive() &&
        !_cancellationBlocked(current);
  }

  MerchantSelectionStartIntent? captureMerchantSelectionStart(
    MerchantSelectionMode mode, {
    required UnitLogisticsOptionsView expectedOptions,
  }) {
    if (!canStartMerchantSelection(mode)) return null;
    final current = _state as GameSessionReady;
    final logistics = current.interaction.unitLogistics!;
    if (!identical(logistics.options, expectedOptions)) return null;
    return MerchantSelectionStartIntent(
      mode: mode,
      unitId: logistics.unitId,
      options: expectedOptions,
      stamp: current.recipient.stamp,
      actorPlayerId: current.recipient.actorPlayerId,
      scope: _unitActionOptionsScope(),
      queryCorrelationId: logistics.queryCorrelationId,
    );
  }

  void startMerchantSelectionFromIntent({
    required MerchantSelectionStartIntent intent,
  }) {
    if (!canStartMerchantSelection(intent.mode)) return;
    final current = _state as GameSessionReady;
    if (!_merchantStartContextMatches(current, intent)) return;
    startMerchantSelection(intent.mode, expectedOptions: intent.options);
  }

  bool _merchantStartContextMatches(
    GameSessionReady current,
    MerchantSelectionStartIntent intent,
  ) {
    final logistics = current.interaction.unitLogistics!;
    return current.recipient.actorPlayerId == intent.actorPlayerId &&
        current.interaction.selectedUnitId == intent.unitId &&
        _unitActionOptionsScope() == intent.scope &&
        logistics.queryCorrelationId == intent.queryCorrelationId &&
        identical(logistics.options, intent.options) &&
        _sameMovementStamp(current.recipient.stamp, intent.stamp);
  }

  void startMerchantSelection(
    MerchantSelectionMode mode, {
    UnitLogisticsOptionsView? expectedOptions,
  }) {
    if (!canStartMerchantSelection(mode)) return;
    final current = _state as GameSessionReady;
    final logistics = current.interaction.unitLogistics!;
    if (expectedOptions != null &&
        !identical(logistics.options, expectedOptions)) {
      return;
    }
    final unit = current.recipient.controlledUnitById(logistics.unitId)!;
    final intent = MerchantSelectionIntent(
      mode: mode,
      unitId: unit.id,
      stamp: current.recipient.stamp,
      actorPlayerId: current.recipient.actorPlayerId,
      scope: _unitActionOptionsScope(),
      queryCorrelationId: logistics.queryCorrelationId,
    );
    _interactionGeneration += 1;
    _setState(
      current.withInteraction(
        current.interaction.copyWith(
          selected: unit.coordinate,
          moveTargeting: false,
          researchFocused: false,
          clearRoute: true,
          clearCombat: true,
          clearMovementError: true,
          unitLogistics: logistics.copyWith(merchantSelection: intent),
          production: current.interaction.production?.copyWith(
            catalogOpen: false,
            clearInspection: true,
          ),
        ),
      ),
    );
  }

  void cancelMerchantSelection({MerchantSelectionIntent? expectedIntent}) {
    if (!canCancelMerchantSelection) return;
    final current = _state as GameSessionReady;
    final logistics = current.interaction.unitLogistics!;
    if (expectedIntent != null &&
        !_merchantIntentIsCurrent(current, expectedIntent)) {
      return;
    }
    _interactionGeneration += 1;
    _setState(
      current.withInteraction(
        current.interaction.copyWith(
          selected: current.recipient
              .controlledUnitById(logistics.unitId)!
              .coordinate,
          unitLogistics: logistics.copyWith(clearMerchantSelection: true),
        ),
      ),
    );
  }

  void selectMerchantDestination(
    String cityId, {
    required MerchantSelectionIntent intent,
  }) {
    final current = _merchantDestinationState(intent);
    if (current == null) return;
    final options = current.interaction.unitLogistics!.options!;
    if (!_merchantDestinationOffered(options, intent.mode, cityId)) return;
    executeUnitLogistics(switch (intent.mode) {
      MerchantSelectionMode.tradeRoute => AssignMerchantRouteActionView(
        unitId: intent.unitId,
        destinationCityId: cityId,
      ),
      MerchantSelectionMode.travelToCity => MoveMerchantToCityActionView(
        unitId: intent.unitId,
        destinationCityId: cityId,
      ),
    });
  }

  GameSessionReady? _merchantDestinationState(MerchantSelectionIntent intent) {
    final current = _state;
    if (current is! GameSessionReady ||
        !_gameplayActive() ||
        !unitLogisticsGameplayAvailable(current) ||
        _cancellationBlocked(current) ||
        !_merchantIntentIsCurrent(current, intent) ||
        !unitLogisticsOptionsAreCurrent(
          current.interaction.unitLogistics,
          current.recipient,
          intent.unitId,
        )) {
      return null;
    }
    return current;
  }

  bool _routeMerchantSelection(MapHexCoordinate? coordinate) {
    final current = _state;
    if (current is! GameSessionReady) return false;
    final intent = current.interaction.unitLogistics?.merchantSelection;
    if (intent == null) return false;
    final target = _selectableCoordinate(current, coordinate);
    final city = target == null ? null : current.recipient.cityAt(target);
    if (city != null &&
        current.recipient.fog.visibilityAt(city.center) !=
            MapFogVisibilityView.hidden) {
      selectMerchantDestination(city.id, intent: intent);
    }
    return true;
  }

  GameSessionState _prepareMerchantSelection(GameSessionState state) {
    if (state is! GameSessionReady) return state;
    final logistics = state.interaction.unitLogistics;
    final intent = logistics?.merchantSelection;
    if (intent == null) return state;
    if (_merchantIntentIsCurrent(state, intent) &&
        unitLogisticsGameplayAvailable(state) &&
        !_merchantConflictingDecision(state.interaction)) {
      return state;
    }
    return state.withInteraction(
      state.interaction.copyWith(
        unitLogistics: logistics!.copyWith(clearMerchantSelection: true),
      ),
    );
  }

  bool _merchantIntentIsCurrent(
    GameSessionReady current,
    MerchantSelectionIntent intent,
  ) {
    final logistics = current.interaction.unitLogistics;
    return identical(logistics?.merchantSelection, intent) &&
        logistics?.unitId == intent.unitId &&
        current.interaction.selectedUnitId == intent.unitId &&
        current.recipient.controlledUnitById(intent.unitId) != null &&
        current.recipient.actorPlayerId == intent.actorPlayerId &&
        _unitActionOptionsScope() == intent.scope &&
        logistics?.queryCorrelationId == intent.queryCorrelationId &&
        logistics?.options?.unitId == intent.unitId &&
        _sameMovementStamp(current.recipient.stamp, intent.stamp) &&
        _sameMovementStamp(logistics!.options!.stamp, intent.stamp);
  }
}

MerchantActionAvailabilityView _merchantAvailability(
  UnitLogisticsOptionsView options,
  MerchantSelectionMode mode,
) => switch (mode) {
  MerchantSelectionMode.tradeRoute => options.merchantRouteAvailability,
  MerchantSelectionMode.travelToCity => options.merchantTravelAvailability,
};

List<MerchantDestinationOptionView> _merchantDestinations(
  UnitLogisticsOptionsView options,
  MerchantSelectionMode mode,
) => switch (mode) {
  MerchantSelectionMode.tradeRoute => options.merchantRouteDestinations,
  MerchantSelectionMode.travelToCity => options.merchantTravelDestinations,
};

bool _merchantDestinationOffered(
  UnitLogisticsOptionsView options,
  MerchantSelectionMode mode,
  String cityId,
) =>
    _merchantAvailability(options, mode).canStart &&
    _merchantDestinations(
      options,
      mode,
    ).any((option) => option.cityId == cityId);

bool _merchantConflictingDecision(MapInteractionState interaction) =>
    interaction.researchFocused ||
    interaction.attackTargeting != null ||
    interaction.combat != null ||
    interaction.city?.founderUnitId != null ||
    interaction.city?.managementMode != null ||
    interaction.worker?.actionsOpen == true ||
    interaction.production?.catalogOpen == true;

part of 'map_coordinator.dart';

extension MapCoordinatorMerchantOrder on MapCoordinator {
  MerchantOrderCancellationIntent? captureMerchantOrderCancellation(
    MerchantSelectionMode mode, {
    required UnitLogisticsOptionsView expectedOptions,
  }) {
    final current = _merchantOrderState(expectedOptions, mode);
    if (current == null) return null;
    final deck = current.interaction.actionDeck!;
    return MerchantOrderCancellationIntent(
      mode: mode,
      options: expectedOptions,
      stamp: current.recipient.stamp,
      actorPlayerId: current.recipient.actorPlayerId,
      scope: _unitActionOptionsScope(),
      queryCorrelationId: current.interaction.unitLogistics!.queryCorrelationId,
      unitAction: UnitActionIntent(
        action: UnitActionKindView.cancel,
        unitId: deck.unitId,
        actorPlayerId: current.recipient.actorPlayerId,
        stamp: current.recipient.stamp,
        scope: _unitActionOptionsScope(),
        queryCorrelationId: deck.queryCorrelationId,
        options: deck.options!,
      ),
    );
  }

  void cancelMerchantOrder({required MerchantOrderCancellationIntent intent}) {
    final current = _merchantOrderState(intent.options, intent.mode);
    if (current == null || !_merchantOrderContextMatches(current, intent)) {
      return;
    }
    _unitActions.execute(
      action: UnitActionKindView.cancel,
      expectedIntent: intent.unitAction,
      isContextCurrent: (state) =>
          _merchantOrderCommandContextMatches(state, intent),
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

  bool _merchantOrderCommandContextMatches(
    GameSessionReady current,
    MerchantOrderCancellationIntent intent,
  ) {
    if (!_merchantOrderContextMatches(current, intent)) return false;
    if (!_currentMerchantOrderQuery(
      current,
      current.interaction.unitLogistics,
      intent.options,
    )) {
      return false;
    }
    final unit = current.recipient.controlledUnitById(intent.options.unitId);
    return unit != null && _disclosedMerchantOrder(unit, intent.mode);
  }

  GameSessionReady? _merchantOrderState(
    UnitLogisticsOptionsView expectedOptions,
    MerchantSelectionMode mode,
  ) {
    final current = _availableSelectionState();
    if (current == null ||
        !_gameplayActive() ||
        !unitLogisticsGameplayAvailable(current) ||
        _cancellationBlocked(current)) {
      return null;
    }
    final logistics = current.interaction.unitLogistics;
    if (!_currentMerchantOrderQuery(current, logistics, expectedOptions)) {
      return null;
    }
    final unit = current.recipient.controlledUnitById(expectedOptions.unitId)!;
    return _disclosedMerchantOrder(unit, mode) &&
            _merchantCancelQueryIsCurrent(current)
        ? current
        : null;
  }

  bool _merchantOrderContextMatches(
    GameSessionReady current,
    MerchantOrderCancellationIntent intent,
  ) =>
      intent.actorPlayerId == current.recipient.actorPlayerId &&
      intent.scope == _unitActionOptionsScope() &&
      intent.queryCorrelationId ==
          current.interaction.unitLogistics!.queryCorrelationId &&
      _sameMovementStamp(intent.stamp, current.recipient.stamp);
}

bool _currentMerchantOrderQuery(
  GameSessionReady current,
  UnitLogisticsState? logistics,
  UnitLogisticsOptionsView expectedOptions,
) =>
    logistics?.merchantSelection == null &&
    expectedOptions.merchantRouteAvailability !=
        MerchantActionAvailabilityView.notMerchant &&
    current.interaction.selectedUnitId == expectedOptions.unitId &&
    identical(logistics?.options, expectedOptions) &&
    unitLogisticsOptionsAreCurrent(
      logistics,
      current.recipient,
      expectedOptions.unitId,
    );

bool _merchantCancelQueryIsCurrent(GameSessionReady current) {
  final deck = current.interaction.actionDeck;
  final options = deck?.options;
  if (deck == null ||
      deck.loading ||
      deck.commandPending ||
      deck.queryFailure != null ||
      options == null) {
    return false;
  }
  return deck.unitId == current.interaction.selectedUnitId &&
      options.unitId == deck.unitId &&
      _sameMovementStamp(options.stamp, current.recipient.stamp) &&
      options.hasCancelableOrder &&
      options.canCancel;
}

bool _disclosedMerchantOrder(
  VisibleUnitView unit,
  MerchantSelectionMode mode,
) => switch (mode) {
  MerchantSelectionMode.tradeRoute =>
    unit.merchantRouteDestinationCityId != null,
  MerchantSelectionMode.travelToCity =>
    unit.merchantRouteDestinationCityId == null && unit.queuedTarget != null,
};

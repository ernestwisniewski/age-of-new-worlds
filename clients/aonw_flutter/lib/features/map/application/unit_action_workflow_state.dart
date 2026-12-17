part of 'unit_action_workflow.dart';

GameSessionReady? _executionState(
  UnitActionKindView action,
  _UnitActionCallbacks callbacks,
  ActiveOrderCancellationIntent? cancellation,
  UnitActionIntent? expectedIntent,
  UnitActionCommandContextGuard? isContextCurrent,
) {
  final current = cancellation == null
      ? _actionable(callbacks.readState(), action)
      : _cancelableActiveOrder(callbacks.readState());
  if (current == null) return null;
  if (cancellation != null &&
      !_activeOrderIntentMatches(
        current,
        cancellation,
        callbacks.readScope(),
      )) {
    return null;
  }
  return _capturedUnitActionExecutionMatches(
        current,
        action,
        callbacks.readScope(),
        expectedIntent,
        isContextCurrent,
      )
      ? current
      : null;
}

bool _capturedUnitActionExecutionMatches(
  GameSessionReady current,
  UnitActionKindView action,
  Object? scope,
  UnitActionIntent? intent,
  UnitActionCommandContextGuard? isContextCurrent,
) {
  if (intent == null) return isContextCurrent?.call(current) ?? true;
  return intent.action == action &&
      intent.unitId == current.interaction.selectedUnitId &&
      intent.actorPlayerId == current.recipient.actorPlayerId &&
      intent.scope == scope &&
      _sameUnitActionStamp(intent.stamp, current.recipient.stamp) &&
      _capturedUnitActionQueryMatches(current, intent) &&
      (isContextCurrent?.call(current) ?? true);
}

bool _capturedUnitActionQueryMatches(
  GameSessionReady current,
  UnitActionIntent intent,
) {
  final deck = current.interaction.actionDeck;
  return deck != null &&
      !deck.loading &&
      deck.queryFailure == null &&
      deck.queryCorrelationId == intent.queryCorrelationId &&
      identical(deck.options, intent.options);
}

GameSessionReady? _actionable(
  GameSessionState state,
  UnitActionKindView action,
) {
  final current = _readyForUnitAction(state);
  final options = current?.interaction.actionDeck?.options;
  // Active buttons must use their captured command, even when the engine
  // would also accept the broader routine cancellation.
  if (action == UnitActionKindView.cancel && options?.activeOrder != null) {
    return null;
  }
  return options?.permits(action) == true ? current : null;
}

GameSessionReady? _cancelableActiveOrder(GameSessionState state) {
  final current = _readyForUnitAction(state);
  if (current == null || unitActionToolbarDecisionActive(current.interaction)) {
    return null;
  }
  return current.interaction.actionDeck?.options?.activeOrder?.canCancel == true
      ? current
      : null;
}

GameSessionReady? _readyForUnitAction(GameSessionState state) {
  if (state is! GameSessionReady) return null;
  final interaction = state.interaction;
  final deck = interaction.actionDeck;
  final unitId = interaction.selectedUnitId;
  if (deck == null || unitId == null) return null;
  final blocked = [
    !unitLogisticsGameplayAvailable(state),
    state.recipient.controlledUnitById(unitId) == null,
    _unitActionOtherCommandPending(interaction),
    !_queryIsCurrent(state, deck),
    deck.commandPending,
    deck.unitId != unitId,
  ];
  return blocked.contains(true) ? null : state;
}

bool _queryIsCurrent(GameSessionReady state, ActionDeckViewState deck) {
  final options = deck.options;
  if (deck.loading ||
      deck.queryFailure != null ||
      options == null ||
      options.unitId != deck.unitId) {
    return false;
  }
  return _sameUnitActionStamp(options.stamp, state.recipient.stamp);
}

bool _activeOrderIntentMatches(
  GameSessionReady current,
  ActiveOrderCancellationIntent intent,
  Object? scope,
) {
  final deck = current.interaction.actionDeck;
  return current.interaction.selectedUnitId == intent.unitId &&
      current.recipient.actorPlayerId == intent.actorPlayerId &&
      scope == intent.scope &&
      deck?.queryCorrelationId == intent.queryCorrelationId &&
      identical(deck?.options, intent.options) &&
      identical(deck?.options?.activeOrder, intent.order) &&
      _sameUnitActionStamp(current.recipient.stamp, intent.stamp);
}

GameSessionReady _pending(
  GameSessionReady current,
  UnitActionKindView action,
  int correlationId,
) => current.withInteraction(
  current.interaction.copyWith(
    clearReachable: true,
    clearRoute: true,
    clearMovementError: true,
    clearCombat: true,
    actionDeck: current.interaction.actionDeck!.copyWith(
      correlationId: correlationId,
      inFlightAction: action,
      clearFailure: true,
    ),
  ),
);

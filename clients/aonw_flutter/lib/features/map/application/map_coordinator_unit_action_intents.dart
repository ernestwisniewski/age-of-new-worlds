part of 'map_coordinator.dart';

extension MapCoordinatorUnitActionIntents on MapCoordinator {
  ActiveOrderCancellationIntent? captureActiveOrderCancellation({
    required UnitActionOptionsView expectedOptions,
    required ActiveUnitOrderView expectedOrder,
  }) {
    final current = _state;
    if (_disposed || !_gameplayActive() || current is! GameSessionReady) {
      return null;
    }
    if (!_unitActions.canCancelActiveOrder(state: current)) return null;
    final deck = current.interaction.actionDeck!;
    if (!identical(deck.options, expectedOptions) ||
        !identical(expectedOptions.activeOrder, expectedOrder)) {
      return null;
    }
    return ActiveOrderCancellationIntent(
      unitId: deck.unitId,
      actorPlayerId: current.recipient.actorPlayerId,
      stamp: current.recipient.stamp,
      scope: _unitActionOptionsScope(),
      queryCorrelationId: deck.queryCorrelationId,
      options: expectedOptions,
      order: expectedOrder,
    );
  }

  void cancelActiveOrder({required ActiveOrderCancellationIntent intent}) {
    if (_disposed || !_gameplayActive()) return;
    _unitActions.executeActiveOrderCancellation(
      intent: intent,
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

  UnitActionIntent? captureUnitAction(
    UnitActionKindView action, {
    required UnitActionOptionsView expectedOptions,
  }) {
    final current = _unitActionIntentState(action);
    if (current == null) return null;
    final deck = current.interaction.actionDeck!;
    if (!identical(deck.options, expectedOptions)) return null;
    return UnitActionIntent(
      action: action,
      unitId: deck.unitId,
      actorPlayerId: current.recipient.actorPlayerId,
      stamp: current.recipient.stamp,
      scope: _unitActionOptionsScope(),
      queryCorrelationId: deck.queryCorrelationId,
      options: expectedOptions,
    );
  }

  bool canExecuteUnitActionIntent(UnitActionIntent intent) {
    final current = _unitActionIntentState(intent.action);
    return current != null && _unitActionIntentMatches(current, intent);
  }

  void executeUnitActionIntent({required UnitActionIntent intent}) {
    if (canExecuteUnitActionIntent(intent)) executeUnitAction(intent.action);
  }

  GameSessionReady? _unitActionIntentState(UnitActionKindView action) {
    final current = _state;
    if (_disposed ||
        !_gameplayActive() ||
        current is! GameSessionReady ||
        unitActionToolbarDecisionActive(current.interaction) ||
        !_unitActions.canExecute(state: current, action: action)) {
      return null;
    }
    return current;
  }

  bool _unitActionIntentMatches(
    GameSessionReady current,
    UnitActionIntent intent,
  ) {
    final deck = current.interaction.actionDeck!;
    return current.interaction.selectedUnitId == intent.unitId &&
        current.recipient.actorPlayerId == intent.actorPlayerId &&
        _unitActionOptionsScope() == intent.scope &&
        deck.queryCorrelationId == intent.queryCorrelationId &&
        identical(deck.options, intent.options) &&
        _sameMovementStamp(current.recipient.stamp, intent.stamp);
  }
}

UnitActionWorkflow _unitActionWorkflow(
  GameSessionCapabilities capabilities,
  MapDiagnosticReporter? diagnosticReporter,
) => UnitActionWorkflow(
  runner: UnitActionCommandRunner(
    session: capabilities.unitActions,
    workerSession: capabilities.workers,
    diagnosticReporter: diagnosticReporter ?? _ignoreDiagnostic,
  ),
);

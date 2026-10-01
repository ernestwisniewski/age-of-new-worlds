part of 'map_coordinator.dart';

extension MapCoordinatorUnitActionIntents on MapCoordinator {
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

  void executeUnitActionIntent({required UnitActionIntent intent}) {
    final current = _unitActionIntentState(intent.action);
    if (current == null || !_unitActionIntentMatches(current, intent)) return;
    executeUnitAction(intent.action);
  }

  GameSessionReady? _unitActionIntentState(UnitActionKindView action) {
    final current = _state;
    if (_disposed ||
        !_gameplayActive() ||
        current is! GameSessionReady ||
        _unitActionToolbarDecisionActive(current.interaction) ||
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

bool _unitActionToolbarDecisionActive(MapInteractionState interaction) => [
  interaction.route != null,
  interaction.attackTargeting != null,
  interaction.combat != null,
  interaction.city?.founderUnitId != null,
  interaction.worker?.actionsOpen == true,
  interaction.unitLogistics?.merchantSelection != null,
].contains(true);

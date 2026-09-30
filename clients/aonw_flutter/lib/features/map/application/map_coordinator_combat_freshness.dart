part of 'map_coordinator.dart';

extension _MapCoordinatorCombatFreshness on MapCoordinator {
  GameSessionState _prepareCombatInteraction(
    GameSessionState previous,
    GameSessionState next,
  ) {
    if (next is! GameSessionReady) {
      _combat.invalidate();
      return next;
    }
    final combat = next.interaction.combat;
    final intent = next.interaction.attackTargeting;
    if (combat == null && intent == null) {
      _combat.invalidate();
      return next;
    }
    final changed = _combatRecipientChanged(previous, next);
    final blocked = _combatInteractionBlocked(next);
    final invalidated = changed || blocked;
    final keepExecution = _combatExecutionCurrent(previous, next);
    final staleCombat = _staleCombat(next, invalidated, keepExecution);
    final staleIntent = _staleAttackIntent(next, invalidated);
    if (!staleCombat && !staleIntent) return next;
    _combat.invalidate();
    return next.withInteraction(
      next.interaction.copyWith(
        clearCombat: staleCombat,
        clearAttackTargeting: staleIntent || keepExecution,
      ),
    );
  }
}

bool _staleCombat(
  GameSessionReady state,
  bool invalidated,
  bool keepExecution,
) =>
    state.interaction.combat != null &&
    !keepExecution &&
    (invalidated || !_combatSelectionCurrent(state));

bool _staleAttackIntent(GameSessionReady state, bool invalidated) =>
    state.interaction.attackTargeting != null &&
    (invalidated || !_attackSelectionCurrent(state));

bool _combatRecipientChanged(
  GameSessionState previous,
  GameSessionReady next,
) =>
    previous is GameSessionReady &&
    (previous.recipient.actorPlayerId != next.recipient.actorPlayerId ||
        !_sameMovementStamp(previous.recipient.stamp, next.recipient.stamp));

bool _combatExecutionCurrent(GameSessionState previous, GameSessionReady next) {
  final execution = next.interaction.combat?.lastExecution;
  return execution != null &&
      execution.revision == next.recipient.stamp.revision &&
      _sameMovementStamp(execution.preview.stamp, next.recipient.stamp) &&
      (previous is! GameSessionReady ||
          previous.recipient.actorPlayerId == next.recipient.actorPlayerId);
}

bool _combatInteractionBlocked(GameSessionReady state) =>
    state.localAiTurn.blocksGameplay ||
    state.commandFrame != null ||
    state.localHandoff.blocksGameplay ||
    state.turnAction.inFlight ||
    state.recipient.turnView.outcome.isTerminal ||
    state.recipient.turnView.ownSubmitted ||
    state.recipient.turnView.ownState != RecipientTurnStateView.active;

bool _combatSelectionCurrent(GameSessionReady state) {
  final combat = state.interaction.combat!;
  final preview = combat.preview;
  return state.interaction.selectedUnitId == combat.attackerUnitId &&
      state.recipient.controlledUnitById(combat.attackerUnitId) != null &&
      (preview == null || combatPreviewIsCurrent(preview, state.recipient));
}

bool _attackSelectionCurrent(GameSessionReady state) {
  final intent = state.interaction.attackTargeting!;
  return state.interaction.selectedUnitId == intent.unitId &&
      state.recipient.controlledUnitById(intent.unitId) != null &&
      _sameMovementStamp(intent.stamp, state.recipient.stamp);
}

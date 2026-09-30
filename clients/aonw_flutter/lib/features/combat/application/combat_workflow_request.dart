part of 'combat_workflow.dart';

final class _CombatRequest {
  _CombatRequest({
    required GameSessionReady state,
    required this.attackerUnitId,
    required this.defender,
    required this.correlationId,
    required this.scope,
    this.expectedTarget,
    this.command = false,
  }) : stamp = state.recipient.stamp,
       actorPlayerId = state.recipient.actorPlayerId;

  final SessionStampView stamp;
  final String actorPlayerId;
  final String attackerUnitId;
  final MapHexCoordinate defender;
  final int correlationId;
  final Object? scope;
  final CombatTargetView? expectedTarget;
  final bool command;
}

extension _CombatRequestGuards on CombatWorkflow {
  int _beginRequest(
    GameSessionReady state,
    String attackerUnitId,
    MapHexCoordinate defender, {
    CombatTargetView? expectedTarget,
    bool command = false,
  }) {
    final correlationId = ++_correlationId;
    _request = _CombatRequest(
      state: state,
      attackerUnitId: attackerUnitId,
      defender: defender,
      correlationId: correlationId,
      scope: _readScope?.call(),
      expectedTarget: expectedTarget,
      command: command,
    );
    return correlationId;
  }

  bool _requestCanDispatch(GameSessionState state, int correlationId) {
    final ready = _correlated(state, correlationId);
    final request = _request;
    if (ready == null || request == null) return false;
    final target = request.expectedTarget;
    return target == null ||
        combatTargetIsDisclosed(ready.recipient, target, request.defender);
  }

  GameSessionReady? _correlated(GameSessionState state, int correlationId) {
    final request = _request;
    if (request == null || state is! GameSessionReady) return null;
    final combat = state.interaction.combat;
    return request.correlationId == correlationId &&
            request.scope == _readScope?.call() &&
            _combatGameplayAvailable(state) &&
            !_combatOtherCommandPending(state.interaction) &&
            combat?.correlationId == correlationId &&
            _combatRequestSelectionMatches(state, request)
        ? state
        : null;
  }

  bool _canAttack(GameSessionState state) {
    final request = _request;
    if (state is! GameSessionReady || request == null || request.command) {
      return false;
    }
    final combat = state.interaction.combat;
    final preview = combat?.preview;
    return _combatPreviewReady(combat) &&
        preview != null &&
        _correlated(state, combat!.correlationId) != null &&
        _matchesCombatPreview(state, preview, request);
  }
}

bool _combatPreviewReady(CombatState? combat) =>
    combat != null &&
    !combat.loading &&
    !combat.commandPending &&
    combat.failure == null &&
    combat.lastExecution == null;

bool _combatRequestSelectionMatches(
  GameSessionReady state,
  _CombatRequest request,
) =>
    state.recipient.actorPlayerId == request.actorPlayerId &&
    _sameCombatStamp(state.recipient.stamp, request.stamp) &&
    state.interaction.selectedUnitId == request.attackerUnitId &&
    state.recipient.controlledUnitById(request.attackerUnitId) != null &&
    state.interaction.combat?.attackerUnitId == request.attackerUnitId &&
    state.interaction.combat?.defenderCoordinate == request.defender;

bool _matchesCombatPreview(
  GameSessionReady state,
  CombatPreviewView preview,
  _CombatRequest request,
) =>
    _sameCombatStamp(preview.stamp, request.stamp) &&
    preview.attackerUnitId == request.attackerUnitId &&
    preview.defenderCoordinate == request.defender &&
    (request.expectedTarget == null ||
        _sameCombatTarget(preview.target, request.expectedTarget!)) &&
    combatPreviewIsCurrent(preview, state.recipient);

bool _sameCombatTarget(CombatTargetView left, CombatTargetView right) =>
    (left.kind, left.id) == (right.kind, right.id);

bool _sameCombatStamp(SessionStampView left, SessionStampView right) =>
    (left.revision, left.stateDigest, left.mapHash, left.rulesetHash) ==
    (right.revision, right.stateDigest, right.mapHash, right.rulesetHash);

bool _combatGameplayAvailable(GameSessionReady state) =>
    !state.localAiTurn.blocksGameplay &&
    state.commandFrame == null &&
    !state.localHandoff.blocksGameplay &&
    !state.turnAction.inFlight &&
    !state.recipient.turnView.outcome.isTerminal &&
    !state.recipient.turnView.ownSubmitted &&
    state.recipient.turnView.ownState == RecipientTurnStateView.active &&
    !state.research.commandPending &&
    !state.diplomacy.commandPending;

bool _combatOtherCommandPending(MapInteractionState interaction) => [
  interaction.movementPending,
  interaction.city?.commandPending ?? false,
  interaction.production?.commandPending ?? false,
  interaction.worker?.commandPending ?? false,
  interaction.actionDeck?.commandPending ?? false,
  interaction.unitLogistics?.commandPending ?? false,
  interaction.artifact?.commandPending ?? false,
].contains(true);

bool _combatCommandPending(MapInteractionState interaction) =>
    _combatOtherCommandPending(interaction) ||
    (interaction.combat?.commandPending ?? false);

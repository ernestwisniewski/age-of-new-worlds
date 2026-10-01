part of 'unit_action_workflow.dart';

final class _UnitActionCommand {
  _UnitActionCommand(
    this.id,
    this.action,
    this.scope,
    GameSessionReady state, {
    this.cancellation,
    this.expectedIntent,
    this.isContextCurrent,
  }) : unitId = state.interaction.selectedUnitId!,
       actor = state.recipient.actorPlayerId,
       stamp = state.recipient.stamp;

  final int id;
  final UnitActionKindView action;
  final Object? scope;
  final String unitId;
  final String actor;
  final SessionStampView stamp;
  final ActiveOrderCancellationIntent? cancellation;
  final UnitActionIntent? expectedIntent;
  final UnitActionCommandContextGuard? isContextCurrent;
}

extension _UnitActionCommandGuards on UnitActionWorkflow {
  GameSessionReady? _activeCommand(
    _UnitActionCommand request,
    _UnitActionCallbacks callbacks, {
    PlayerMapView? accepted,
    PlayerMapView? resynced,
  }) {
    if (callbacks.isDisposed() ||
        !identical(_command, request) ||
        callbacks.readScope() != request.scope) {
      return null;
    }
    final current = _unitActionSelection(callbacks.readState(), request);
    if (current == null ||
        !_unitActionCommandContextAvailable(current, request)) {
      return null;
    }
    if (!_unitActionStampMatches(current.recipient.stamp, request, accepted)) {
      return null;
    }
    return resynced == null || _validUnitActionResync(resynced, request)
        ? current
        : null;
  }
}

bool _unitActionCommandContextAvailable(
  GameSessionReady current,
  _UnitActionCommand request,
) => ![
  !unitLogisticsGameplayAvailable(current),
  _unitActionOtherCommandPending(current.interaction),
  !_activeOrderCommandQueryMatches(current, request),
  !_unitActionEntryCommandContextMatches(current, request),
].contains(true);

bool _unitActionEntryCommandContextMatches(
  GameSessionReady current,
  _UnitActionCommand request,
) {
  final intent = request.expectedIntent;
  return (intent == null || _capturedUnitActionQueryMatches(current, intent)) &&
      (request.isContextCurrent?.call(current) ?? true);
}

bool _activeOrderCommandQueryMatches(
  GameSessionReady current,
  _UnitActionCommand request,
) {
  final intent = request.cancellation;
  if (intent == null) return true;
  final deck = current.interaction.actionDeck!;
  return !unitActionToolbarDecisionActive(current.interaction) &&
      !deck.loading &&
      deck.queryFailure == null &&
      deck.queryCorrelationId == intent.queryCorrelationId &&
      identical(deck.options, intent.options) &&
      identical(deck.options?.activeOrder, intent.order);
}

GameSessionReady? _unitActionSelection(
  GameSessionState state,
  _UnitActionCommand request,
) {
  if (state is! GameSessionReady) return null;
  final deck = state.interaction.actionDeck;
  final matches = [
    state.recipient.actorPlayerId == request.actor,
    state.recipient.controlledUnitById(request.unitId) != null,
    state.interaction.selectedUnitId == request.unitId,
    deck?.unitId == request.unitId,
    deck?.correlationId == request.id,
    deck?.inFlightAction == request.action,
  ];
  return matches.contains(false) ? null : state;
}

bool _unitActionOtherCommandPending(MapInteractionState interaction) => [
  interaction.movementPending,
  interaction.combat?.commandPending ?? false,
  interaction.combat?.loading ?? false,
  interaction.unitLogistics?.commandPending ?? false,
  interaction.worker?.commandPending ?? false,
  interaction.city?.commandPending ?? false,
  interaction.production?.commandPending ?? false,
  interaction.artifact?.commandPending ?? false,
].contains(true);

bool _unitActionStampMatches(
  SessionStampView current,
  _UnitActionCommand request,
  PlayerMapView? accepted,
) =>
    _sameUnitActionStamp(current, request.stamp) ||
    (accepted != null &&
        _validUnitActionAccepted(accepted, request) &&
        _sameUnitActionStamp(current, accepted.stamp));

bool _sameUnitActionStamp(SessionStampView left, SessionStampView right) =>
    (left.revision, left.stateDigest, left.mapHash, left.rulesetHash) ==
    (right.revision, right.stateDigest, right.mapHash, right.rulesetHash);

bool _validUnitActionResync(PlayerMapView player, _UnitActionCommand request) =>
    player.actorPlayerId == request.actor &&
    player.stamp.revision >= request.stamp.revision &&
    player.stamp.mapHash == request.stamp.mapHash &&
    player.stamp.rulesetHash == request.stamp.rulesetHash;

bool _validUnitActionAccepted(
  PlayerMapView player,
  _UnitActionCommand request,
) =>
    _validUnitActionResync(player, request) &&
    player.stamp.revision == request.stamp.revision + 1;

bool _unitActionCompletionMatches(
  UnitActionCommandCompletion completion,
  _UnitActionCommand request,
) {
  final result = completion.result;
  if (result == null) return completion.failure != null;
  if (result.action != request.action || result.unitId != request.unitId) {
    return false;
  }
  if (!result.accepted) return result.rejectionCode != null;
  return result.player != null &&
      _validUnitActionAccepted(result.player!, request);
}

bool _unitActionRefreshContextIsCurrent(
  _UnitActionCommand request,
  GameSessionReady reduced,
  _UnitActionCallbacks callbacks,
) {
  if (callbacks.isDisposed() || callbacks.readScope() != request.scope) {
    return false;
  }
  final current = callbacks.readState();
  if (current is! GameSessionReady) return false;
  final deck = current.interaction.actionDeck;
  return current.recipient.actorPlayerId == request.actor &&
      current.interaction.selectedUnitId ==
          reduced.interaction.selectedUnitId &&
      deck?.correlationId == request.id &&
      deck?.commandPending == false &&
      _sameUnitActionStamp(current.recipient.stamp, reduced.recipient.stamp);
}

part of 'unit_logistics_workflow.dart';

final class _LogisticsCommand {
  _LogisticsCommand(this.id, this.action, this.scope, PlayerMapView player)
    : actor = player.actorPlayerId,
      stamp = player.stamp;
  final int id;
  final UnitLogisticsActionView action;
  final Object? scope;
  final String actor;
  final SessionStampView stamp;
}

extension _UnitLogisticsCommandGuards on UnitLogisticsWorkflow {
  GameSessionReady? _activeCommand(
    _LogisticsCommand request,
    _LogisticsCallbacks callbacks, {
    PlayerMapView? accepted,
  }) {
    if (callbacks.isDisposed() ||
        !identical(_command, request) ||
        callbacks.readScope() != request.scope) {
      return null;
    }
    final current = _selected(callbacks.readState(), request.action.unitId);
    if (current == null ||
        !_logisticsGameplayAvailable(current) ||
        _logisticsOtherCommandPending(current.interaction)) {
      return null;
    }
    if (!_logisticsCommandSelectionMatches(current, request)) {
      return null;
    }
    return _logisticsCommandStampMatches(
          current.recipient.stamp,
          request,
          accepted,
        )
        ? current
        : null;
  }
}

GameSessionReady? _selected(GameSessionState state, String unitId) {
  if (state is! GameSessionReady) return null;
  if (state.interaction.selectedUnitId != unitId ||
      state.interaction.unitLogistics?.unitId != unitId ||
      state.recipient.controlledUnitById(unitId) == null) {
    return null;
  }
  return state;
}

GameSessionReady? _executable(
  GameSessionState state,
  UnitLogisticsActionView action,
) {
  final current = _selected(state, action.unitId);
  if (current == null ||
      !_logisticsGameplayAvailable(current) ||
      _logisticsOtherCommandPending(current.interaction)) {
    return null;
  }
  final logistics = current.interaction.unitLogistics!;
  if (logistics.loading ||
      logistics.commandPending ||
      logistics.options == null ||
      !_sameLogisticsStamp(logistics.options!.stamp, current.recipient.stamp) ||
      !_containsAction(logistics.options, action)) {
    return null;
  }
  return current;
}

bool _logisticsCommandSelectionMatches(
  GameSessionReady state,
  _LogisticsCommand request,
) =>
    state.recipient.actorPlayerId == request.actor &&
    state.interaction.unitLogistics!.correlationId == request.id &&
    identical(state.interaction.unitLogistics!.inFlightAction, request.action);

bool _logisticsCommandStampMatches(
  SessionStampView current,
  _LogisticsCommand request,
  PlayerMapView? accepted,
) =>
    _sameLogisticsStamp(current, request.stamp) ||
    (accepted != null &&
        _validAcceptedLogisticsPlayer(accepted, request) &&
        _sameLogisticsStamp(current, accepted.stamp));

bool _logisticsGameplayAvailable(GameSessionReady state) =>
    !state.localAiTurn.blocksGameplay &&
    state.commandFrame == null &&
    !state.localHandoff.blocksGameplay &&
    !state.turnAction.inFlight &&
    !state.recipient.turnView.outcome.isTerminal &&
    !state.recipient.turnView.ownSubmitted &&
    state.recipient.turnView.ownState == RecipientTurnStateView.active &&
    !state.research.commandPending &&
    !state.diplomacy.commandPending;

bool _logisticsOtherCommandPending(MapInteractionState interaction) => [
  interaction.movementPending,
  interaction.city?.commandPending ?? false,
  interaction.production?.commandPending ?? false,
  interaction.worker?.commandPending ?? false,
  interaction.actionDeck?.commandPending ?? false,
  interaction.combat?.commandPending ?? false,
  interaction.artifact?.commandPending ?? false,
].contains(true);

bool _validResyncedLogisticsPlayer(
  PlayerMapView player,
  _LogisticsCommand request,
) =>
    player.actorPlayerId == request.actor &&
    player.stamp.revision >= request.stamp.revision &&
    player.stamp.mapHash == request.stamp.mapHash &&
    player.stamp.rulesetHash == request.stamp.rulesetHash;

bool _validAcceptedLogisticsPlayer(
  PlayerMapView player,
  _LogisticsCommand request,
) =>
    _validResyncedLogisticsPlayer(player, request) &&
    player.stamp.revision == request.stamp.revision + 1;

bool _containsAction(
  UnitLogisticsOptionsView? options,
  UnitLogisticsActionView action,
) {
  if (options == null || options.unitId != action.unitId) return false;
  return switch (action) {
    AutoExploreActionView() => options.autoExplore != null,
    AssignMerchantRouteActionView(:final destinationCityId) =>
      options.merchantRouteDestinations.any(
        (option) => option.cityId == destinationCityId,
      ),
    MoveMerchantToCityActionView(:final destinationCityId) =>
      options.merchantTravelDestinations.any(
        (option) => option.cityId == destinationCityId,
      ),
    DetachTroopActionView(:final troopKind) => options.detachments.any(
      (option) => option.troopKind == troopKind,
    ),
  };
}

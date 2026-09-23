part of 'engine_game_session_gateway.dart';

final class _EngineGameDiplomacySession implements DiplomacySessionPort {
  const _EngineGameDiplomacySession(this._owner);
  final EngineGameSessionGateway _owner;

  @override
  Future<ResourceTradeOffersView> resourceTradeOffers({
    required int expectedRevision,
    required String counterpartPlayerId,
  }) => _owner._serialize(
    () => const EngineResourceTradeOffersGateway().inspect(
      readContext: _owner._context,
      expectedRevision: expectedRevision,
      counterpartPlayerId: counterpartPlayerId,
      send: _owner._send,
    ),
  );

  @override
  Future<DiplomacyHistoryView> diplomacyHistory({
    required int expectedRevision,
    required String counterpartPlayerId,
    int? beforeOrdinal,
  }) => _owner._serialize(
    () => const EngineDiplomacyHistoryGateway().inspect(
      readContext: _owner._context,
      expectedRevision: expectedRevision,
      counterpartPlayerId: counterpartPlayerId,
      beforeOrdinal: beforeOrdinal,
      send: _owner._send,
    ),
  );

  @override
  Future<DiplomacyCommandResultView> executeDiplomacyAction({
    required int expectedRevision,
    required DiplomacyActionView action,
  }) => _owner._serialize(
    () => _owner._diplomacyGateway.execute(
      readContext: _owner._context,
      expectedRevision: expectedRevision,
      action: action,
      send: _owner._send,
      applyPatch: _owner._applyCommandPatch,
    ),
  );
}

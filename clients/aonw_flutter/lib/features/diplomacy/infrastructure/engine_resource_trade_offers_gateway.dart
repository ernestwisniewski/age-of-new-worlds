import 'package:aonw_engine_client/aonw_engine_client.dart';
import '../../map/infrastructure/engine_game_session_context.dart';
import '../../map/infrastructure/engine_game_session_operations.dart';
import '../../map/infrastructure/engine_query_identity.dart';
import '../application/diplomacy_session_port.dart';
import '../read_model/resource_trade_offers_view.dart';
import 'resource_trade_offers_view_mapper.dart';

final class EngineResourceTradeOffersGateway {
  const EngineResourceTradeOffersGateway();
  Future<ResourceTradeOffersView> inspect({
    required EngineGameSessionContextReader readContext,
    required int expectedRevision,
    required String counterpartPlayerId,
    required EngineRequestSender send,
  }) async {
    try {
      final context = readContext();
      final response = await send(
        context,
        AonwDiplomacyRequest.tradeOffers(
          expectedRevision: expectedRevision,
          counterpartPlayerId: counterpartPlayerId,
        ),
      );
      ensureEngineQueryContext(context, readContext());
      final result = response.require<AonwQueryResponse>().result;
      if (result is! AonwResourceTradeOffersResult) {
        throw const FormatException('Expected resource trade offers response.');
      }
      return const ResourceTradeOffersViewMapper().fromWire(
        result,
        player: context.player,
        mapHash: context.map.contentHash,
        expectedRevision: expectedRevision,
        counterpartPlayerId: counterpartPlayerId,
      );
    } on EngineSessionTransportException catch (error) {
      throw DiplomacySessionException(
        code: error.code,
        message: 'The resource trade offers request could not be completed.',
        diagnosticCause: error.diagnosticCause,
        diagnosticStackTrace: error.diagnosticStackTrace,
        resyncedPlayer: error.resyncedPlayer,
      );
    } on FormatException catch (error, stackTrace) {
      throw DiplomacySessionException(
        code: 'invalid_session_protocol',
        message: 'The resource trade offers response is incompatible.',
        diagnosticCause: error,
        diagnosticStackTrace: stackTrace,
      );
    }
  }
}

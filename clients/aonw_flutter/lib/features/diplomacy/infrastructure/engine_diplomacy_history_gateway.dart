import 'package:aonw_engine_client/aonw_engine_client.dart';
import '../../map/infrastructure/engine_game_session_context.dart';
import '../../map/infrastructure/engine_game_session_operations.dart';
import '../../map/infrastructure/engine_query_identity.dart';
import '../application/diplomacy_session_port.dart';
import '../read_model/diplomacy_history_view.dart';
import 'diplomacy_history_view_mapper.dart';

final class EngineDiplomacyHistoryGateway {
  const EngineDiplomacyHistoryGateway();
  Future<DiplomacyHistoryView> inspect({
    required EngineGameSessionContextReader readContext,
    required int expectedRevision,
    required String counterpartPlayerId,
    required int? beforeOrdinal,
    required EngineRequestSender send,
  }) async {
    try {
      final context = readContext();
      final response = await send(
        context,
        AonwDiplomacyRequest.history(
          expectedRevision: expectedRevision,
          counterpartPlayerId: counterpartPlayerId,
          beforeOrdinal: beforeOrdinal,
        ),
      );
      ensureEngineQueryContext(context, readContext());
      final result = response.require<AonwQueryResponse>().result;
      if (result is! AonwDiplomacyHistoryResult) {
        throw const FormatException('Expected diplomacy history response.');
      }
      return const DiplomacyHistoryViewMapper().fromWire(
        result,
        player: context.player,
        mapHash: context.map.contentHash,
        expectedRevision: expectedRevision,
        counterpartPlayerId: counterpartPlayerId,
        beforeOrdinal: beforeOrdinal,
      );
    } on EngineSessionTransportException catch (error) {
      throw DiplomacySessionException(
        code: error.code,
        message: 'The diplomacy history request could not be completed.',
        diagnosticCause: error.diagnosticCause,
        diagnosticStackTrace: error.diagnosticStackTrace,
        resyncedPlayer: error.resyncedPlayer,
      );
    } on FormatException catch (error, stackTrace) {
      throw DiplomacySessionException(
        code: 'invalid_session_protocol',
        message: 'The diplomacy history response is incompatible.',
        diagnosticCause: error,
        diagnosticStackTrace: stackTrace,
      );
    }
  }
}

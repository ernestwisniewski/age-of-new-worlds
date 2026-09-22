import 'package:aonw_engine_client/aonw_engine_client.dart';

import '../../map/infrastructure/engine_game_session_context.dart';
import '../../map/infrastructure/engine_game_session_operations.dart';
import '../../map/infrastructure/engine_query_identity.dart';
import '../application/empire_overview_session_port.dart';
import '../read_model/empire_overview_view.dart';
import 'empire_overview_view_mapper.dart';

final class EngineEmpireOverviewGateway {
  const EngineEmpireOverviewGateway({
    EmpireOverviewViewMapper mapper = const EmpireOverviewViewMapper(),
  }) : _mapper = mapper;
  final EmpireOverviewViewMapper _mapper;

  Future<EmpireOverviewView> inspect({
    required EngineGameSessionContextReader readContext,
    required int expectedRevision,
    required EngineRequestSender send,
  }) async {
    try {
      final context = readContext();
      final response = await send(
        context,
        AonwEmpireRequest.overview(expectedRevision: expectedRevision),
      );
      ensureEngineQueryContext(context, readContext());
      final result = response.require<AonwQueryResponse>().result;
      if (result is! AonwEmpireOverviewResult) {
        throw const FormatException('Expected empire overview response.');
      }
      return _mapper.fromWire(
        result,
        map: context.map,
        player: context.player,
        expectedRevision: expectedRevision,
      );
    } on EngineSessionTransportException catch (error) {
      throw EmpireOverviewSessionException(
        code: error.code,
        message: 'The empire overview request could not be completed.',
        diagnosticCause: error.diagnosticCause,
        diagnosticStackTrace: error.diagnosticStackTrace,
        resyncedPlayer: error.resyncedPlayer,
      );
    } on FormatException catch (error, stackTrace) {
      throw EmpireOverviewSessionException(
        code: 'invalid_session_protocol',
        message:
            'The empire overview response is incompatible with this client.',
        diagnosticCause: error,
        diagnosticStackTrace: stackTrace,
      );
    }
  }
}

import 'package:aonw_engine_client/aonw_engine_client.dart';

import '../../map/infrastructure/engine_game_session_context.dart';
import '../../map/infrastructure/engine_game_session_operations.dart';
import '../../map/infrastructure/engine_query_identity.dart';
import '../application/activity_session_port.dart';
import '../read_model/activity_history_view.dart';
import '../read_model/activity_timeline_view.dart';
import 'activity_view_mapper.dart';

final class EngineActivityGateway {
  const EngineActivityGateway();

  Future<ActivityHistoryView> history({
    required EngineGameSessionContextReader readContext,
    required EngineRequestSender send,
    required int expectedRevision,
    int? beforeSequence,
    ActivityCategoryView? category,
  }) => _read(
    readContext: readContext,
    send: send,
    request: AonwActivityRequest.history(
      expectedRevision: expectedRevision,
      beforeSequence: beforeSequence,
      category: category == null
          ? null
          : AonwActivityCategory.values.byName(category.name),
    ),
    map: (result, context) {
      if (result is! AonwActivityHistoryResult) {
        throw const FormatException('Expected activity history response.');
      }
      return const ActivityViewMapper().history(
        result,
        map: context.map,
        player: context.player,
        expectedRevision: expectedRevision,
        beforeSequence: beforeSequence,
        category: category,
      );
    },
  );

  Future<ActivityTimelineView> timeline({
    required EngineGameSessionContextReader readContext,
    required EngineRequestSender send,
    required int expectedRevision,
  }) => _read(
    readContext: readContext,
    send: send,
    request: AonwActivityRequest.timeline(expectedRevision: expectedRevision),
    map: (result, context) {
      if (result is! AonwActivityTimelineResult) {
        throw const FormatException('Expected activity timeline response.');
      }
      return const ActivityViewMapper().timeline(
        result,
        map: context.map,
        player: context.player,
        expectedRevision: expectedRevision,
      );
    },
  );
}

Future<T> _read<T>({
  required EngineGameSessionContextReader readContext,
  required EngineRequestSender send,
  required AonwClientRequest request,
  required T Function(AonwQueryResult, EngineGameSessionContext) map,
}) async {
  try {
    final context = readContext();
    final response = await send(context, request);
    ensureEngineQueryContext(context, readContext());
    return map(response.require<AonwQueryResponse>().result, context);
  } on EngineSessionTransportException catch (error) {
    throw ActivitySessionException(
      code: error.code,
      message: 'The activity request could not be completed.',
      diagnosticCause: error.diagnosticCause,
      diagnosticStackTrace: error.diagnosticStackTrace,
      resyncedPlayer: error.resyncedPlayer,
    );
  } on FormatException catch (error, stackTrace) {
    throw ActivitySessionException(
      code: 'invalid_session_protocol',
      message: 'The activity response is incompatible with this client.',
      diagnosticCause: error,
      diagnosticStackTrace: stackTrace,
    );
  }
}

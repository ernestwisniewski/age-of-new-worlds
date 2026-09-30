import 'package:aonw_engine_client/aonw_engine_client.dart';

import '../../map/infrastructure/engine_game_session_context.dart';
import '../../map/infrastructure/engine_game_session_operations.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/unit_logistics_session_port.dart';
import '../read_model/unit_logistics_view.dart';
import 'unit_logistics_view_mapper.dart';

final class EngineUnitLogisticsGateway {
  const EngineUnitLogisticsGateway({
    UnitLogisticsViewMapper mapper = const UnitLogisticsViewMapper(),
  }) : _mapper = mapper;

  final UnitLogisticsViewMapper _mapper;

  Future<UnitLogisticsOptionsView> options({
    required EngineGameSessionContextReader readContext,
    required int expectedRevision,
    required String unitId,
    required EngineRequestSender send,
  }) async {
    try {
      final context = readContext();
      _validateRequestedRecipient(context, expectedRevision);
      requireControlledUnit(context, unitId);
      final response = await send(
        context,
        AonwClientRequest.unitLogisticsOptions(
          expectedRevision: expectedRevision,
          unitId: unitId,
        ),
      );
      final current = _currentRecipient(readContext, context);
      final result = response.require<AonwQueryResponse>().result;
      if (result is! AonwUnitLogisticsOptionsResult) {
        throw const FormatException('Expected unit logistics options.');
      }
      return _mapper.options(
        result,
        map: current.map,
        unitId: unitId,
        expectedPlayer: current.player,
      );
    } on UnitLogisticsSessionException {
      rethrow;
    } on EngineSessionTransportException catch (error) {
      throw _transportFailure(error);
    } on FormatException catch (error, stackTrace) {
      throw _protocolFailure(error, stackTrace);
    }
  }

  Future<UnitLogisticsCommandResultView> execute({
    required EngineGameSessionContextReader readContext,
    required int expectedRevision,
    required UnitLogisticsActionView action,
    required EngineRequestSender send,
    required EnginePatchApplier applyPatch,
  }) async {
    try {
      final context = readContext();
      _validateRequestedRecipient(context, expectedRevision);
      requireControlledUnit(context, action.unitId);
      final response = await send(context, _request(action, expectedRevision));
      final current = _currentRecipient(readContext, context);
      requireControlledUnit(current, action.unitId);
      final command = response.require<AonwCommandResponse>().result;
      if (command.stamp.rulesetHash != context.player.stamp.rulesetHash) {
        throw const FormatException('Logistics command ruleset is stale.');
      }
      final mapped = _mapper.command(
        command,
        map: context.map,
        action: action,
        expectedRevision: expectedRevision,
        currentRevision: context.player.stamp.revision,
      );
      final player = await applyPatch(context, command);
      _validateAppliedRecipient(player, command.stamp, context.actorPlayerId);
      final rejection = mapped.rejection;
      return rejection == null
          ? UnitLogisticsCommandResultView.accepted(
              player: player,
              execution: mapped.execution!,
            )
          : UnitLogisticsCommandResultView.rejected(rejectionCode: rejection);
    } on UnitLogisticsSessionException {
      rethrow;
    } on EngineSessionTransportException catch (error) {
      throw _transportFailure(error);
    } on FormatException catch (error, stackTrace) {
      throw _protocolFailure(error, stackTrace);
    }
  }

  static AonwClientRequest _request(
    UnitLogisticsActionView action,
    int expectedRevision,
  ) => switch (action) {
    AutoExploreActionView(:final unitId) => AonwClientRequest.autoExploreUnit(
      expectedRevision: expectedRevision,
      unitId: unitId,
    ),
    AssignMerchantRouteActionView(:final unitId, :final destinationCityId) =>
      AonwClientRequest.assignMerchantTradeRoute(
        expectedRevision: expectedRevision,
        unitId: unitId,
        destinationCityId: destinationCityId,
      ),
    MoveMerchantToCityActionView(:final unitId, :final destinationCityId) =>
      AonwClientRequest.moveMerchantToCity(
        expectedRevision: expectedRevision,
        unitId: unitId,
        destinationCityId: destinationCityId,
      ),
    DetachTroopActionView(:final unitId, :final troopKind) =>
      AonwClientRequest.detachTroop(
        expectedRevision: expectedRevision,
        unitId: unitId,
        troopKind: troopKind.name,
      ),
  };
}

void _validateAppliedRecipient(
  PlayerMapView player,
  AonwSessionStamp stamp,
  String actor,
) {
  if (player.actorPlayerId != actor ||
      (
            player.stamp.revision,
            player.stamp.stateDigest,
            player.stamp.mapHash,
            player.stamp.rulesetHash,
          ) !=
          (
            stamp.revision,
            stamp.stateDigest,
            stamp.mapHash,
            stamp.rulesetHash,
          )) {
    throw const FormatException('Applied logistics recipient is incompatible.');
  }
}

void _validateRequestedRecipient(
  EngineGameSessionContext context,
  int expectedRevision,
) {
  if (context.actorPlayerId != context.player.actorPlayerId ||
      context.player.stamp.revision != expectedRevision) {
    throw const FormatException('Logistics request recipient is stale.');
  }
}

EngineGameSessionContext _currentRecipient(
  EngineGameSessionContextReader readContext,
  EngineGameSessionContext requested,
) {
  final current = readContext();
  if (current.generation != requested.generation ||
      !identical(current.session, requested.session) ||
      current.actorPlayerId != requested.actorPlayerId ||
      current.player.actorPlayerId != requested.player.actorPlayerId ||
      (
            current.player.stamp.revision,
            current.player.stamp.stateDigest,
            current.player.stamp.mapHash,
            current.player.stamp.rulesetHash,
          ) !=
          (
            requested.player.stamp.revision,
            requested.player.stamp.stateDigest,
            requested.player.stamp.mapHash,
            requested.player.stamp.rulesetHash,
          )) {
    throw const UnitLogisticsSessionException(
      code: 'unit_logistics_request_superseded',
      message: 'A newer recipient replaced this logistics request.',
    );
  }
  return current;
}

UnitLogisticsSessionException _transportFailure(
  EngineSessionTransportException error,
) => UnitLogisticsSessionException(
  code: error.code,
  message: 'The unit logistics request could not be completed.',
  diagnosticCause: error.diagnosticCause,
  diagnosticStackTrace: error.diagnosticStackTrace,
  resyncedPlayer: error.resyncedPlayer,
);

UnitLogisticsSessionException _protocolFailure(
  FormatException error,
  StackTrace stackTrace,
) => UnitLogisticsSessionException(
  code: 'invalid_session_protocol',
  message: 'The unit logistics response is incompatible with this client.',
  diagnosticCause: error,
  diagnosticStackTrace: stackTrace,
);

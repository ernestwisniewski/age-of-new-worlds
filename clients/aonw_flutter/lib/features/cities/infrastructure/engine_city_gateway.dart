import 'package:aonw_engine_client/aonw_engine_client.dart';

import '../../map/infrastructure/engine_game_session_context.dart';
import '../../map/infrastructure/engine_game_session_operations.dart';
import '../../map/read_model/map_view.dart';
import '../application/city_session_port.dart';
import '../read_model/city_view.dart';
import 'city_view_mapper.dart';

final class EngineCityGateway {
  const EngineCityGateway({CityViewMapper mapper = const CityViewMapper()})
    : _mapper = mapper;

  final CityViewMapper _mapper;

  Future<CityFoundingOptionsView> foundingOptions({
    required EngineGameSessionContextReader readContext,
    required int expectedRevision,
    required String founderUnitId,
    List<MapHexCoordinate>? selectedControlledHexes,
    MapHexCoordinate? toggle,
    required EngineRequestSender send,
  }) async {
    try {
      final context = readContext();
      final founder = context.player.controlledUnitById(founderUnitId);
      if (founder == null) {
        throw const FormatException('City founder is not controlled.');
      }
      if (toggle != null && selectedControlledHexes == null) {
        throw const FormatException('A founding toggle requires a draft.');
      }
      final response = await send(
        context,
        AonwCityRequest.foundingOptions(
          expectedRevision: expectedRevision,
          founderUnitId: founderUnitId,
          draft: selectedControlledHexes == null
              ? null
              : (
                  selectedControlledHexes: selectedControlledHexes
                      .map(_hex)
                      .toList(),
                  toggle: toggle == null ? null : _hex(toggle),
                ),
        ),
      );
      final result = response.require<AonwQueryResponse>().result;
      if (result is! AonwCityFoundingOptionsResult) {
        throw const FormatException('Expected city founding options.');
      }
      return _mapper.founding(
        result,
        map: context.map,
        founder: founder,
        expectedStamp: context.player.stamp,
        expectedRevision: expectedRevision,
      );
    } on CitySessionException {
      rethrow;
    } on EngineSessionTransportException catch (error) {
      throw _transportFailure(error);
    } on FormatException catch (error, stackTrace) {
      throw _protocolFailure(error, stackTrace);
    }
  }

  Future<CityInspectionView> inspect({
    required EngineGameSessionContextReader readContext,
    required int expectedRevision,
    required String cityId,
    required EngineRequestSender send,
  }) async {
    try {
      final context = readContext();
      final city = context.player.controlledCityById(cityId);
      if (city == null) {
        throw const FormatException('City inspection is not recipient-owned.');
      }
      final worked = await _query<AonwCityWorkedHexOptionsResult>(
        context,
        AonwCityRequest.workedHexOptions(
          expectedRevision: expectedRevision,
          cityId: cityId,
        ),
        send,
      );
      final expansion = await _query<AonwCityExpansionOptionsResult>(
        context,
        AonwCityRequest.expansionOptions(
          expectedRevision: expectedRevision,
          cityId: cityId,
        ),
        send,
      );
      final economy = await _query<AonwCityEconomyDetailsResult>(
        context,
        AonwCityRequest.economyDetails(
          expectedRevision: expectedRevision,
          cityId: cityId,
        ),
        send,
      );
      return _mapper.inspection(
        worked: worked,
        expansion: expansion,
        economy: economy,
        expectedStamp: context.player.stamp,
        controlledCityIds: context.player.cities
            .where((value) => value.ownedDetails != null)
            .map((value) => value.id)
            .toSet(),
        map: context.map,
        city: city,
        expectedRevision: expectedRevision,
      );
    } on CitySessionException {
      rethrow;
    } on EngineSessionTransportException catch (error) {
      throw _transportFailure(error);
    } on FormatException catch (error, stackTrace) {
      throw _protocolFailure(error, stackTrace);
    }
  }

  Future<CityCommandResultView> execute({
    required EngineGameSessionContextReader readContext,
    required int expectedRevision,
    required CityActionView action,
    required EngineRequestSender send,
    required EnginePatchApplier applyPatch,
  }) async {
    try {
      final context = readContext();
      final response = await send(context, _request(action, expectedRevision));
      final command = response.require<AonwCommandResponse>().result;
      final mapped = _mapper.command(
        command,
        map: context.map,
        expectedRevision: expectedRevision,
        currentRevision: context.player.stamp.revision,
      );
      final player = await applyPatch(context, command);
      return mapped.rejection == null
          ? CityCommandResultView.accepted(player: player)
          : CityCommandResultView.rejected(rejectionCode: mapped.rejection!);
    } on CitySessionException {
      rethrow;
    } on EngineSessionTransportException catch (error) {
      throw _transportFailure(error);
    } on FormatException catch (error, stackTrace) {
      throw _protocolFailure(error, stackTrace);
    }
  }
}

Future<T> _query<T extends AonwQueryResult>(
  EngineGameSessionContext context,
  AonwClientRequest request,
  EngineRequestSender send,
) async {
  final response = await send(context, request);
  final result = response.require<AonwQueryResponse>().result;
  if (result is! T) throw FormatException('Expected city query result $T.');
  return result;
}

AonwCoordinate _hex(MapHexCoordinate value) =>
    AonwCoordinate(col: value.col, row: value.row);

AonwClientRequest _request(CityActionView action, int expectedRevision) =>
    switch (action) {
      FoundCityActionView(:final founderUnitId, :final controlledHexes) =>
        AonwCityRequest.found(
          expectedRevision: expectedRevision,
          founderUnitId: founderUnitId,
          controlledHexes: controlledHexes.map(_hex).toList(),
        ),
      ToggleWorkedHexActionView(:final cityId, :final target) =>
        AonwCityRequest.toggleWorkedHex(
          expectedRevision: expectedRevision,
          cityId: cityId,
          targetCol: target.col,
          targetRow: target.row,
        ),
      SelectCityExpansionActionView(:final cityId, :final target) =>
        AonwCityRequest.selectExpansionHex(
          expectedRevision: expectedRevision,
          cityId: cityId,
          targetCol: target.col,
          targetRow: target.row,
        ),
    };

CitySessionException _transportFailure(EngineSessionTransportException error) =>
    CitySessionException(
      code: error.code,
      message: 'The city request could not be completed.',
      diagnosticCause: error.diagnosticCause,
      diagnosticStackTrace: error.diagnosticStackTrace,
      resyncedPlayer: error.resyncedPlayer,
    );

CitySessionException _protocolFailure(
  FormatException error,
  StackTrace stackTrace,
) => CitySessionException(
  code: 'invalid_session_protocol',
  message: 'The city response is incompatible with this client.',
  diagnosticCause: error,
  diagnosticStackTrace: stackTrace,
);

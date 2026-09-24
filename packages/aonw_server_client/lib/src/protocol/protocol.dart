/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:serverpod_client/serverpod_client.dart' as _i1;
import 'auth/models/account_auth_exception.dart' as _i2;
import 'auth/models/external_auth_poll_result.dart' as _i3;
import 'auth/models/external_auth_start.dart' as _i4;
import 'auth/models/steam_auth_poll_result.dart' as _i5;
import 'auth/models/steam_auth_start.dart' as _i6;
import 'game/models/game_command_ledger.dart' as _i7;
import 'game/models/game_command_outcome.dart' as _i8;
import 'game/models/game_create_match_request.dart' as _i9;
import 'game/models/game_event.dart' as _i10;
import 'game/models/game_exception.dart' as _i11;
import 'game/models/game_join_match_request.dart' as _i12;
import 'game/models/game_kick_participant_request.dart' as _i13;
import 'game/models/game_lobby_participant_view.dart' as _i14;
import 'game/models/game_lobby_seat_view.dart' as _i15;
import 'game/models/game_lobby_view.dart' as _i16;
import 'game/models/game_match.dart' as _i17;
import 'game/models/game_match_history_entry.dart' as _i18;
import 'game/models/game_match_history_page.dart' as _i19;
import 'game/models/game_match_view.dart' as _i20;
import 'game/models/game_participant.dart' as _i21;
import 'game/models/game_player_command_request.dart' as _i22;
import 'game/models/game_player_query_outcome.dart' as _i23;
import 'game/models/game_player_query_request.dart' as _i24;
import 'game/models/game_public_lobby_page.dart' as _i25;
import 'game/models/game_public_lobby_view.dart' as _i26;
import 'game/models/game_recipient_snapshot.dart' as _i27;
import 'game/models/game_replay_frame.dart' as _i28;
import 'game/models/game_resign_match_request.dart' as _i29;
import 'game/models/game_resync.dart' as _i30;
import 'game/models/game_submit_turn_request.dart' as _i31;
import 'package:aonw_server_client/src/protocol/game/models/game_match_view.dart'
    as _i32;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i33;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i34;
export 'auth/models/account_auth_exception.dart';
export 'auth/models/external_auth_poll_result.dart';
export 'auth/models/external_auth_start.dart';
export 'auth/models/steam_auth_poll_result.dart';
export 'auth/models/steam_auth_start.dart';
export 'game/models/game_command_ledger.dart';
export 'game/models/game_command_outcome.dart';
export 'game/models/game_create_match_request.dart';
export 'game/models/game_event.dart';
export 'game/models/game_exception.dart';
export 'game/models/game_join_match_request.dart';
export 'game/models/game_kick_participant_request.dart';
export 'game/models/game_lobby_participant_view.dart';
export 'game/models/game_lobby_seat_view.dart';
export 'game/models/game_lobby_view.dart';
export 'game/models/game_match.dart';
export 'game/models/game_match_history_entry.dart';
export 'game/models/game_match_history_page.dart';
export 'game/models/game_match_view.dart';
export 'game/models/game_participant.dart';
export 'game/models/game_player_command_request.dart';
export 'game/models/game_player_query_outcome.dart';
export 'game/models/game_player_query_request.dart';
export 'game/models/game_public_lobby_page.dart';
export 'game/models/game_public_lobby_view.dart';
export 'game/models/game_recipient_snapshot.dart';
export 'game/models/game_replay_frame.dart';
export 'game/models/game_resign_match_request.dart';
export 'game/models/game_resync.dart';
export 'game/models/game_submit_turn_request.dart';
export 'client.dart';

class Protocol extends _i1.SerializationManager {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static String? getClassNameFromObjectJson(dynamic data) {
    if (data is! Map) return null;
    final className = data['__className__'] as String?;
    return className;
  }

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;

    final dataClassName = getClassNameFromObjectJson(data);
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on FormatException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i2.AccountAuthException) {
      return _i2.AccountAuthException.fromJson(data) as T;
    }
    if (t == _i3.ExternalAuthPollResult) {
      return _i3.ExternalAuthPollResult.fromJson(data) as T;
    }
    if (t == _i4.ExternalAuthStart) {
      return _i4.ExternalAuthStart.fromJson(data) as T;
    }
    if (t == _i5.SteamAuthPollResult) {
      return _i5.SteamAuthPollResult.fromJson(data) as T;
    }
    if (t == _i6.SteamAuthStart) {
      return _i6.SteamAuthStart.fromJson(data) as T;
    }
    if (t == _i7.GameCommandLedger) {
      return _i7.GameCommandLedger.fromJson(data) as T;
    }
    if (t == _i8.GameCommandOutcome) {
      return _i8.GameCommandOutcome.fromJson(data) as T;
    }
    if (t == _i9.GameCreateMatchRequest) {
      return _i9.GameCreateMatchRequest.fromJson(data) as T;
    }
    if (t == _i10.GameEvent) {
      return _i10.GameEvent.fromJson(data) as T;
    }
    if (t == _i11.GameException) {
      return _i11.GameException.fromJson(data) as T;
    }
    if (t == _i12.GameJoinMatchRequest) {
      return _i12.GameJoinMatchRequest.fromJson(data) as T;
    }
    if (t == _i13.GameKickParticipantRequest) {
      return _i13.GameKickParticipantRequest.fromJson(data) as T;
    }
    if (t == _i14.GameLobbyParticipantView) {
      return _i14.GameLobbyParticipantView.fromJson(data) as T;
    }
    if (t == _i15.GameLobbySeatView) {
      return _i15.GameLobbySeatView.fromJson(data) as T;
    }
    if (t == _i16.GameLobbyView) {
      return _i16.GameLobbyView.fromJson(data) as T;
    }
    if (t == _i17.GameMatch) {
      return _i17.GameMatch.fromJson(data) as T;
    }
    if (t == _i18.GameMatchHistoryEntry) {
      return _i18.GameMatchHistoryEntry.fromJson(data) as T;
    }
    if (t == _i19.GameMatchHistoryPage) {
      return _i19.GameMatchHistoryPage.fromJson(data) as T;
    }
    if (t == _i20.GameMatchView) {
      return _i20.GameMatchView.fromJson(data) as T;
    }
    if (t == _i21.GameParticipant) {
      return _i21.GameParticipant.fromJson(data) as T;
    }
    if (t == _i22.GamePlayerCommandRequest) {
      return _i22.GamePlayerCommandRequest.fromJson(data) as T;
    }
    if (t == _i23.GamePlayerQueryOutcome) {
      return _i23.GamePlayerQueryOutcome.fromJson(data) as T;
    }
    if (t == _i24.GamePlayerQueryRequest) {
      return _i24.GamePlayerQueryRequest.fromJson(data) as T;
    }
    if (t == _i25.GamePublicLobbyPage) {
      return _i25.GamePublicLobbyPage.fromJson(data) as T;
    }
    if (t == _i26.GamePublicLobbyView) {
      return _i26.GamePublicLobbyView.fromJson(data) as T;
    }
    if (t == _i27.GameRecipientSnapshot) {
      return _i27.GameRecipientSnapshot.fromJson(data) as T;
    }
    if (t == _i28.GameReplayFrame) {
      return _i28.GameReplayFrame.fromJson(data) as T;
    }
    if (t == _i29.GameResignMatchRequest) {
      return _i29.GameResignMatchRequest.fromJson(data) as T;
    }
    if (t == _i30.GameResync) {
      return _i30.GameResync.fromJson(data) as T;
    }
    if (t == _i31.GameSubmitTurnRequest) {
      return _i31.GameSubmitTurnRequest.fromJson(data) as T;
    }
    if (t == _i1.getType<_i2.AccountAuthException?>()) {
      return (data != null ? _i2.AccountAuthException.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i3.ExternalAuthPollResult?>()) {
      return (data != null ? _i3.ExternalAuthPollResult.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i4.ExternalAuthStart?>()) {
      return (data != null ? _i4.ExternalAuthStart.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i5.SteamAuthPollResult?>()) {
      return (data != null ? _i5.SteamAuthPollResult.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i6.SteamAuthStart?>()) {
      return (data != null ? _i6.SteamAuthStart.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.GameCommandLedger?>()) {
      return (data != null ? _i7.GameCommandLedger.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.GameCommandOutcome?>()) {
      return (data != null ? _i8.GameCommandOutcome.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.GameCreateMatchRequest?>()) {
      return (data != null ? _i9.GameCreateMatchRequest.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i10.GameEvent?>()) {
      return (data != null ? _i10.GameEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i11.GameException?>()) {
      return (data != null ? _i11.GameException.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i12.GameJoinMatchRequest?>()) {
      return (data != null ? _i12.GameJoinMatchRequest.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i13.GameKickParticipantRequest?>()) {
      return (data != null
              ? _i13.GameKickParticipantRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i14.GameLobbyParticipantView?>()) {
      return (data != null
              ? _i14.GameLobbyParticipantView.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i15.GameLobbySeatView?>()) {
      return (data != null ? _i15.GameLobbySeatView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i16.GameLobbyView?>()) {
      return (data != null ? _i16.GameLobbyView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i17.GameMatch?>()) {
      return (data != null ? _i17.GameMatch.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i18.GameMatchHistoryEntry?>()) {
      return (data != null ? _i18.GameMatchHistoryEntry.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i19.GameMatchHistoryPage?>()) {
      return (data != null ? _i19.GameMatchHistoryPage.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i20.GameMatchView?>()) {
      return (data != null ? _i20.GameMatchView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i21.GameParticipant?>()) {
      return (data != null ? _i21.GameParticipant.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i22.GamePlayerCommandRequest?>()) {
      return (data != null
              ? _i22.GamePlayerCommandRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i23.GamePlayerQueryOutcome?>()) {
      return (data != null ? _i23.GamePlayerQueryOutcome.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i24.GamePlayerQueryRequest?>()) {
      return (data != null ? _i24.GamePlayerQueryRequest.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i25.GamePublicLobbyPage?>()) {
      return (data != null ? _i25.GamePublicLobbyPage.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i26.GamePublicLobbyView?>()) {
      return (data != null ? _i26.GamePublicLobbyView.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i27.GameRecipientSnapshot?>()) {
      return (data != null ? _i27.GameRecipientSnapshot.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i28.GameReplayFrame?>()) {
      return (data != null ? _i28.GameReplayFrame.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i29.GameResignMatchRequest?>()) {
      return (data != null ? _i29.GameResignMatchRequest.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i30.GameResync?>()) {
      return (data != null ? _i30.GameResync.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i31.GameSubmitTurnRequest?>()) {
      return (data != null ? _i31.GameSubmitTurnRequest.fromJson(data) : null)
          as T;
    }
    if (t == List<_i14.GameLobbyParticipantView>) {
      return (data as List)
              .map((e) => deserialize<_i14.GameLobbyParticipantView>(e))
              .toList()
          as T;
    }
    if (t == List<_i18.GameMatchHistoryEntry>) {
      return (data as List)
              .map((e) => deserialize<_i18.GameMatchHistoryEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_i26.GamePublicLobbyView>) {
      return (data as List)
              .map((e) => deserialize<_i26.GamePublicLobbyView>(e))
              .toList()
          as T;
    }
    if (t == List<_i15.GameLobbySeatView>) {
      return (data as List)
              .map((e) => deserialize<_i15.GameLobbySeatView>(e))
              .toList()
          as T;
    }
    if (t == List<_i32.GameMatchView>) {
      return (data as List)
              .map((e) => deserialize<_i32.GameMatchView>(e))
              .toList()
          as T;
    }
    try {
      return _i33.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i34.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i2.AccountAuthException => 'AccountAuthException',
      _i3.ExternalAuthPollResult => 'ExternalAuthPollResult',
      _i4.ExternalAuthStart => 'ExternalAuthStart',
      _i5.SteamAuthPollResult => 'SteamAuthPollResult',
      _i6.SteamAuthStart => 'SteamAuthStart',
      _i7.GameCommandLedger => 'GameCommandLedger',
      _i8.GameCommandOutcome => 'GameCommandOutcome',
      _i9.GameCreateMatchRequest => 'GameCreateMatchRequest',
      _i10.GameEvent => 'GameEvent',
      _i11.GameException => 'GameException',
      _i12.GameJoinMatchRequest => 'GameJoinMatchRequest',
      _i13.GameKickParticipantRequest => 'GameKickParticipantRequest',
      _i14.GameLobbyParticipantView => 'GameLobbyParticipantView',
      _i15.GameLobbySeatView => 'GameLobbySeatView',
      _i16.GameLobbyView => 'GameLobbyView',
      _i17.GameMatch => 'GameMatch',
      _i18.GameMatchHistoryEntry => 'GameMatchHistoryEntry',
      _i19.GameMatchHistoryPage => 'GameMatchHistoryPage',
      _i20.GameMatchView => 'GameMatchView',
      _i21.GameParticipant => 'GameParticipant',
      _i22.GamePlayerCommandRequest => 'GamePlayerCommandRequest',
      _i23.GamePlayerQueryOutcome => 'GamePlayerQueryOutcome',
      _i24.GamePlayerQueryRequest => 'GamePlayerQueryRequest',
      _i25.GamePublicLobbyPage => 'GamePublicLobbyPage',
      _i26.GamePublicLobbyView => 'GamePublicLobbyView',
      _i27.GameRecipientSnapshot => 'GameRecipientSnapshot',
      _i28.GameReplayFrame => 'GameReplayFrame',
      _i29.GameResignMatchRequest => 'GameResignMatchRequest',
      _i30.GameResync => 'GameResync',
      _i31.GameSubmitTurnRequest => 'GameSubmitTurnRequest',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('aonw.', '');
    }

    switch (data) {
      case _i2.AccountAuthException():
        return 'AccountAuthException';
      case _i3.ExternalAuthPollResult():
        return 'ExternalAuthPollResult';
      case _i4.ExternalAuthStart():
        return 'ExternalAuthStart';
      case _i5.SteamAuthPollResult():
        return 'SteamAuthPollResult';
      case _i6.SteamAuthStart():
        return 'SteamAuthStart';
      case _i7.GameCommandLedger():
        return 'GameCommandLedger';
      case _i8.GameCommandOutcome():
        return 'GameCommandOutcome';
      case _i9.GameCreateMatchRequest():
        return 'GameCreateMatchRequest';
      case _i10.GameEvent():
        return 'GameEvent';
      case _i11.GameException():
        return 'GameException';
      case _i12.GameJoinMatchRequest():
        return 'GameJoinMatchRequest';
      case _i13.GameKickParticipantRequest():
        return 'GameKickParticipantRequest';
      case _i14.GameLobbyParticipantView():
        return 'GameLobbyParticipantView';
      case _i15.GameLobbySeatView():
        return 'GameLobbySeatView';
      case _i16.GameLobbyView():
        return 'GameLobbyView';
      case _i17.GameMatch():
        return 'GameMatch';
      case _i18.GameMatchHistoryEntry():
        return 'GameMatchHistoryEntry';
      case _i19.GameMatchHistoryPage():
        return 'GameMatchHistoryPage';
      case _i20.GameMatchView():
        return 'GameMatchView';
      case _i21.GameParticipant():
        return 'GameParticipant';
      case _i22.GamePlayerCommandRequest():
        return 'GamePlayerCommandRequest';
      case _i23.GamePlayerQueryOutcome():
        return 'GamePlayerQueryOutcome';
      case _i24.GamePlayerQueryRequest():
        return 'GamePlayerQueryRequest';
      case _i25.GamePublicLobbyPage():
        return 'GamePublicLobbyPage';
      case _i26.GamePublicLobbyView():
        return 'GamePublicLobbyView';
      case _i27.GameRecipientSnapshot():
        return 'GameRecipientSnapshot';
      case _i28.GameReplayFrame():
        return 'GameReplayFrame';
      case _i29.GameResignMatchRequest():
        return 'GameResignMatchRequest';
      case _i30.GameResync():
        return 'GameResync';
      case _i31.GameSubmitTurnRequest():
        return 'GameSubmitTurnRequest';
    }
    className = _i33.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_core.$className';
    }
    className = _i34.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_idp.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AccountAuthException') {
      return deserialize<_i2.AccountAuthException>(data['data']);
    }
    if (dataClassName == 'ExternalAuthPollResult') {
      return deserialize<_i3.ExternalAuthPollResult>(data['data']);
    }
    if (dataClassName == 'ExternalAuthStart') {
      return deserialize<_i4.ExternalAuthStart>(data['data']);
    }
    if (dataClassName == 'SteamAuthPollResult') {
      return deserialize<_i5.SteamAuthPollResult>(data['data']);
    }
    if (dataClassName == 'SteamAuthStart') {
      return deserialize<_i6.SteamAuthStart>(data['data']);
    }
    if (dataClassName == 'GameCommandLedger') {
      return deserialize<_i7.GameCommandLedger>(data['data']);
    }
    if (dataClassName == 'GameCommandOutcome') {
      return deserialize<_i8.GameCommandOutcome>(data['data']);
    }
    if (dataClassName == 'GameCreateMatchRequest') {
      return deserialize<_i9.GameCreateMatchRequest>(data['data']);
    }
    if (dataClassName == 'GameEvent') {
      return deserialize<_i10.GameEvent>(data['data']);
    }
    if (dataClassName == 'GameException') {
      return deserialize<_i11.GameException>(data['data']);
    }
    if (dataClassName == 'GameJoinMatchRequest') {
      return deserialize<_i12.GameJoinMatchRequest>(data['data']);
    }
    if (dataClassName == 'GameKickParticipantRequest') {
      return deserialize<_i13.GameKickParticipantRequest>(data['data']);
    }
    if (dataClassName == 'GameLobbyParticipantView') {
      return deserialize<_i14.GameLobbyParticipantView>(data['data']);
    }
    if (dataClassName == 'GameLobbySeatView') {
      return deserialize<_i15.GameLobbySeatView>(data['data']);
    }
    if (dataClassName == 'GameLobbyView') {
      return deserialize<_i16.GameLobbyView>(data['data']);
    }
    if (dataClassName == 'GameMatch') {
      return deserialize<_i17.GameMatch>(data['data']);
    }
    if (dataClassName == 'GameMatchHistoryEntry') {
      return deserialize<_i18.GameMatchHistoryEntry>(data['data']);
    }
    if (dataClassName == 'GameMatchHistoryPage') {
      return deserialize<_i19.GameMatchHistoryPage>(data['data']);
    }
    if (dataClassName == 'GameMatchView') {
      return deserialize<_i20.GameMatchView>(data['data']);
    }
    if (dataClassName == 'GameParticipant') {
      return deserialize<_i21.GameParticipant>(data['data']);
    }
    if (dataClassName == 'GamePlayerCommandRequest') {
      return deserialize<_i22.GamePlayerCommandRequest>(data['data']);
    }
    if (dataClassName == 'GamePlayerQueryOutcome') {
      return deserialize<_i23.GamePlayerQueryOutcome>(data['data']);
    }
    if (dataClassName == 'GamePlayerQueryRequest') {
      return deserialize<_i24.GamePlayerQueryRequest>(data['data']);
    }
    if (dataClassName == 'GamePublicLobbyPage') {
      return deserialize<_i25.GamePublicLobbyPage>(data['data']);
    }
    if (dataClassName == 'GamePublicLobbyView') {
      return deserialize<_i26.GamePublicLobbyView>(data['data']);
    }
    if (dataClassName == 'GameRecipientSnapshot') {
      return deserialize<_i27.GameRecipientSnapshot>(data['data']);
    }
    if (dataClassName == 'GameReplayFrame') {
      return deserialize<_i28.GameReplayFrame>(data['data']);
    }
    if (dataClassName == 'GameResignMatchRequest') {
      return deserialize<_i29.GameResignMatchRequest>(data['data']);
    }
    if (dataClassName == 'GameResync') {
      return deserialize<_i30.GameResync>(data['data']);
    }
    if (dataClassName == 'GameSubmitTurnRequest') {
      return deserialize<_i31.GameSubmitTurnRequest>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i33.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _i34.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _i33.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _i34.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}

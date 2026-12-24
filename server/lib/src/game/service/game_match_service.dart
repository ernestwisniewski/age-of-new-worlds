import 'dart:collection';
import 'dart:convert';

import 'package:aonw_server/src/game/native/game_native_runtime.dart';
import 'package:aonw_server/src/game/service/game_turn_timeout_policy.dart';
import 'package:aonw_server/src/game/service/replay_checkpoint_cache.dart';
import 'package:aonw_server/src/game/service/stored_recipient_projection.dart';
import 'package:aonw_server/src/generated/protocol.dart';
import 'package:aonw_server_native/aonw_server_native.dart';
import 'package:crypto/crypto.dart';
import 'package:serverpod/serverpod.dart';

part 'game_match_service_activity.dart';
part 'game_match_service_admission.dart';
part 'game_match_service_commands.dart';
part 'game_match_service_compatibility.dart';
part 'game_match_service_creation.dart';
part 'game_match_service_discovery.dart';
part 'game_match_service_history.dart';
part 'game_match_service_ledger.dart';
part 'game_match_service_lifecycle.dart';
part 'game_match_service_membership.dart';
part 'game_match_service_presence.dart';
part 'game_match_service_queries.dart';
part 'game_match_service_quickplay.dart';
part 'game_match_service_quickplay_presence.dart';
part 'game_match_service_reference.dart';
part 'game_match_service_replay.dart';
part 'game_match_service_replay_journal.dart';
part 'game_match_service_replay_proof.dart';
part 'game_match_service_replay_reader.dart';
part 'game_match_service_support.dart';
part 'game_match_service_system.dart';
part 'game_match_service_timeout.dart';

const _maximumIdentifierLength = 128;
const _maximumContentDocumentBytes = 16 * 1024 * 1024;
const _maximumIdentityDocumentBytes = 2 * 1024 * 1024;
const _maximumCommandDocumentBytes = 64 * 1024;
const _maximumQueryDocumentBytes = 64 * 1024;

/// Transactional application service for engine-authoritative matches.
final class GameMatchService {
  GameMatchService({
    GameNativeRuntime? nativeRuntime,
    ReplayCheckpointCache? replayCache,
  }) : _native = nativeRuntime ?? aonwGameNativeRuntime,
       _replayCache = replayCache ?? ReplayCheckpointCache();

  final GameNativeRuntime _native;
  final ReplayCheckpointCache _replayCache;

  Future<GameMatchView> createMatch(
    Session session,
    GameCreateMatchRequest request,
  ) => _createMatch(this, session, request);

  Future<GameResync> joinMatch(Session session, GameJoinMatchRequest request) =>
      _joinMatch(this, session, request);

  Future<List<GameMatchView>> listMatches(Session session) =>
      _listMatches(session);

  Future<GamePublicLobbyPage> publicLobbies(
    Session session, {
    int? beforeListingId,
  }) => _publicLobbies(session, beforeListingId);

  Future<GameLobbyView> joinInvitation(
    Session session,
    String inviteCode, {
    String? preferredCountry,
  }) => _joinInvitation(session, inviteCode, preferredCountry);

  Future<GameLobbyView> quickplay(
    Session session,
    GameCreateMatchRequest fallback,
  ) => _quickplay(this, session, fallback);

  Future<GameMatchHistoryPage> matchHistory(
    Session session, {
    int? beforeParticipantId,
  }) => _matchHistory(session, beforeParticipantId);

  Future<GameReplayFrame> replayFrame(
    Session session,
    String matchId,
    int position, {
    int? throughRevision,
  }) => session.db.transaction(
    (transaction) => _replayFrame(
      this,
      session,
      matchId,
      position,
      throughRevision,
      transaction,
    ),
    settings: const TransactionSettings(
      isolationLevel: IsolationLevel.repeatableRead,
    ),
  );

  Future<GamePlayerQueryOutcome> replayQuery(
    Session session,
    GamePlayerQueryRequest request,
    int position, {
    int? throughRevision,
  }) => session.db.transaction(
    (transaction) => _replayQuery(
      this,
      session,
      request,
      position,
      throughRevision,
      transaction,
    ),
    settings: const TransactionSettings(
      isolationLevel: IsolationLevel.repeatableRead,
    ),
  );

  Future<GameMatchHistoryEntry> matchArchive(Session session, String matchId) =>
      _matchArchive(session, matchId);

  Future<String> exportMatchReference(Session session, String matchId) =>
      _exportMatchReference(session, matchId);

  Future<GameMatchHistoryEntry> inspectMatchReference(
    Session session,
    String document,
  ) => _inspectMatchReference(session, document);

  Future<GameLobbyView> lobby(Session session, String matchId) =>
      _lobby(session, matchId);

  Stream<GameLobbyView> watchLobby(Session session, String matchId) =>
      _watchLobby(this, session, matchId);

  Future<GameLobbyView> setReady(Session session, String matchId, bool ready) =>
      _setReady(session, matchId, ready);

  Future<GameLobbyView> startMatch(Session session, String matchId) =>
      _startMatch(this, session, matchId);

  Future<GameMatchView> leaveLobby(Session session, String matchId) =>
      _leaveLobby(session, matchId);

  Future<GameCommandOutcome> submitTurn(
    Session session,
    GameSubmitTurnRequest request,
  ) => _submitTurn(this, session, request);

  Future<GameCommandOutcome> applyCommand(
    Session session,
    GamePlayerCommandRequest request,
  ) => _applyCommand(this, session, request);

  Future<GameCommandOutcome> kickParticipant(
    Session session,
    GameKickParticipantRequest request,
  ) => _kickParticipant(this, session, request);

  Future<GameCommandOutcome> resignMatch(
    Session session,
    GameResignMatchRequest request,
  ) => _resignMatch(this, session, request);

  Future<bool> finalizeTimedOutTurn(
    Session session, {
    required String matchId,
    required DateTime now,
  }) => _finalizeTimedOutTurn(this, session, matchId: matchId, now: now);

  Future<GamePlayerQueryOutcome> query(
    Session session,
    GamePlayerQueryRequest request,
  ) => _query(this, session, request);

  Future<GameResync> resync(Session session, String matchId) =>
      _resync(this, session, matchId);
}

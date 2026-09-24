import 'package:aonw_server/src/game/service/game_match_service.dart';
import 'package:aonw_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

/// Authenticated endpoint for engine-authoritative multiplayer.
final class GameEndpoint extends Endpoint {
  GameEndpoint({GameMatchService? service})
    : _service = service ?? GameMatchService();

  final GameMatchService _service;

  @override
  bool get requireLogin => true;

  Future<GameMatchView> createMatch(
    Session session,
    GameCreateMatchRequest request,
  ) => _service.createMatch(session, request);

  Future<GameResync> joinMatch(Session session, GameJoinMatchRequest request) =>
      _service.joinMatch(session, request);

  Future<List<GameMatchView>> listMatches(Session session) =>
      _service.listMatches(session);

  Future<GamePublicLobbyPage> publicLobbies(
    Session session, {
    int? beforeListingId,
  }) => _service.publicLobbies(session, beforeListingId: beforeListingId);

  Future<GameLobbyView> joinInvitation(
    Session session,
    String inviteCode, {
    String? preferredCountry,
  }) => _service.joinInvitation(
    session,
    inviteCode,
    preferredCountry: preferredCountry,
  );

  Future<GameLobbyView> quickplay(
    Session session,
    GameCreateMatchRequest fallback,
  ) => _service.quickplay(session, fallback);

  Future<GameMatchHistoryPage> matchHistory(
    Session session, {
    int? beforeParticipantId,
  }) =>
      _service.matchHistory(session, beforeParticipantId: beforeParticipantId);

  Future<GameReplayFrame> replayFrame(
    Session session,
    String matchId,
    int position, {
    int? throughRevision,
  }) => _service.replayFrame(
    session,
    matchId,
    position,
    throughRevision: throughRevision,
  );

  Future<GamePlayerQueryOutcome> replayQuery(
    Session session,
    GamePlayerQueryRequest request,
    int position, {
    int? throughRevision,
  }) => _service.replayQuery(
    session,
    request,
    position,
    throughRevision: throughRevision,
  );

  Future<GameMatchHistoryEntry> matchArchive(Session session, String matchId) =>
      _service.matchArchive(session, matchId);

  Future<String> exportMatchReference(Session session, String matchId) =>
      _service.exportMatchReference(session, matchId);

  Future<GameMatchHistoryEntry> inspectMatchReference(
    Session session,
    String document,
  ) => _service.inspectMatchReference(session, document);

  Future<GameLobbyView> lobby(Session session, String matchId) =>
      _service.lobby(session, matchId);

  Stream<GameLobbyView> watchLobby(Session session, String matchId) =>
      _service.watchLobby(session, matchId);

  Future<GameLobbyView> setReady(Session session, String matchId, bool ready) =>
      _service.setReady(session, matchId, ready);

  Future<GameLobbyView> startMatch(Session session, String matchId) =>
      _service.startMatch(session, matchId);

  Future<GameMatchView> leaveLobby(Session session, String matchId) =>
      _service.leaveLobby(session, matchId);

  Future<GameCommandOutcome> submitTurn(
    Session session,
    GameSubmitTurnRequest request,
  ) => _service.submitTurn(session, request);

  Future<GameCommandOutcome> applyCommand(
    Session session,
    GamePlayerCommandRequest request,
  ) => _service.applyCommand(session, request);

  Future<GameCommandOutcome> kickParticipant(
    Session session,
    GameKickParticipantRequest request,
  ) => _service.kickParticipant(session, request);

  Future<GameCommandOutcome> resignMatch(
    Session session,
    GameResignMatchRequest request,
  ) => _service.resignMatch(session, request);

  Future<GamePlayerQueryOutcome> query(
    Session session,
    GamePlayerQueryRequest request,
  ) => _service.query(session, request);

  Future<GameResync> resync(Session session, String matchId) =>
      _service.resync(session, matchId);
}

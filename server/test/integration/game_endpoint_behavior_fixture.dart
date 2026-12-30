part of 'game_endpoint_smoke.dart';

const _historicalBehaviorFingerprint = 'aonw-engine/0.1.0/behavior-11';

Matcher _behaviorMismatch() => throwsA(
  isA<game.GameException>()
      .having((error) => error.code, 'code', 'behavior_fingerprint_mismatch')
      .having(
        (error) => error.message,
        'message',
        'match behavior fingerprint does not match the current engine',
      ),
);

extension _GameEndpointBehaviorFixture on _GameEndpointJourney {
  Future<game.GameMatch> _behaviorMatch(String matchId) async =>
      (await game.GameMatch.db.findFirstRow(
        databaseSession,
        where: (table) => table.publicId.equals(matchId),
      ))!;

  Future<game.GameMatch> _replaceBehavior(
    String matchId,
    String? fingerprint, {
    DateTime? deadline,
  }) async {
    final match = await _behaviorMatch(matchId);
    return game.GameMatch.db.updateRow(
      databaseSession,
      match.copyWith(
        replayBehaviorFingerprint: fingerprint,
        turnDeadlineAt: deadline ?? match.turnDeadlineAt,
      ),
    );
  }

  Future<Map<String, Object?>> _behaviorRows(String matchId) async {
    final match = await _behaviorMatch(matchId);
    return {
      'match': match.toJson(),
      ...await _behaviorJournalRows(match.id!),
      ...await _behaviorPresentationRows(match.id!),
    };
  }

  Future<Map<String, Object?>> _behaviorJournalRows(int matchId) async {
    final ledgers = await game.GameCommandLedger.db.find(
      databaseSession,
      where: (table) => table.matchId.equals(matchId),
      orderBy: (table) => table.id,
    );
    final events = await game.GameEvent.db.find(
      databaseSession,
      where: (table) => table.matchId.equals(matchId),
      orderBy: (table) => table.id,
    );
    final replay = await game.GameReplayEntry.db.find(
      databaseSession,
      where: (table) => table.matchId.equals(matchId),
      orderBy: (table) => table.id,
    );
    return {
      'ledgers': ledgers.map((row) => row.toJson()).toList(),
      'events': events.map((row) => row.toJson()).toList(),
      'replay': replay.map((row) => row.toJson()).toList(),
    };
  }

  Future<Map<String, Object?>> _behaviorPresentationRows(int matchId) async {
    final snapshots = await game.GameRecipientSnapshot.db.find(
      databaseSession,
      where: (table) => table.matchId.equals(matchId),
      orderBy: (table) => table.id,
    );
    final participants = await game.GameParticipant.db.find(
      databaseSession,
      where: (table) => table.matchId.equals(matchId),
      orderBy: (table) => table.id,
    );
    final publications = await game.GameLobbyListing.db.find(
      databaseSession,
      where: (table) => table.matchId.equals(matchId),
      orderBy: (table) => table.id,
    );
    final connections = await game.GameLobbyConnection.db.find(
      databaseSession,
      where: (table) => table.matchId.equals(matchId),
      orderBy: (table) => table.id,
    );
    return {
      'snapshots': snapshots.map((row) => row.toJson()).toList(),
      'participants': participants.map((row) => row.toJson()).toList(),
      'publications': publications.map((row) => row.toJson()).toList(),
      'connections': connections.map((row) => row.toJson()).toList(),
    };
  }

  Future<void> _expectStoredBehaviorResync(
    GameEndpoint endpoint,
    String matchId,
  ) async {
    final snapshots = await game.GameRecipientSnapshot.db.find(
      databaseSession,
      where: (table) => table.matchId.equals(_initialMatch.id!),
    );
    for (final session in [ownerSession, guestSession]) {
      final resync = await endpoint.resync(session, matchId);
      final stored = snapshots.singleWhere(
        (row) => row.playerId == resync.playerId,
      );
      expect(resync.snapshotJson, stored.snapshotJson);
      expect(resync.eventOffset, stored.eventOffset);
    }
  }

  game.GameCreateMatchRequest _behaviorQuickplayRequest() =>
      game.GameCreateMatchRequest(
        visibility: 'private',
        mapId: 'postgres-game-map',
        mapDocument: _mapDocument(),
        scenarioDocument: _scenarioDocument(),
        rulesetId: 'aonw-standard',
        matchIdentityJson: _matchIdentityDocument(),
        fogEnabled: true,
        creatorPlayerId: 'player-1',
      );
}

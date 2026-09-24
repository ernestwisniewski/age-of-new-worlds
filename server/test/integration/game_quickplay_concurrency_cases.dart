part of 'game_lobby_endpoint_smoke.dart';

void quickplayConcurrencyCases() {
  withServerpod(
    'Quickplay concurrency',
    (sessions, _) {
      test(
        'concurrent accounts fill each seat once across transactions',
        () async {
          addTearDown(shutdownAonwGameNativeHost);
          final users = [for (var i = 0; i < 4; i++) 'quick-concurrent-$i'];
          final callers = [
            for (final user in users) _authenticated(sessions, user).build(),
          ];
          final database = sessions.build();
          try {
            final results = await Future.wait([
              for (final caller in callers)
                GameEndpoint().quickplay(caller, _discoveryRequest('private')),
            ]);
            final ids = results.map((lobby) => lobby.match.matchId).toSet();
            expect(ids, hasLength(2));
            for (final id in ids) {
              final match = await _discoveryMatch(database, id);
              final claims = await game.GameParticipant.db.find(
                database,
                where: (table) => table.matchId.equals(match.id!),
              );
              expect(
                claims.map((claim) => claim.playerId).toSet(),
                hasLength(2),
              );
              expect(
                claims.map((claim) => claim.userIdentifier).toSet(),
                hasLength(2),
              );
              expect(claims.every((claim) => claim.readyAt != null), isTrue);
            }
            final repeated = await Future.wait([
              for (final caller in callers)
                GameEndpoint().quickplay(caller, _discoveryRequest('private')),
            ]);
            expect(
              repeated.map((lobby) => lobby.match.matchId),
              results.map((lobby) => lobby.match.matchId),
            );
          } finally {
            final claims = await game.GameParticipant.db.find(
              database,
              where: (table) => table.userIdentifier.inSet(users.toSet()),
            );
            final matchIds = claims.map((claim) => claim.matchId).toSet();
            if (matchIds.isNotEmpty) {
              await game.GameMatch.db.deleteWhere(
                database,
                where: (table) => table.id.inSet(matchIds),
              );
            }
          }
        },
      );
    },
    rollbackDatabase: RollbackDatabase.disabled,
    testServerOutputMode: TestServerOutputMode.normal,
  );
}

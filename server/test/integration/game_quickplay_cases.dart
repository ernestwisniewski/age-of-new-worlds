part of 'game_lobby_endpoint_smoke.dart';

void quickplayCases(TestSessionBuilder sessions) {
  test(
    'quickplay converges, retries safely and starts only with live ready participants',
    () async {
      addTearDown(shutdownAonwGameNativeHost);
      final owner = _authenticated(sessions, 'quick-owner').build();
      final guest = _authenticated(sessions, 'quick-guest').build();
      final observer = _authenticated(sessions, 'quick-observer').build();
      final endpoint = GameEndpoint();
      final request = _discoveryRequest('private');
      final first = await endpoint.quickplay(owner, request);
      expect(first.visibility, 'quickplay');
      expect(first.inviteCode, isNull);
      expect(
        first.participants.singleWhere((p) => p.isCurrentUser).isReady,
        isTrue,
      );
      final before = await _discoveryMatch(owner, first.match.matchId);
      final second = await endpoint.quickplay(
        guest,
        request.copyWith(
          scenarioDocument: jsonEncode(
            Map.fromEntries(
              (jsonDecode(request.scenarioDocument) as Map<String, dynamic>)
                  .entries
                  .toList()
                  .reversed,
            ),
          ),
        ),
      );
      expect(second.match.matchId, first.match.matchId);
      expect(
        second.participants.singleWhere((p) => p.isCurrentUser).playerId,
        'player-2',
      );
      expect(second.match.state, 'lobby');
      expect(
        (await endpoint.quickplay(guest, request)).match.matchId,
        first.match.matchId,
      );
      expect(await game.GameMatch.db.count(owner), 1);
      expect((await endpoint.publicLobbies(observer)).matches, isEmpty);
      await watchTestLobby(endpoint.watchLobby(owner, first.match.matchId));
      expect(
        (await endpoint.lobby(owner, first.match.matchId)).match.state,
        'lobby',
      );
      await watchTestLobby(endpoint.watchLobby(guest, first.match.matchId));
      final started = await endpoint.lobby(guest, first.match.matchId);
      expect(started.match.state, 'running');
      expect(
        (await endpoint.quickplay(guest, request)).match.matchId,
        first.match.matchId,
      );
      expect(await game.GameMatch.db.count(owner), 1);
      final after = await _discoveryMatch(owner, first.match.matchId);
      expect(after.canonicalStateJson, before.canonicalStateJson);
      expect(after.revision, before.revision);
      expect(after.turnDeadlineAt, isNotNull);
    },
  );

  test(
    'quickplay isolates content and skips expired queues while allowing cancellation',
    () async {
      addTearDown(shutdownAonwGameNativeHost);
      final owner = _authenticated(sessions, 'quick-expired-owner').build();
      final guest = _authenticated(sessions, 'quick-expired-guest').build();
      final third = _authenticated(sessions, 'quick-expired-third').build();
      final endpoint = GameEndpoint();
      final request = _discoveryRequest('private');
      final first = await endpoint.quickplay(owner, request);
      final differentFog = await endpoint.quickplay(
        guest,
        request.copyWith(fogEnabled: false),
      );
      expect(differentFog.match.matchId, isNot(first.match.matchId));
      final match = await _discoveryMatch(owner, first.match.matchId);
      final publication = (await game.GameLobbyListing.db.findFirstRow(
        owner,
        where: (t) => t.matchId.equals(match.id!),
      ))!;
      await game.GameLobbyListing.db.updateRow(
        owner,
        publication.copyWith(
          availableUntil: DateTime.now().toUtc().subtract(
            const Duration(seconds: 1),
          ),
        ),
      );
      final replacement = await endpoint.quickplay(third, request);
      expect(replacement.match.matchId, isNot(first.match.matchId));
      expect(replacement.match.matchId, isNot(differentFog.match.matchId));
      expect(
        (await endpoint.quickplay(owner, request)).match.matchId,
        first.match.matchId,
      );
      final left = await endpoint.leaveLobby(third, replacement.match.matchId);
      expect(left.state, 'abandoned');
      await expectLater(
        endpoint.createMatch(owner, request.copyWith(visibility: 'quickplay')),
        throwsA(_gameError('quickplay_required')),
      );
    },
  );
}

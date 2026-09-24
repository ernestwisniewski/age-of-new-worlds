part of 'game_lobby_endpoint_smoke.dart';

void lobbyDiscoveryCases(TestSessionBuilder sessions) {
  test(
    'private invitation gates every new claim and preserves canonical state',
    () async {
      addTearDown(shutdownAonwGameNativeHost);
      final owner = _authenticated(sessions, 'private-owner').build();
      final guest = _authenticated(sessions, 'private-guest').build();
      final stranger = _authenticated(sessions, 'private-stranger').build();
      final endpoint = GameEndpoint();
      final match = await endpoint.createMatch(
        owner,
        _discoveryRequest('private'),
      );
      final lobby = await endpoint.lobby(owner, match.matchId);
      expect(lobby.visibility, 'private');
      expect(lobby.name, 'Evening match');
      expect(lobby.inviteCode, isNotEmpty);
      expect((await endpoint.publicLobbies(guest)).matches, isEmpty);
      final before = await _discoveryMatch(owner, match.matchId);
      for (final code in <String?>[null, 'wrong-invitation']) {
        await expectLater(
          endpoint.joinMatch(
            guest,
            game.GameJoinMatchRequest(
              matchId: match.matchId,
              playerId: 'player-2',
              inviteCode: code,
            ),
          ),
          throwsA(_gameError('invitation_required')),
        );
      }
      await expectLater(
        endpoint.lobby(stranger, match.matchId),
        throwsA(isA<game.GameException>()),
      );
      await expectLater(
        endpoint.joinInvitation(guest, 'unknown-invitation'),
        throwsA(_gameError('invitation_not_found')),
      );
      final joined = await endpoint.joinInvitation(
        guest,
        lobby.inviteCode!,
        preferredCountry: 'germany',
      );
      expect(
        joined.participants.singleWhere((p) => p.isCurrentUser).playerId,
        'player-2',
      );
      final repeated = await endpoint.joinInvitation(guest, lobby.inviteCode!);
      expect(repeated.participants.where((p) => p.isCurrentUser), hasLength(1));
      await expectLater(
        endpoint.joinInvitation(stranger, lobby.inviteCode!),
        throwsA(_gameError('lobby_full')),
      );
      final after = await _discoveryMatch(owner, match.matchId);
      expect(after.canonicalStateJson, before.canonicalStateJson);
      expect(after.revision, before.revision);
      expect(after.eventOffset, before.eventOffset);
      await endpoint.leaveLobby(owner, match.matchId);
      expect(
        (await endpoint.lobby(guest, match.matchId)).inviteCode,
        lobby.inviteCode,
      );
      await endpoint.leaveLobby(guest, match.matchId);
      await expectLater(
        endpoint.joinInvitation(stranger, lobby.inviteCode!),
        throwsA(_gameError('invitation_not_found')),
      );
    },
  );

  test(
    'public discovery advertises only connected open lobbies and available seats',
    () async {
      addTearDown(shutdownAonwGameNativeHost);
      final owner = _authenticated(sessions, 'public-owner').build();
      final guest = _authenticated(sessions, 'public-guest').build();
      final observer = _authenticated(sessions, 'public-observer').build();
      final endpoint = GameEndpoint();
      final match = await endpoint.createMatch(
        owner,
        _discoveryRequest('public'),
      );
      expect((await endpoint.publicLobbies(guest)).matches, isEmpty);
      final connection = await watchTestLobby(
        endpoint.watchLobby(owner, match.matchId),
      );
      var page = await endpoint.publicLobbies(guest);
      expect(page.matches, hasLength(1));
      expect(page.matches.single.name, 'Evening match');
      expect(page.matches.single.occupiedSeats, 1);
      expect(page.matches.single.totalSeats, 2);
      expect(page.matches.single.availableSeats.single.playerId, 'player-2');
      expect(page.matches.single.availableSeats.single.country, 'germany');
      expect((await endpoint.publicLobbies(owner)).matches, isEmpty);
      expect((await endpoint.lobby(owner, match.matchId)).inviteCode, isNull);
      await endpoint.joinMatch(
        guest,
        game.GameJoinMatchRequest(matchId: match.matchId, playerId: 'player-2'),
      );
      expect((await endpoint.publicLobbies(observer)).matches, isEmpty);
      await endpoint.leaveLobby(guest, match.matchId);
      page = await endpoint.publicLobbies(observer);
      expect(page.matches, hasLength(1));
      await connection.cancel();
      expect((await endpoint.publicLobbies(observer)).matches, isEmpty);
      await expectLater(
        endpoint.publicLobbies(guest, beforeListingId: 0),
        throwsA(_gameError('invalid_cursor')),
      );
    },
  );

  test(
    'directory cursor advances across filtered pages without leaking private entries',
    () async {
      addTearDown(shutdownAonwGameNativeHost);
      final owner = _authenticated(sessions, 'directory-owner').build();
      final guest = _authenticated(sessions, 'directory-guest').build();
      final endpoint = GameEndpoint();
      final match = await endpoint.createMatch(
        owner,
        _discoveryRequest('public'),
      );
      final template = await _discoveryMatch(owner, match.matchId);
      // These rows deliberately have no owner connection: they consume bounded
      // scan pages but must never become public results.
      for (var i = 0; i < 33; i++) {
        final row = await game.GameMatch.db.insertRow(
          owner,
          template.copyWith(id: null, publicId: 'directory-empty-$i'),
        );
        await game.GameLobbyListing.db.insertRow(
          owner,
          game.GameLobbyListing(
            matchId: row.id!,
            visibility: 'public',
            name: 'Empty',
          ),
        );
      }
      await watchTestLobby(endpoint.watchLobby(owner, match.matchId));
      final first = await endpoint.publicLobbies(guest);
      expect(first.matches, isEmpty);
      expect(first.beforeListingId, isNotNull);
      final second = await endpoint.publicLobbies(
        guest,
        beforeListingId: first.beforeListingId,
      );
      expect(second.matches.single.match.matchId, match.matchId);
      expect(second.beforeListingId, isNull);
    },
  );

  test(
    'publication rejects unknown access modes and oversized names before persistence',
    () async {
      addTearDown(shutdownAonwGameNativeHost);
      final owner = _authenticated(sessions, 'invalid-directory-owner').build();
      final endpoint = GameEndpoint();
      await expectLater(
        endpoint.createMatch(owner, _discoveryRequest('unexpected')),
        throwsA(_gameError('invalid_visibility')),
      );
      await expectLater(
        endpoint.createMatch(
          owner,
          _discoveryRequest('private').copyWith(name: 'x' * 81),
        ),
        throwsA(_gameError('invalid_lobby_name')),
      );
      expect(await game.GameMatch.db.count(owner), 0);
      expect(await game.GameLobbyListing.db.count(owner), 0);
    },
  );
}

game.GameCreateMatchRequest _discoveryRequest(String visibility) =>
    game.GameCreateMatchRequest(
      mapId: 'postgres-ai-owner-map',
      mapDocument: _mapDocument(),
      scenarioDocument: _scenarioDocument(),
      rulesetId: 'aonw-standard',
      matchIdentityJson: _matchIdentityDocument(aiOwner: false),
      fogEnabled: true,
      creatorPlayerId: 'player-1',
      visibility: visibility,
      name: ' Evening match ',
    );

Matcher _gameError(String code) =>
    isA<game.GameException>().having((e) => e.code, 'code', code);

Future<game.GameMatch> _discoveryMatch(Session session, String id) async =>
    (await game.GameMatch.db.findFirstRow(
      session,
      where: (table) => table.publicId.equals(id),
    ))!;

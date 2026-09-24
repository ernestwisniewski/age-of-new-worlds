part of 'multiplayer_coordinator_test.dart';

void lobbyDiscoveryCases() {
  test(
    'directory appends supplied pages and preserves them on a failed refresh',
    () async {
      final session = _Session()..restored = _account;
      final calls = <int?>[];
      session.directoryRequest = (cursor) async {
        calls.add(cursor);
        return PublicLobbyPageView(
          matches: [_publicLobby()],
          beforeListingId: cursor == null ? 10 : null,
        );
      };
      final coordinator = _coordinator(session);
      addTearDown(coordinator.close);
      await coordinator.initialize();
      await coordinator.loadPublicLobbies();
      await coordinator.loadPublicLobbies(nextPage: true);
      var state = coordinator.state as MultiplayerLobby;
      expect(state.directory!.matches, hasLength(1));
      expect(state.directory!.beforeListingId, isNull);
      expect(calls, [null, 10]);
      await coordinator.loadPublicLobbies(nextPage: true);
      expect(calls, hasLength(2));
      session.directoryRequest = (_) async =>
          throw const MultiplayerSessionException(
            code: 'offline',
            message: 'offline',
          );
      await coordinator.loadPublicLobbies();
      state = coordinator.state as MultiplayerLobby;
      expect(state.failureCode, 'offline');
      expect(state.directory!.matches, hasLength(1));
    },
  );

  test(
    'filtered empty pages still advance and a repeated cursor is rejected',
    () async {
      final session = _Session()..restored = _account;
      session.directoryRequest = (_) async =>
          const PublicLobbyPageView(matches: [], beforeListingId: 10);
      final coordinator = _coordinator(session);
      addTearDown(coordinator.close);
      await coordinator.initialize();
      await coordinator.loadPublicLobbies();
      expect(
        (coordinator.state as MultiplayerLobby).directory!.beforeListingId,
        10,
      );
      await coordinator.loadPublicLobbies(nextPage: true);
      expect((coordinator.state as MultiplayerLobby).failureCode, isNotNull);
      expect((coordinator.state as MultiplayerLobby).busy, isFalse);
    },
  );

  test(
    'directory response after sign-out cannot restore another account lobby',
    () async {
      final pending = Completer<PublicLobbyPageView>();
      final session = _Session()
        ..restored = _account
        ..directoryRequest = (_) => pending.future;
      final coordinator = _coordinator(session);
      addTearDown(coordinator.close);
      await coordinator.initialize();
      final read = coordinator.loadPublicLobbies();
      await coordinator.signOut();
      pending.complete(PublicLobbyPageView(matches: [_publicLobby()]));
      await read;
      expect(coordinator.state, isA<MultiplayerSignedOut>());
    },
  );

  test(
    'invitation uses the returned seat and trims only the entered code',
    () async {
      final session = _Session()..restored = _account;
      session.invitationRequest = (code) async {
        expect(code, 'invitation-1');
        return _lobbyView(currentPlayerId: 'player-2');
      };
      final coordinator = _coordinator(session);
      addTearDown(coordinator.close);
      await coordinator.initialize();
      await coordinator.joinInvitation(' invitation-1 ');
      expect(
        (coordinator.state as MultiplayerWaitingRoom)
            .lobby
            .currentParticipant
            .playerId,
        'player-2',
      );
    },
  );

  test(
    'quickplay that already started opens a fresh recipient projection',
    () async {
      final session = _Session()..restored = _account;
      session.quickplayRequest = () async =>
          _lobbyView(phase: MultiplayerMatchPhase.running, ready: true);
      final coordinator = _coordinator(session);
      addTearDown(coordinator.close);
      await coordinator.initialize();
      await coordinator.quickplay(MultiplayerMatchSetupView.defaults);
      expect(coordinator.state, isA<MultiplayerInMatch>());
      expect(session.resyncCount, 1);
    },
  );

  test(
    'quickplay ignores duplicate presses and a response after sign-out',
    () async {
      final pending = Completer<MultiplayerMatchLobbyView>();
      final session = _Session()
        ..restored = _account
        ..quickplayRequest = () => pending.future;
      final coordinator = _coordinator(session);
      addTearDown(coordinator.close);
      await coordinator.initialize();
      final request = coordinator.quickplay(MultiplayerMatchSetupView.defaults);
      await Future<void>.delayed(Duration.zero);
      await coordinator.quickplay(MultiplayerMatchSetupView.defaults);
      expect(session.quickplayCalls, 1);
      await coordinator.signOut();
      pending.complete(_lobbyView());
      await request;
      expect(coordinator.state, isA<MultiplayerSignedOut>());
    },
  );

  for (final quickplay in [false, true]) {
    test(
      'sign-out during document preparation prevents remote creation ($quickplay)',
      () async {
        final session = _Session()..restored = _account;
        final documents = _DelayedDiscoveryDocuments();
        final coordinator = MultiplayerCoordinator(
          session: session,
          documents: documents,
        );
        addTearDown(coordinator.close);
        await coordinator.initialize();
        final request = quickplay
            ? coordinator.quickplay(MultiplayerMatchSetupView.defaults)
            : coordinator.createMatch();
        await coordinator.signOut();
        documents.pending.complete(
          await const _Documents().load(MultiplayerMatchSetupView.defaults),
        );
        await request;
        expect(session.quickplayCalls, 0);
        expect(session.lobbyView.match.phase, MultiplayerMatchPhase.running);
        expect(coordinator.state, isA<MultiplayerSignedOut>());
      },
    );
  }
}

PublicLobbyView _publicLobby() => PublicLobbyView(
  match: _lobbyView().match,
  name: 'Open lobby',
  occupiedSeats: 1,
  totalSeats: 2,
  availableSeats: const [
    PublicLobbySeatView(
      playerId: 'player-2',
      name: 'Player two',
      country: 'germany',
      colorValue: 0xff24608b,
    ),
  ],
);

final class _DelayedDiscoveryDocuments
    implements MultiplayerMatchDocumentSource {
  final pending = Completer<MultiplayerMatchDocuments>();
  @override
  Future<MultiplayerMatchDocuments> load(MultiplayerMatchSetupView setup) =>
      pending.future;
}

part of 'multiplayer_coordinator_test.dart';

void onlineArchiveCases() {
  test(
    'archive operations retain session state and forward only identity',
    () async {
      final session = _Session()..restored = _account;
      final entry = MatchHistoryEntryView(
        match: session.matches.first,
        playerId: 'player-1',
        turn: 1,
      );
      final calls = <String>[];
      session.archiveRead = (id) async {
        calls.add(id);
        return entry;
      };
      session.referenceExport = (id) async {
        calls.add(id);
        return 'reference';
      };
      final coordinator = _coordinator(session);
      addTearDown(coordinator.close);
      await coordinator.initialize();
      final before = coordinator.state;
      expect(coordinator.archiveAccountId, _account.userId);
      expect(await coordinator.readArchive('match-1'), same(entry));
      expect(await coordinator.exportReference('match-1'), 'reference');
      expect(await coordinator.inspectReference('document'), same(entry));
      expect(calls, ['match-1', 'match-1', 'document']);
      expect(coordinator.state, same(before));
      expect(session.commandIds, isEmpty);
    },
  );

  test('archive reads cannot survive signing out', () async {
    final session = _Session()..restored = _account;
    final response = Completer<MatchHistoryEntryView>();
    session.archiveRead = (_) => response.future;
    final coordinator = _coordinator(session);
    addTearDown(coordinator.close);
    await coordinator.initialize();
    final pending = expectLater(
      coordinator.readArchive('match-1'),
      throwsA(
        isA<MultiplayerSessionException>().having(
          (error) => error.code,
          'code',
          'history_session_changed',
        ),
      ),
    );
    await coordinator.signOut();
    response.complete(
      MatchHistoryEntryView(
        match: session.matches.first,
        playerId: 'player-1',
        turn: 1,
      ),
    );
    await pending;
    expect(coordinator.archiveAccountId, isNull);
    await expectLater(
      coordinator.exportReference('match-1'),
      throwsA(
        isA<MultiplayerSessionException>().having(
          (error) => error.code,
          'code',
          'authentication_required',
        ),
      ),
    );
  });
}

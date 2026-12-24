part of 'game_endpoint_smoke.dart';

void commandRetryCases(TestSessionBuilder sessions) {
  test(
    'matches reordered fields and rejects a different unit or action',
    () async {
      addTearDown(shutdownAonwGameNativeHost);
      await _GameEndpointJourney(sessions).verifyCommandRetries();
    },
  );
  test('rejects a retry when the original request is missing', () async {
    addTearDown(shutdownAonwGameNativeHost);
    await _GameEndpointJourney(sessions).verifyMissingRequest();
  });
  test('rejects a changed revision on turn submission', () async {
    addTearDown(shutdownAonwGameNativeHost);
    await _GameEndpointJourney(sessions).verifySubmitConflict();
  });
  test(
    'a remaining player can recover a command after the match ends',
    () async {
      addTearDown(shutdownAonwGameNativeHost);
      await _GameEndpointJourney(sessions).verifyFinishedRetry();
    },
  );
}

Matcher _commandIdConflict() => throwsA(
  isA<game.GameException>().having(
    (error) => error.code,
    'code',
    'command_id_conflict',
  ),
);

game.GamePlayerCommandRequest _fortifyRetry(
  _JoinedMatch joined, {
  String unitId = 'unit-1',
}) => game.GamePlayerCommandRequest(
  matchId: joined.created.matchId,
  clientCommandId: 'owner-fortify-1',
  commandJson: jsonEncode({
    'unitId': unitId,
    'expectedRevision': joined.created.revision,
    'type': 'fortifyUnit',
  }),
);

extension _GameEndpointRetries on _GameEndpointJourney {
  Future<void> verifyCommandRetries() async {
    final joined = await _createAndJoin();
    await _fortifyOwner(joined);
    final matchId = joined.created.matchId;
    final before = await _behaviorRows(matchId);
    final request = _fortifyRetry(joined);
    final retry = await joined.endpoint.applyCommand(ownerSession, request);
    await _expectBehaviorDuplicate(retry);
    await expectLater(
      joined.endpoint.applyCommand(
        ownerSession,
        _fortifyRetry(joined, unitId: 'unit-2'),
      ),
      _commandIdConflict(),
    );
    await expectLater(
      joined.endpoint.kickParticipant(
        ownerSession,
        game.GameKickParticipantRequest(
          matchId: matchId,
          clientCommandId: request.clientCommandId,
          expectedRevision: joined.created.revision,
          targetPlayerId: 'player-2',
        ),
      ),
      _commandIdConflict(),
    );
    expect(await _behaviorRows(matchId), before);
  }

  Future<void> verifyMissingRequest() async {
    final joined = await _createAndJoin();
    await _fortifyOwner(joined);
    final request = _fortifyRetry(joined);
    final match = await _behaviorMatch(request.matchId);
    final ledger = (await game.GameCommandLedger.db.findFirstRow(
      databaseSession,
      where: (table) =>
          table.matchId.equals(match.id!) &
          table.clientCommandId.equals(request.clientCommandId),
    ))!;
    await game.GameCommandLedger.db.updateRow(
      databaseSession,
      ledger.copyWith(requestJson: null),
    );
    final before = await _behaviorRows(request.matchId);
    await expectLater(
      joined.endpoint.applyCommand(ownerSession, request),
      _commandIdConflict(),
    );
    expect(await _behaviorRows(request.matchId), before);
  }

  Future<void> verifySubmitConflict() async {
    final joined = await _createAndJoin();
    final revision = await _fortifyOwner(joined);
    final turn = await _submitOwner(joined, revision);
    final matchId = joined.created.matchId;
    final before = await _behaviorRows(matchId);
    await expectLater(
      joined.endpoint.submitTurn(
        ownerSession,
        game.GameSubmitTurnRequest(
          matchId: matchId,
          clientCommandId: turn.accepted.clientCommandId,
          expectedRevision: revision + 1,
        ),
      ),
      _commandIdConflict(),
    );
    expect(await _behaviorRows(matchId), before);
  }

  Future<void> runResignation() async {
    final joined = await _createAndJoin();
    await _verifyResignation(joined);
    final matchId = joined.created.matchId;
    final before = await _behaviorRows(matchId);
    await expectLater(
      joined.endpoint.resignMatch(
        ownerSession,
        game.GameResignMatchRequest(
          matchId: matchId,
          clientCommandId: 'owner-resign-1',
          expectedRevision: joined.created.revision + 1,
        ),
      ),
      _commandIdConflict(),
    );
    expect(await _behaviorRows(matchId), before);
  }

  Future<void> verifyFinishedRetry() async {
    final joined = await _createAndJoin();
    final revision = await _fortifyOwner(joined);
    final matchId = joined.created.matchId;
    await joined.endpoint.resignMatch(
      guestSession,
      game.GameResignMatchRequest(
        matchId: matchId,
        clientCommandId: 'guest-resign-1',
        expectedRevision: revision,
      ),
    );
    expect((await _behaviorMatch(matchId)).state, 'finished');
    final before = await _behaviorRows(matchId);
    final request = _fortifyRetry(joined);
    final retry = await joined.endpoint.applyCommand(ownerSession, request);
    await _expectBehaviorDuplicate(retry);
    await expectLater(
      joined.endpoint.applyCommand(
        ownerSession,
        request.copyWith(clientCommandId: 'owner-fortify-new'),
      ),
      throwsA(
        isA<game.GameException>().having(
          (error) => error.code,
          'code',
          'match_finished',
        ),
      ),
    );
    expect(await _behaviorRows(matchId), before);
  }
}

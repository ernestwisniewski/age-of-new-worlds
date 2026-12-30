part of 'game_endpoint_smoke.dart';

enum _BehaviorOperation {
  player,
  submit,
  kick,
  resign,
  timeout,
  query,
  activity,
}

void behaviorCompatibilityCases(TestSessionBuilder sessions) {
  test(
    'current quickplay skips legacy behavior queue without writes',
    () async {
      addTearDown(shutdownAonwGameNativeHost);
      await _GameEndpointJourney(sessions).verifyLegacyBehaviorQueue();
    },
  );
  test('current behavior supports routine and activity queries', () async {
    addTearDown(shutdownAonwGameNativeHost);
    await _GameEndpointJourney(sessions).verifyCurrentBehaviorQueries();
  });
  for (final fingerprint in [_historicalBehaviorFingerprint, null]) {
    final label = fingerprint == null ? 'missing' : 'historical';
    for (final operation in _BehaviorOperation.values) {
      test(
        '$label behavior rejects ${operation.name} without writes',
        () async {
          addTearDown(shutdownAonwGameNativeHost);
          await _GameEndpointJourney(
            sessions,
          ).verifyBehaviorRejection(fingerprint, operation);
        },
      );
    }
    test('$label behavior rejects manual lobby activation', () async {
      addTearDown(shutdownAonwGameNativeHost);
      await _GameEndpointJourney(sessions).verifyBehaviorLobby(fingerprint);
    });
    test('$label behavior preserves player and submit duplicates', () async {
      addTearDown(shutdownAonwGameNativeHost);
      await _GameEndpointJourney(
        sessions,
      ).verifyBehaviorDuplicates(fingerprint);
    });
    test('$label behavior preserves completed resignation duplicate', () async {
      addTearDown(shutdownAonwGameNativeHost);
      await _GameEndpointJourney(
        sessions,
      ).verifyBehaviorResignDuplicate(fingerprint);
    });
    for (final retry in [false, true]) {
      test(
        '$label behavior rejects quickplay ${retry ? 'retry' : 'claim'}',
        () async {
          addTearDown(shutdownAonwGameNativeHost);
          await _GameEndpointJourney(
            sessions,
          ).verifyBehaviorQuickplay(fingerprint, retry: retry);
        },
      );
    }
    test('$label behavior rejects automatic quickplay activation', () async {
      addTearDown(shutdownAonwGameNativeHost);
      await _GameEndpointJourney(
        sessions,
      ).verifyBehaviorAutomaticStart(fingerprint);
    });
  }
}

extension _GameEndpointBehaviorCompatibility on _GameEndpointJourney {
  Future<void> verifyCurrentBehaviorQueries() async {
    final joined = await _createAndJoin();
    await _fortifyOwner(joined);
    final match = await _behaviorMatch(joined.created.matchId);
    final before = await _behaviorRows(match.publicId);
    for (final type in ['unitActionOptions', 'activityTimeline']) {
      final result = await joined.endpoint.query(
        ownerSession,
        game.GamePlayerQueryRequest(
          matchId: match.publicId,
          queryJson: jsonEncode({
            'type': type,
            'expectedRevision': match.revision,
            if (type == 'unitActionOptions') 'unitId': 'unit-1',
          }),
        ),
      );
      final outcome = _object(jsonDecode(result.outcomeJson));
      expect(outcome['status'], 'success');
      if (type == 'unitActionOptions') {
        final options = _object(outcome['result']);
        expect(options['canHeal'], isFalse);
        expect(options['supply'], {
          'status': 'outOfRange',
          'source': null,
          'distance': null,
          'range': null,
          'recoveryPerTurn': 1,
        });
        expect(options['queuedMove'], isNull);
        expect(options.keys, contains('queuedMove'));
        expect(options['hasCancelableOrder'], isTrue);
        expect(options['isTurnSkipped'], isFalse);
        expect(options['canCancel'], isTrue);
        expect(options.keys, isNot(contains('activeOrder')));
        expect(options.keys, isNot(contains('orderFacts')));
        expect(
          options['workerJobCancelRejectionCode'],
          'worker_job_not_active',
        );
        expect(
          options['workerAssignmentCancelRejectionCode'],
          'worker_assignment_not_active',
        );
      }
    }
    expect(await _behaviorRows(match.publicId), before);
  }

  Future<void> verifyBehaviorRejection(
    String? fingerprint,
    _BehaviorOperation operation,
  ) async {
    final joined = await _createAndJoin();
    await _fortifyOwner(joined);
    final now = DateTime.now().toUtc();
    final match = await _replaceBehavior(
      joined.created.matchId,
      fingerprint,
      deadline: now.subtract(const Duration(seconds: 1)),
    );
    final before = await _behaviorRows(match.publicId);
    expect((before['replay']! as List<Object?>), isNotEmpty);
    await expectLater(
      _attemptBehaviorOperation(joined, match, operation, now),
      _behaviorMismatch(),
    );
    if (operation == _BehaviorOperation.timeout) {
      final result = await const GameTurnTimeoutService(
        batchSize: 4,
      ).run(databaseSession, now: now);
      expect(result.finalized, 0);
      expect(result.failures.single.matchId, match.publicId);
    }
    await _expectStoredBehaviorResync(joined.endpoint, match.publicId);
    expect(await _behaviorRows(match.publicId), before);
  }

  Future<Object?> _attemptBehaviorOperation(
    _JoinedMatch joined,
    game.GameMatch match,
    _BehaviorOperation operation,
    DateTime now,
  ) => switch (operation) {
    _BehaviorOperation.player => joined.endpoint.applyCommand(
      ownerSession,
      game.GamePlayerCommandRequest(
        matchId: match.publicId,
        clientCommandId: 'incompatible-player',
        commandJson: jsonEncode({
          'type': 'cancelUnitAction',
          'expectedRevision': match.revision,
          'unitId': 'unit-1',
        }),
      ),
    ),
    _BehaviorOperation.submit => joined.endpoint.submitTurn(
      ownerSession,
      game.GameSubmitTurnRequest(
        matchId: match.publicId,
        clientCommandId: 'incompatible-submit',
        expectedRevision: match.revision,
      ),
    ),
    _BehaviorOperation.kick => joined.endpoint.kickParticipant(
      ownerSession,
      game.GameKickParticipantRequest(
        matchId: match.publicId,
        clientCommandId: 'incompatible-kick',
        expectedRevision: match.revision,
        targetPlayerId: 'player-2',
      ),
    ),
    _BehaviorOperation.resign => joined.endpoint.resignMatch(
      ownerSession,
      game.GameResignMatchRequest(
        matchId: match.publicId,
        clientCommandId: 'incompatible-resign',
        expectedRevision: match.revision,
      ),
    ),
    _BehaviorOperation.timeout => GameMatchService().finalizeTimedOutTurn(
      databaseSession,
      matchId: match.publicId,
      now: now,
    ),
    _BehaviorOperation.query => joined.endpoint.query(
      ownerSession,
      game.GamePlayerQueryRequest(
        matchId: match.publicId,
        queryJson: jsonEncode({
          'type': 'unitActionOptions',
          'expectedRevision': match.revision,
          'unitId': 'unit-1',
        }),
      ),
    ),
    _BehaviorOperation.activity => joined.endpoint.query(
      ownerSession,
      game.GamePlayerQueryRequest(
        matchId: match.publicId,
        queryJson: jsonEncode({
          'type': 'activityTimeline',
          'expectedRevision': match.revision,
        }),
      ),
    ),
  };

  Future<void> verifyBehaviorLobby(String? fingerprint) async {
    final joined = await _createAndJoin(start: false);
    final ownerWatch = await watchTestLobby(
      joined.endpoint.watchLobby(ownerSession, joined.created.matchId),
    );
    final guestWatch = await watchTestLobby(
      joined.endpoint.watchLobby(guestSession, joined.created.matchId),
    );
    await joined.endpoint.setReady(ownerSession, joined.created.matchId, true);
    await joined.endpoint.setReady(guestSession, joined.created.matchId, true);
    final match = await _replaceBehavior(joined.created.matchId, fingerprint);
    expect(
      (await joined.endpoint.lobby(ownerSession, match.publicId)).canStart,
      isTrue,
    );
    final before = await _behaviorRows(match.publicId);
    await expectLater(
      joined.endpoint.startMatch(ownerSession, match.publicId),
      _behaviorMismatch(),
    );
    await _expectStoredBehaviorResync(joined.endpoint, match.publicId);
    expect(await _behaviorRows(match.publicId), before);
    await ownerWatch.cancel();
    await guestWatch.cancel();
  }

  Future<void> verifyBehaviorDuplicates(String? fingerprint) async {
    final joined = await _createAndJoin();
    final revision = await _fortifyOwner(joined);
    await _submitOwner(joined, revision);
    final match = await _replaceBehavior(joined.created.matchId, fingerprint);
    final before = await _behaviorRows(match.publicId);
    final player = await joined.endpoint.applyCommand(
      ownerSession,
      game.GamePlayerCommandRequest(
        matchId: match.publicId,
        clientCommandId: 'owner-fortify-1',
        commandJson: jsonEncode({
          'type': 'fortifyUnit',
          'expectedRevision': joined.created.revision,
          'unitId': 'unit-1',
        }),
      ),
    );
    final submit = await joined.endpoint.submitTurn(
      ownerSession,
      game.GameSubmitTurnRequest(
        matchId: match.publicId,
        clientCommandId: 'owner-submit-1',
        expectedRevision: revision,
      ),
    );
    await _expectBehaviorDuplicate(player);
    await _expectBehaviorDuplicate(submit);
    expect(await _behaviorRows(match.publicId), before);
  }

  Future<void> verifyBehaviorResignDuplicate(String? fingerprint) async {
    final joined = await _createAndJoin();
    await _verifyResignation(joined);
    final match = await _replaceBehavior(joined.created.matchId, fingerprint);
    final before = await _behaviorRows(match.publicId);
    final retry = await joined.endpoint.resignMatch(
      ownerSession,
      game.GameResignMatchRequest(
        matchId: match.publicId,
        clientCommandId: 'owner-resign-1',
        expectedRevision: joined.created.revision,
      ),
    );
    await _expectBehaviorDuplicate(retry);
    expect(await _behaviorRows(match.publicId), before);
  }

  Future<void> _expectBehaviorDuplicate(game.GameCommandOutcome outcome) async {
    final ledger = (await game.GameCommandLedger.db.findFirstRow(
      databaseSession,
      where: (table) => table.clientCommandId.equals(outcome.clientCommandId),
    ))!;
    expect(outcome.duplicate, isTrue);
    expect(outcome.outcomeJson, ledger.recipientOutcomeJson);
    expect(outcome.initialEventOffset, ledger.initialEventOffset);
    expect(outcome.finalEventOffset, ledger.finalEventOffset);
  }

  Future<void> verifyBehaviorQuickplay(
    String? fingerprint, {
    required bool retry,
  }) async {
    final endpoint = GameEndpoint();
    final request = _behaviorQuickplayRequest();
    final created = await endpoint.quickplay(ownerSession, request);
    await _replaceBehavior(created.match.matchId, fingerprint);
    final before = await _behaviorRows(created.match.matchId);
    await expectLater(
      endpoint.quickplay(retry ? ownerSession : guestSession, request),
      _behaviorMismatch(),
    );
    expect(await _behaviorRows(created.match.matchId), before);
    expect(await game.GameMatch.db.count(databaseSession), 1);
  }

  Future<void> verifyBehaviorAutomaticStart(String? fingerprint) async {
    final endpoint = GameEndpoint();
    final request = _behaviorQuickplayRequest();
    final created = await endpoint.quickplay(ownerSession, request);
    final matchId = created.match.matchId;
    await endpoint.quickplay(guestSession, request);
    final ownerWatch = await watchTestLobby(
      endpoint.watchLobby(ownerSession, matchId),
    );
    final match = await _replaceBehavior(matchId, fingerprint);
    final before = await _behaviorRows(matchId);
    await expectLater(
      endpoint.watchLobby(guestSession, matchId),
      emitsError(
        isA<game.GameException>().having(
          (error) => error.code,
          'code',
          'behavior_fingerprint_mismatch',
        ),
      ),
    );
    expect(await _behaviorRows(matchId), before);
    expect((await _behaviorMatch(matchId)).state, match.state);
    await ownerWatch.cancel();
  }
}

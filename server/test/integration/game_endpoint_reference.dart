part of 'game_endpoint_smoke.dart';

extension _GameEndpointReference on _GameEndpointJourney {
  Future<void> verifyReferenceAndActiveReplay() async {
    final joined = await _createAndJoin();
    final endpoint = joined.endpoint;
    final matchId = joined.created.matchId;
    final document = await endpoint.exportMatchReference(ownerSession, matchId);
    final fields = _object(jsonDecode(document));
    expect(fields.keys.toSet(), {
      'format',
      'version',
      'matchId',
      'playerId',
      'mapId',
      'mapHash',
      'rulesetId',
      'rulesetHash',
      'behaviorFingerprint',
    });
    expect(fields['format'], 'aonw.online-reference');
    final inspected = await endpoint.inspectMatchReference(
      ownerSession,
      document,
    );
    expect(inspected.match.matchId, matchId);
    expect(inspected.playerId, 'player-1');
    expect(inspected.replayAvailable, isTrue);
    await _expectReplayError(
      endpoint.inspectMatchReference(guestSession, document),
      'incompatible_reference',
    );
    await _expectReplayError(
      endpoint.exportMatchReference(databaseSession, matchId),
      'auth_required',
    );
    for (final change in <Map<String, Object?>>[
      {'version': 2},
      {'mapHash': 'a' * 64},
      {'rulesetHash': 'b' * 64},
      {'behaviorFingerprint': 'different'},
      {'token': 'unexpected'},
    ]) {
      await _expectReplayError(
        endpoint.inspectMatchReference(
          ownerSession,
          jsonEncode({...fields, ...change}),
        ),
        'incompatible_reference',
      );
    }
    final boundary = joined.created.revision;
    final initial = await endpoint.replayFrame(
      ownerSession,
      matchId,
      0,
      throughRevision: boundary,
    );
    await _fortifyOwner(joined);
    final frozen = await endpoint.replayFrame(
      ownerSession,
      matchId,
      0,
      throughRevision: boundary,
    );
    expect(jsonDecode(frozen.frameJson), jsonDecode(initial.frameJson));
    final current = await endpoint.replayFrame(ownerSession, matchId, 1);
    expect(_object(jsonDecode(current.frameJson))['entryCount'], 1);
    await _expectReplayError(
      endpoint.replayFrame(ownerSession, matchId, 1, throughRevision: boundary),
      'invalid_replay_position',
    );
    await _expectReplayError(
      endpoint.replayFrame(
        ownerSession,
        matchId,
        0,
        throughRevision: boundary + 2,
      ),
      'invalid_replay_position',
    );
    final query = await endpoint.replayQuery(
      ownerSession,
      game.GamePlayerQueryRequest(
        matchId: matchId,
        queryJson: jsonEncode({
          'type': 'activityHistory',
          'expectedRevision': boundary,
          'beforeSequence': null,
          'category': null,
        }),
      ),
      0,
      throughRevision: boundary,
    );
    expect(
      _object(_object(jsonDecode(query.outcomeJson))['result'])['entries'],
      isEmpty,
    );
    final referenceAfterCommand = await endpoint.exportMatchReference(
      ownerSession,
      matchId,
    );
    expect(referenceAfterCommand, document);
    await endpoint.resignMatch(
      ownerSession,
      game.GameResignMatchRequest(
        matchId: matchId,
        clientCommandId: 'reference-finish',
        expectedRevision: boundary + 1,
      ),
    );
    final finished = await endpoint.inspectMatchReference(
      ownerSession,
      document,
    );
    expect(finished.match.state, 'finished');
    expect(finished.replayAvailable, isTrue);
  }
}

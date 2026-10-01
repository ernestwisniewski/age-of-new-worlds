part of 'game_endpoint_smoke.dart';

extension _GameEndpointBehaviorQueue on _GameEndpointJourney {
  Future<void> verifyLegacyBehaviorQueue() async {
    final endpoint = GameEndpoint();
    final request = _behaviorQuickplayRequest();
    final created = await endpoint.quickplay(ownerSession, request);
    final original = await _behaviorMatch(created.match.matchId);
    final currentFingerprint = original.replayBehaviorFingerprint;
    expect(currentFingerprint, isNotEmpty);
    final legacyKey = _legacyQuickplayKey(request, original);
    final publication = (await game.GameLobbyListing.db.findFirstRow(
      databaseSession,
      where: (table) => table.matchId.equals(original.id!),
    ))!;
    expect(publication.matchmakingKey, isNot(legacyKey));
    await game.GameLobbyListing.db.updateRow(
      databaseSession,
      publication.copyWith(matchmakingKey: legacyKey),
    );
    await _replaceBehavior(original.publicId, _historicalBehaviorFingerprint);
    final before = await _behaviorRows(original.publicId);

    final current = await endpoint.quickplay(guestSession, request);
    expect(current.match.matchId, isNot(original.publicId));
    final currentMatch = await _behaviorMatch(current.match.matchId);
    expect(currentMatch.replayBehaviorFingerprint, currentFingerprint);
    final selected = await endpoint.quickplay(ownerSession, request);
    expect(selected.match.matchId, currentMatch.publicId);
    expect(await game.GameMatch.db.count(databaseSession), 2);
    expect(await _behaviorRows(original.publicId), before);
  }
}

/// Exact historical queue tuple, before behavior identity was included.
String _legacyQuickplayKey(
  game.GameCreateMatchRequest request,
  game.GameMatch match,
) {
  final state = _object(jsonDecode(match.initialStateJson!));
  final identity = _object(state['matchIdentity']);
  final compatibleIdentity = {
    ...identity,
    'participants': [
      for (final participant in _list(identity['participants']).map(_object))
        {'id': participant['id'], 'kind': participant['kind']},
    ],
  };
  final compatibility = [
    match.mapHash,
    match.rulesetHash,
    jsonDecode(request.scenarioDocument),
    request.fogEnabled,
    compatibleIdentity,
  ];
  return sha256
      .convert(utf8.encode(jsonEncode(_legacyQueueDocument(compatibility))))
      .toString();
}

Object? _legacyQueueDocument(Object? value) => switch (value) {
  final Map<String, Object?> values => SplayTreeMap<String, Object?>.from({
    for (final entry in values.entries)
      entry.key: _legacyQueueDocument(entry.value),
  }),
  final List<Object?> values => [
    for (final item in values) _legacyQueueDocument(item),
  ],
  _ => value,
};

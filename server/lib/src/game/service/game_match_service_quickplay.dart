part of 'game_match_service.dart';

Future<GameLobbyView> _quickplay(
  GameMatchService service,
  Session session,
  GameCreateMatchRequest fallback,
) async {
  final user = _requireUser(session);
  final prepared = _prepareMatchCreation(
    service,
    user,
    fallback.copyWith(visibility: 'quickplay', name: ''),
  );
  final key = prepared.matchmakingKey!;
  final matchId = await session.db.transaction((transaction) async {
    // One compatibility queue is serialized across server instances. This also
    // covers the empty-queue case, for which there is no row to lock yet.
    await session.db.unsafeQuery(
      'SELECT pg_advisory_xact_lock(hashtext(@lockName))',
      transaction: transaction,
      parameters: QueryParameters.named({'lockName': 'aonw-quickplay:$key'}),
    );
    final existing = await _existingQuickplay(
      service,
      session,
      transaction,
      prepared,
    );
    final candidate =
        existing ??
        await _claimQuickplayCandidate(service, session, transaction, prepared);
    final match =
        candidate ?? await _persistCreatedMatch(session, transaction, prepared);
    await _readyQuickplayParticipant(session, transaction, match.matchId, user);
    return match.matchId;
  });
  return _lobby(session, matchId);
}

Future<GameMatchView?> _claimQuickplayCandidate(
  GameMatchService service,
  Session session,
  Transaction transaction,
  _PreparedCreation prepared,
) async {
  final now = DateTime.now().toUtc();
  final candidates = await GameLobbyListing.db.find(
    session,
    transaction: transaction,
    where: (table) =>
        table.visibility.equals('quickplay') &
        table.matchmakingKey.equals(prepared.matchmakingKey) &
        (table.availableUntil > now) &
        table.match.state.equals(_matchStateLobby),
    orderBy: (table) => table.id,
    limit: 64,
  );
  for (final publication in candidates) {
    final match = await GameMatch.db.findById(
      session,
      publication.matchId,
      transaction: transaction,
      lockMode: LockMode.forUpdate,
      lockBehavior: LockBehavior.wait,
    );
    if (match == null || match.state != _matchStateLobby) continue;
    final claims = await _matchParticipants(
      session,
      match.id!,
      transaction: transaction,
      lock: true,
    );
    final existing = claims.any(
      (claim) =>
          claim.userIdentifier == prepared.userIdentifier &&
          _isActiveParticipant(claim),
    );
    if (!existing && _availableLobbySeats(match, claims).isEmpty) continue;
    _requireCompatibleMatch(service, match);
    await _joinAvailableSeat(
      session,
      transaction,
      match,
      prepared.userIdentifier,
      preferredCountry: _quickplayCountry(prepared),
    );
    return _view(match);
  }
  return null;
}

Future<void> _readyQuickplayParticipant(
  Session session,
  Transaction transaction,
  String matchId,
  String user,
) async {
  final match = await _matchByPublicId(
    session,
    matchId,
    transaction: transaction,
    lock: true,
  );
  if (match.state != _matchStateLobby) return;
  final participant = await _participant(
    session,
    match.id!,
    user,
    transaction: transaction,
  );
  // The enclosing transaction validated an existing locked match before claim
  // or retry writes; a new match was created by this native host.
  await GameParticipant.db.updateRow(
    session,
    participant.copyWith(readyAt: DateTime.now().toUtc()),
    transaction: transaction,
  );
}

Future<GameMatchView?> _existingQuickplay(
  GameMatchService service,
  Session session,
  Transaction transaction,
  _PreparedCreation prepared,
) async {
  final publication = await GameLobbyListing.db.findFirstRow(
    session,
    transaction: transaction,
    where: (table) =>
        table.matchmakingKey.equals(prepared.matchmakingKey) &
        table.match.state.inSet({_matchStateLobby, _matchStateRunning}) &
        table.match.participants.any(
          (p) =>
              p.userIdentifier.equals(prepared.userIdentifier) &
              p.leftAt.equals(null) &
              p.resignedAt.equals(null) &
              p.kickedAt.equals(null),
        ),
    orderBy: (table) => table.id,
    orderDescending: true,
  );
  if (publication == null) return null;
  final match = await GameMatch.db.findById(
    session,
    publication.matchId,
    transaction: transaction,
    lockMode: LockMode.forUpdate,
    lockBehavior: LockBehavior.wait,
  );
  if (match == null ||
      !{_matchStateLobby, _matchStateRunning}.contains(match.state)) {
    return null;
  }
  final participant = await _participantForUser(
    session,
    match.id!,
    prepared.userIdentifier,
    transaction: transaction,
    lock: true,
  );
  if (participant == null || !_isActiveParticipant(participant)) return null;
  _requireCompatibleMatch(service, match);
  if (match.state == _matchStateLobby &&
      participant.playerId == match.hostPlayerId) {
    await GameLobbyListing.db.updateRow(
      session,
      publication.copyWith(
        availableUntil: DateTime.now().toUtc().add(const Duration(minutes: 1)),
      ),
      transaction: transaction,
    );
  }
  return _view(match);
}

String _quickplayCountry(_PreparedCreation prepared) {
  final identity = _object(prepared.state['matchIdentity'], r'$.matchIdentity');
  final participants = _list(identity['participants'], r'$.participants');
  return _string(
    participants
        .map((p) => _object(p, r'$.participant'))
        .singleWhere((p) => p['id'] == prepared.creatorPlayerId)['country'],
    r'$.country',
  );
}

String _quickplayKey(
  GameCreateMatchRequest request,
  PreparedGameContent content,
  Map<String, Object?> state, {
  required String behaviorFingerprint,
}) {
  final identity = _object(state['matchIdentity'], r'$.matchIdentity');
  final participants = _list(
    identity['participants'],
    r'$.participants',
  ).map((p) => _object(p, r'$.participant')).toList(growable: false);
  if (participants.any((p) => p['kind'] != 'human')) {
    throw _error(
      'quickplay_humans_required',
      'Quickplay requires human participant seats.',
    );
  }
  final compatibleIdentity = {
    ...identity,
    'participants': [
      for (final p in participants) {'id': p['id'], 'kind': p['kind']},
    ],
  };
  final compatibility = [
    content.mapHash,
    content.rulesetHash,
    jsonDecode(request.scenarioDocument),
    request.fogEnabled,
    compatibleIdentity,
    behaviorFingerprint,
  ];
  return sha256
      .convert(utf8.encode(jsonEncode(_orderedQueueDocument(compatibility))))
      .toString();
}

Object? _orderedQueueDocument(Object? value) => switch (value) {
  final Map<String, Object?> values => SplayTreeMap<String, Object?>.from({
    for (final entry in values.entries)
      entry.key: _orderedQueueDocument(entry.value),
  }),
  final List<Object?> values => [
    for (final item in values) _orderedQueueDocument(item),
  ],
  _ => value,
};

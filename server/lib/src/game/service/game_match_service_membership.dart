part of 'game_match_service.dart';

Future<GameResync> _joinMatch(
  GameMatchService service,
  Session session,
  GameJoinMatchRequest request,
) {
  final claim = _ParticipantClaim(
    userIdentifier: _requireUser(session),
    matchId: _identifier(request.matchId, 'matchId'),
    playerId: _identifier(request.playerId, 'playerId'),
    inviteCode: request.inviteCode,
  );
  return session.db.transaction(
    (transaction) =>
        _joinTransaction(session, transaction, claim, service: service),
  );
}

Future<GameResync> _joinTransaction(
  Session session,
  Transaction transaction,
  _ParticipantClaim claim, {
  GameMatchService? service,
}) async {
  final match = await _matchByPublicId(
    session,
    claim.matchId,
    transaction: transaction,
    lock: true,
  );
  final existingUser = await _participantForUser(
    session,
    match.id!,
    claim.userIdentifier,
    transaction: transaction,
    lock: true,
  );
  _assertUserCanClaim(existingUser, claim.playerId);
  await _requireAdmission(
    session,
    transaction,
    match,
    existingUser,
    claim.inviteCode,
  );
  if (match.state != _matchStateLobby &&
      (existingUser == null || !_isActiveParticipant(existingUser))) {
    throw _error(
      'match_already_started',
      'New participant seats cannot be claimed after the match starts.',
    );
  }
  _requireHumanSeat(match, claim.playerId);
  final snapshot = await _snapshot(
    session,
    match.id!,
    claim.playerId,
    transaction: transaction,
    lock: true,
  );
  final existingPlayer = await _participantForPlayer(
    session,
    match.id!,
    claim.playerId,
    transaction: transaction,
    lock: true,
  );
  await _claimParticipant(
    session,
    transaction,
    match.id!,
    claim,
    existingPlayer,
  );
  return _resyncView(service, match, claim.playerId, snapshot);
}

void _assertUserCanClaim(GameParticipant? existing, String playerId) {
  if (existing != null && existing.playerId != playerId) {
    throw _error(
      'already_joined',
      'The authenticated account already owns another participant.',
    );
  }
}

Future<void> _claimParticipant(
  Session session,
  Transaction transaction,
  int matchId,
  _ParticipantClaim claim,
  GameParticipant? existing,
) async {
  if (existing == null) {
    await _insertParticipant(session, transaction, matchId, claim);
    return;
  }
  if (_isActiveParticipant(existing) &&
      existing.userIdentifier != claim.userIdentifier) {
    throw _error(
      'participant_claimed',
      'This match participant already belongs to another account.',
    );
  }
  if (existing.userIdentifier == claim.userIdentifier &&
      _isActiveParticipant(existing)) {
    return;
  }
  await GameParticipant.db.updateRow(
    session,
    existing.copyWith(
      userIdentifier: claim.userIdentifier,
      joinedAt: DateTime.now().toUtc(),
      readyAt: null,
      leftAt: null,
      resignedAt: null,
      kickedAt: null,
      kickReason: null,
    ),
    transaction: transaction,
  );
}

Future<void> _insertParticipant(
  Session session,
  Transaction transaction,
  int matchId,
  _ParticipantClaim claim,
) => GameParticipant.db.insertRow(
  session,
  GameParticipant(
    matchId: matchId,
    userIdentifier: claim.userIdentifier,
    playerId: claim.playerId,
    joinedAt: DateTime.now().toUtc(),
    readyAt: null,
    leftAt: null,
    resignedAt: null,
    kickedAt: null,
    kickReason: null,
  ),
  transaction: transaction,
);

Future<List<GameMatchView>> _listMatches(Session session) async {
  final participants = await GameParticipant.db.find(
    session,
    where: (table) => table.userIdentifier.equals(_requireUser(session)),
    limit: 100,
    orderBy: (table) => table.joinedAt,
    orderDescending: true,
  );
  final matches = <GameMatchView>[];
  for (final participant in participants.where(_isActiveParticipant)) {
    final match = await GameMatch.db.findById(session, participant.matchId);
    if (match != null) matches.add(_view(match));
  }
  return matches;
}

Future<GameResync> _resync(
  GameMatchService service,
  Session session,
  String rawMatchId,
) async {
  final userIdentifier = _requireUser(session);
  final match = await _matchByPublicId(
    session,
    _identifier(rawMatchId, 'matchId'),
  );
  final participant = await _participant(session, match.id!, userIdentifier);
  final snapshot = await _snapshot(session, match.id!, participant.playerId);
  return _resyncView(service, match, participant.playerId, snapshot);
}

GameResync _resyncView(
  GameMatchService? service,
  GameMatch match,
  String playerId,
  GameRecipientSnapshot snapshot,
) => GameResync(
  matchId: match.publicId,
  playerId: playerId,
  eventOffset: snapshot.eventOffset,
  snapshotJson: _translateNative(
    () => storedSnapshotForClient(
      snapshot.snapshotJson,
      projectRecipient: () =>
          service == null || match.eventOffset != snapshot.eventOffset
          ? null
          : _reprojectStoredRecipient(service, match, playerId),
    ),
  ),
);

final class _ParticipantClaim {
  const _ParticipantClaim({
    required this.userIdentifier,
    required this.matchId,
    required this.playerId,
    this.inviteCode,
  });

  final String userIdentifier;
  final String matchId;
  final String playerId;
  final String? inviteCode;
}

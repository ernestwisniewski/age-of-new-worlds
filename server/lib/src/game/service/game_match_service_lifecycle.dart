part of 'game_match_service.dart';

Future<GameLobbyView> _lobby(Session session, String rawMatchId) async {
  final userIdentifier = _requireUser(session);
  final match = await _matchByPublicId(
    session,
    _identifier(rawMatchId, 'matchId'),
  );
  final participant = await _participant(session, match.id!, userIdentifier);
  final participants = await _matchParticipants(session, match.id!);
  final connected = await _connectedLobbyParticipants(session, match.id!);
  return _publishedLobbyView(
    session,
    match,
    participant,
    participants,
    connected,
  );
}

Future<GameLobbyView> _setReady(
  Session session,
  String rawMatchId,
  bool ready,
) {
  final userIdentifier = _requireUser(session);
  final matchId = _identifier(rawMatchId, 'matchId');
  return session.db.transaction((transaction) async {
    final match = await _matchByPublicId(
      session,
      matchId,
      transaction: transaction,
      lock: true,
    );
    _requireLobby(match);
    final participant = await _participant(
      session,
      match.id!,
      userIdentifier,
      transaction: transaction,
    );
    final now = DateTime.now().toUtc();
    final updated = await GameParticipant.db.updateRow(
      session,
      participant.copyWith(readyAt: ready ? now : null),
      transaction: transaction,
    );
    final participants = await _matchParticipants(
      session,
      match.id!,
      transaction: transaction,
      lock: true,
    );
    final connected = await _connectedLobbyParticipants(
      session,
      match.id!,
      transaction: transaction,
    );
    return _publishedLobbyView(
      session,
      match,
      updated,
      participants,
      connected,
      transaction: transaction,
    );
  });
}

Future<GameLobbyView> _startMatch(
  GameMatchService service,
  Session session,
  String rawMatchId,
) {
  final userIdentifier = _requireUser(session);
  final matchId = _identifier(rawMatchId, 'matchId');
  return session.db.transaction((transaction) async {
    final match = await _matchByPublicId(
      session,
      matchId,
      transaction: transaction,
      lock: true,
    );
    _requireLobby(match);
    final caller = await _participant(
      session,
      match.id!,
      userIdentifier,
      transaction: transaction,
    );
    if (caller.playerId != match.hostPlayerId) {
      throw _error('host_required', 'Only the lobby host can start the match.');
    }
    final participants = await _matchParticipants(
      session,
      match.id!,
      transaction: transaction,
      lock: true,
    );
    final connected = await _connectedLobbyParticipants(
      session,
      match.id!,
      transaction: transaction,
    );
    final lobby = _lobbyView(match, caller, participants, connected);
    if (!lobby.canStart) {
      throw _error(
        'lobby_not_ready',
        'Every human participant must be connected and ready.',
      );
    }
    final now = DateTime.now().toUtc();
    final started = await _activateLobby(
      service,
      session,
      transaction,
      match,
      now,
    );
    return _publishedLobbyView(
      session,
      started,
      caller,
      participants,
      connected,
      transaction: transaction,
    );
  });
}

Future<GameMatch> _activateLobby(
  GameMatchService service,
  Session session,
  Transaction transaction,
  GameMatch match,
  DateTime now,
) {
  _requireCompatibleMatch(service, match);
  return GameMatch.db.updateRow(
    session,
    match.copyWith(
      state: _matchStateRunning,
      startedAt: now,
      turnDeadlineAt: now.add(gameTurnTimeoutDuration),
      updatedAt: now,
    ),
    transaction: transaction,
  );
}

Future<GameMatchView> _leaveLobby(Session session, String rawMatchId) {
  final userIdentifier = _requireUser(session);
  final matchId = _identifier(rawMatchId, 'matchId');
  return session.db.transaction((transaction) async {
    final match = await _matchByPublicId(
      session,
      matchId,
      transaction: transaction,
      lock: true,
    );
    _requireLobby(match);
    final participant = await _participant(
      session,
      match.id!,
      userIdentifier,
      transaction: transaction,
    );
    final now = DateTime.now().toUtc();
    await GameParticipant.db.updateRow(
      session,
      participant.copyWith(readyAt: null, leftAt: now),
      transaction: transaction,
    );
    final claims = await _matchParticipants(
      session,
      match.id!,
      transaction: transaction,
      lock: true,
    );
    final active = claims.where(_isActiveParticipant).toList()
      ..sort(_compareParticipantJoinOrder);
    final updated = await GameMatch.db.updateRow(
      session,
      _matchAfterLobbyLeave(match, participant, active, now),
      transaction: transaction,
    );
    return _view(updated);
  });
}

GameMatch _matchAfterLobbyLeave(
  GameMatch match,
  GameParticipant leaving,
  List<GameParticipant> active,
  DateTime now,
) {
  if (active.isEmpty) {
    return match.copyWith(
      state: _matchStateAbandoned,
      hostPlayerId: null,
      endedAt: now,
      updatedAt: now,
    );
  }
  return match.copyWith(
    hostPlayerId: leaving.playerId == match.hostPlayerId
        ? active.first.playerId
        : match.hostPlayerId,
    updatedAt: now,
  );
}

int _compareParticipantJoinOrder(GameParticipant left, GameParticipant right) {
  final joined = left.joinedAt.compareTo(right.joinedAt);
  return joined == 0 ? left.playerId.compareTo(right.playerId) : joined;
}

Future<List<GameParticipant>> _matchParticipants(
  Session session,
  int matchId, {
  Transaction? transaction,
  bool lock = false,
}) => GameParticipant.db.find(
  session,
  where: (table) => table.matchId.equals(matchId),
  transaction: transaction,
  lockMode: lock ? LockMode.forUpdate : null,
  lockBehavior: lock ? LockBehavior.wait : null,
);

void _requireLobby(GameMatch match) {
  if (match.state != _matchStateLobby) {
    throw _error(
      'match_already_started',
      'The match is no longer accepting lobby changes.',
    );
  }
}

GameLobbyView _lobbyView(
  GameMatch match,
  GameParticipant caller,
  List<GameParticipant> claims,
  Set<_ConnectedLobbyParticipant> connected,
) {
  final hostPlayerId = match.hostPlayerId;
  if (hostPlayerId == null) {
    throw StateError('Lobby host identity is unavailable.');
  }
  final canonical = _canonicalParticipants(match);
  final claimsByPlayer = {
    for (final claim in claims.where(_isActiveParticipant))
      claim.playerId: claim,
  };
  final participants = [
    for (final (index, value) in canonical.indexed)
      _lobbyParticipantView(
        value,
        index,
        claimsByPlayer,
        hostPlayerId,
        caller,
        connected,
      ),
  ];
  final everyHumanReady = participants
      .where((p) => p.kind == 'human')
      .every((p) => p.isConnected && p.isReady);
  return GameLobbyView(
    match: _view(match),
    participants: participants,
    canStart:
        match.state == _matchStateLobby &&
        caller.playerId == hostPlayerId &&
        everyHumanReady,
  );
}

GameLobbyParticipantView _lobbyParticipantView(
  Object? value,
  int index,
  Map<String, GameParticipant> claimsByPlayer,
  String hostPlayerId,
  GameParticipant caller,
  Set<_ConnectedLobbyParticipant> connected,
) {
  final participant = _object(
    value,
    r'$.state.matchIdentity.participants'
    '[$index]',
  );
  final playerId = _identifier(
    _string(participant['id'], r'$.participant.id'),
    'playerId',
  );
  final kind = _string(participant['kind'], r'$.participant.kind');
  final claim = claimsByPlayer[playerId];
  final human = kind == 'human';
  final ready = !human || claim?.readyAt != null;
  final isConnected =
      claim != null &&
      connected.contains((claim.id!, claim.userIdentifier, claim.joinedAt));
  return GameLobbyParticipantView(
    playerId: playerId,
    name: _string(participant['name'], r'$.participant.name'),
    kind: kind,
    country: _string(participant['country'], r'$.participant.country'),
    colorValue: _nonNegativeInt(
      participant['colorValue'],
      r'$.participant.colorValue',
    ),
    isHost: playerId == hostPlayerId,
    isClaimed: claim != null,
    isConnected: isConnected,
    isReady: ready,
    isCurrentUser: claim?.userIdentifier == caller.userIdentifier,
  );
}

void _requireHumanSeat(GameMatch match, String playerId) {
  _requireHumanParticipant(_canonicalParticipants(match), playerId);
}

void _requireHumanParticipantState(
  Map<String, Object?> state,
  String playerId,
) {
  final identity = _object(state['matchIdentity'], r'$.state.matchIdentity');
  _requireHumanParticipant(
    _list(identity['participants'], r'$.state.matchIdentity.participants'),
    playerId,
  );
}

void _requireHumanParticipant(List<Object?> participants, String playerId) {
  final participant = participants
      .map((value) => _object(value, r'$.state.matchIdentity.participant'))
      .where((value) => _string(value['id'], r'$.participant.id') == playerId)
      .firstOrNull;
  if (participant == null) {
    throw _error('participant_not_found', 'Match participant was not found.');
  }
  if (_string(participant['kind'], r'$.participant.kind') != 'human') {
    throw _error(
      'participant_not_claimable',
      'Computer-controlled participant seats cannot be claimed.',
    );
  }
}

List<Object?> _canonicalParticipants(GameMatch match) {
  final state = _persistedState(match);
  final identity = _object(state['matchIdentity'], r'$.state.matchIdentity');
  return _list(identity['participants'], r'$.state.matchIdentity.participants');
}

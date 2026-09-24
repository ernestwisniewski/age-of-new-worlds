part of 'game_match_service.dart';

Future<GameReplayFrame> _replayFrame(
  GameMatchService service,
  Session session,
  String rawMatchId,
  int position,
  int? throughRevision,
  Transaction transaction,
) async {
  final access = await _replayAccess(
    session,
    rawMatchId,
    position,
    throughRevision,
    transaction,
  );
  final result = await _readReplay(service, session, access, position);
  return GameReplayFrame(
    matchId: access.match.publicId,
    playerId: access.playerId,
    frameJson: jsonEncode({
      'type': 'replayFrame',
      'position': position,
      'entryCount': access.entryCount,
      'recipientPlayerId': access.playerId,
      'snapshot': result['snapshot'],
      'command': result['command'],
    }),
  );
}

Future<GamePlayerQueryOutcome> _replayQuery(
  GameMatchService service,
  Session session,
  GamePlayerQueryRequest request,
  int position,
  int? throughRevision,
  Transaction transaction,
) async {
  final access = await _replayAccess(
    session,
    request.matchId,
    position,
    throughRevision,
    transaction,
  );
  _document(
    request.queryJson,
    'queryJson',
    maximumBytes: _maximumQueryDocumentBytes,
  );
  final query = _translateNative(
    () => decodeGameObjectDocument(request.queryJson, 'query'),
  );
  final result = await _readReplay(service, session, access, position);
  final match = access.match;
  final content = _translateNative(
    () => service._native.prepareContent(
      mapDocument: match.mapDocument!,
      rulesetId: match.rulesetId,
      expectedMapHash: match.mapHash,
      expectedRulesetHash: match.rulesetHash,
    ),
  );
  final outcome = _translateNative(
    () => service._native.queryPlayer(
      content: content,
      authenticatedActorPlayerId: access.playerId,
      query: query,
      canonicalState: _object(result['state'], 'replay.state'),
      activityHistory: _isActivityQuery(query)
          ? _replayActivityHistory(result, access.playerId)
          : null,
    ),
  );
  _validateQueryOutcome(outcome);
  return GamePlayerQueryOutcome(
    matchId: match.publicId,
    outcomeJson: jsonEncode(outcome),
  );
}

Future<_ReplayAccess> _replayAccess(
  Session session,
  String rawMatchId,
  int position,
  int? throughRevision,
  Transaction transaction,
) async {
  final user = _requireUser(session);
  final match = await _matchByPublicId(
    session,
    _identifier(rawMatchId, 'matchId'),
    transaction: transaction,
  );
  final participant = await _participantForUser(
    session,
    match.id!,
    user,
    transaction: transaction,
  );
  if (participant == null || participant.leftAt != null) {
    throw _error('not_participant', 'The account is not a match participant.');
  }
  if (match.state != _matchStateFinished && match.state != _matchStateRunning) {
    throw _error('replay_unavailable', 'Only started matches can be replayed.');
  }
  if (!_hasReplayCheckpoint(match)) {
    throw _error('replay_unavailable', 'This match has no replay checkpoint.');
  }
  final end = _replayBoundary(match, throughRevision, position);
  return _ReplayAccess(
    match,
    participant.playerId,
    end - match.initialRevision!,
    end,
    transaction,
  );
}

int _replayBoundary(GameMatch match, int? throughRevision, int position) {
  final end = throughRevision ?? match.revision;
  final count = end - match.initialRevision!;
  if (end > match.revision || count < 0 || position < 0 || position > count) {
    throw _error('invalid_replay_position', 'The replay boundary is invalid.');
  }
  return end;
}

Future<Map<String, Object?>> _readReplay(
  GameMatchService service,
  Session session,
  _ReplayAccess access,
  int position,
) async {
  final match = access.match;
  final content = _translateNative(
    () => service._native.prepareContent(
      mapDocument: match.mapDocument!,
      rulesetId: match.rulesetId,
      expectedMapHash: match.mapHash,
      expectedRulesetHash: match.rulesetHash,
    ),
  );
  var result = _translateNative(
    () => service._native.replayBatch(
      content: content,
      behaviorFingerprint: match.replayBehaviorFingerprint!,
      initialState: decodeGameObjectDocument(
        match.initialStateJson!,
        'initialState',
      ),
      initialStateDigest: match.initialStateDigest!,
      initialEventOffset: 0,
      recipientPlayerId: access.playerId,
      steps: const [],
      activityHistories: const [],
    ),
  );
  if (_replayRevision(result) != match.initialRevision) {
    throw _error('replay_mismatch');
  }
  Map<String, Object?>? selected = position == 0 ? result : null;
  var current = 0;
  while (current < access.entryCount) {
    final remainingToTarget = position > current ? position - current : 256;
    final limit = remainingToTarget < 256 ? remainingToTarget : 256;
    final rows = await GameReplayEntry.db.find(
      session,
      where: (table) =>
          table.matchId.equals(match.id!) &
          (table.revision > _replayRevision(result)) &
          (table.revision <= access.throughRevision),
      orderBy: (table) => table.revision,
      limit: limit,
      transaction: access.transaction,
    );
    if (rows.isEmpty) throw _error('replay_mismatch');
    result = _translateNative(
      () => service._native.replayBatch(
        content: content,
        behaviorFingerprint: match.replayBehaviorFingerprint!,
        initialState: _object(result['state'], 'replay.state'),
        initialStateDigest: _string(
          _object(result['stamp'], 'stamp')['stateDigest'],
          'digest',
        ),
        initialEventOffset: _nonNegativeInt(
          result['finalEventOffset'],
          'offset',
        ),
        recipientPlayerId: access.playerId,
        steps: rows.map(_replayStep).toList(growable: false),
        activityHistories:
            _list(result['activityHistories'], 'replay.activityHistories')
                .map((value) => _object(value, 'replay.activityHistory'))
                .toList(growable: false),
      ),
    );
    current += rows.length;
    if (current == position) selected = result;
  }
  await _verifyReplayEnd(session, access, result, current);
  if (access.throughRevision == match.revision) {
    _translateNative(
      () => service._native.replayBatch(
        content: content,
        behaviorFingerprint: match.replayBehaviorFingerprint!,
        initialState: decodeGameObjectDocument(
          match.canonicalStateJson!,
          'finalState',
        ),
        initialStateDigest: _string(
          _object(result['stamp'], 'stamp')['stateDigest'],
          'digest',
        ),
        initialEventOffset: match.eventOffset,
        recipientPlayerId: access.playerId,
        steps: const [],
        activityHistories: const [],
      ),
    );
  }
  return selected ?? (throw _error('replay_mismatch'));
}

Map<String, Object?> _replayStep(GameReplayEntry entry) {
  if ((entry.commandKind == 'player' && entry.actorPlayerId == null) ||
      (entry.commandKind == 'system' && entry.actorPlayerId != null) ||
      !{'player', 'system'}.contains(entry.commandKind)) {
    throw _error('replay_mismatch');
  }
  return {
    'record': {
      'kind': entry.commandKind,
      if (entry.commandKind == 'player') 'actorPlayerId': entry.actorPlayerId,
      'command': decodeGameObjectDocument(entry.commandJson, 'replay.command'),
    },
    'revision': entry.revision,
    'stateDigest': entry.stateDigest,
    'initialEventOffset': entry.initialEventOffset,
    'finalEventOffset': entry.finalEventOffset,
  };
}

Future<void> _verifyReplayEnd(
  Session session,
  _ReplayAccess access,
  Map<String, Object?> result,
  int count,
) async {
  final match = access.match;
  final rows = await GameReplayEntry.db.count(
    session,
    where: (table) =>
        table.matchId.equals(match.id!) &
        (table.revision <= access.throughRevision),
    transaction: access.transaction,
  );
  if (count != access.entryCount ||
      rows != count ||
      _replayRevision(result) != access.throughRevision) {
    throw _error('replay_mismatch');
  }
  if (access.throughRevision != match.revision) return;
  final finalSnapshot = await _snapshot(
    session,
    match.id!,
    access.playerId,
    transaction: access.transaction,
  );
  final snapshot = decodeGameObjectDocument(
    finalSnapshot.snapshotJson,
    'snapshot',
  );
  final stamp = _object(result['stamp'], 'stamp');
  final expected = _object(snapshot['stamp'], 'snapshot.stamp');
  if (result['finalEventOffset'] != match.eventOffset ||
      stamp['stateDigest'] != expected['stateDigest']) {
    throw _error('replay_mismatch');
  }
}

int _replayRevision(Map<String, Object?> result) =>
    _nonNegativeInt(_object(result['stamp'], 'stamp')['revision'], 'revision');

final class _ReplayAccess {
  const _ReplayAccess(
    this.match,
    this.playerId,
    this.entryCount,
    this.throughRevision,
    this.transaction,
  );
  final GameMatch match;
  final String playerId;
  final int entryCount;
  final int throughRevision;
  final Transaction transaction;
}

bool _hasReplayCheckpoint(GameMatch match) =>
    match.initialStateJson != null &&
    match.initialStateDigest != null &&
    match.initialRevision != null &&
    match.replayBehaviorFingerprint != null &&
    match.mapDocument != null &&
    match.canonicalStateJson != null;

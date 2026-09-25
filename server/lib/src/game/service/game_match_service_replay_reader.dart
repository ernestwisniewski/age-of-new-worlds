part of 'game_match_service.dart';

const _replayCheckpointStride = 128;

Future<Map<String, Object?>> _readReplay(
  GameMatchService service,
  Session session,
  _ReplayAccess access,
  int position,
) async {
  final proof = await _replayProof(
    session,
    access,
    service._native.buildIdentity,
  );
  final content = _replayContent(service, access.match);
  final cached = service._replayCache.nearest(proof, position);
  if (cached != null) {
    final result = await _advanceReplay(
      service,
      session,
      access,
      content,
      cached.result,
      position,
      proof,
      service._replayCache,
    );
    return result;
  }
  final staged = ReplayCheckpointCache();
  var result = _initialReplay(service, access, content);
  staged.store(proof, 0, result);
  result = await _advanceReplay(
    service,
    session,
    access,
    content,
    result,
    position,
    proof,
    staged,
  );
  final selected = result;
  result = await _advanceReplay(
    service,
    session,
    access,
    content,
    result,
    access.entryCount,
    proof,
    staged,
  );
  await _verifyReplayEnd(session, access, result, access.entryCount);
  _verifyReplayCanonicalHead(service, access, content, result);
  service._replayCache.mergeVerified(staged);
  return selected;
}

PreparedGameContent _replayContent(GameMatchService service, GameMatch match) =>
    _translateNative(
      () => service._native.prepareContent(
        mapDocument: match.mapDocument!,
        rulesetId: match.rulesetId,
        expectedMapHash: match.mapHash,
        expectedRulesetHash: match.rulesetHash,
      ),
    );

Map<String, Object?> _initialReplay(
  GameMatchService service,
  _ReplayAccess access,
  PreparedGameContent content,
) {
  final match = access.match;
  final result = _translateNative(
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
  return result;
}

Future<Map<String, Object?>> _advanceReplay(
  GameMatchService service,
  Session session,
  _ReplayAccess access,
  PreparedGameContent content,
  Map<String, Object?> initial,
  int target,
  String proof,
  ReplayCheckpointCache checkpoints,
) async {
  var result = initial;
  var current = _replayRevision(result) - access.match.initialRevision!;
  while (current < target) {
    final nextCheckpoint =
        ((current ~/ _replayCheckpointStride) + 1) * _replayCheckpointStride;
    final end = nextCheckpoint < target ? nextCheckpoint : target;
    final rows = await GameReplayEntry.db.find(
      session,
      where: (table) =>
          table.matchId.equals(access.match.id!) &
          (table.revision > _replayRevision(result)) &
          (table.revision <= access.match.initialRevision! + end),
      orderBy: (table) => table.revision,
      limit: end - current,
      transaction: access.transaction,
    );
    if (rows.length != end - current) throw _error('replay_mismatch');
    result = _continueReplay(service, access, content, result, rows);
    current = end;
    checkpoints.store(proof, current, result);
  }
  return result;
}

Map<String, Object?> _continueReplay(
  GameMatchService service,
  _ReplayAccess access,
  PreparedGameContent content,
  Map<String, Object?> result,
  List<GameReplayEntry> rows,
) => _translateNative(
  () => service._native.replayBatch(
    content: content,
    behaviorFingerprint: access.match.replayBehaviorFingerprint!,
    initialState: _object(result['state'], 'replay.state'),
    initialStateDigest: _string(
      _object(result['stamp'], 'stamp')['stateDigest'],
      'digest',
    ),
    initialEventOffset: _nonNegativeInt(result['finalEventOffset'], 'offset'),
    recipientPlayerId: access.playerId,
    steps: rows.map(_replayStep).toList(growable: false),
    activityHistories:
        _list(result['activityHistories'], 'replay.activityHistories')
            .map((value) => _object(value, 'replay.activityHistory'))
            .toList(growable: false),
  ),
);

void _verifyReplayCanonicalHead(
  GameMatchService service,
  _ReplayAccess access,
  PreparedGameContent content,
  Map<String, Object?> result,
) {
  final match = access.match;
  if (access.throughRevision != match.revision) return;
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

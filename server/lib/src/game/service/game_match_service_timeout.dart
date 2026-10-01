part of 'game_match_service.dart';

Future<bool> _finalizeTimedOutTurn(
  GameMatchService service,
  Session session, {
  required String matchId,
  required DateTime now,
}) => session.db.transaction(
  (transaction) => _finalizeTimedOutTurnTransaction(
    service,
    session,
    transaction,
    matchId: _identifier(matchId, 'matchId'),
    now: now.toUtc(),
  ),
);

Future<bool> _finalizeTimedOutTurnTransaction(
  GameMatchService service,
  Session session,
  Transaction transaction, {
  required String matchId,
  required DateTime now,
}) async {
  final match = await _matchByPublicId(
    session,
    matchId,
    transaction: transaction,
    lock: true,
  );
  final deadline = match.turnDeadlineAt;
  if (match.state != _matchStateRunning ||
      deadline == null ||
      deadline.toUtc().isAfter(now)) {
    return false;
  }
  final content = _translateNative(
    () => service._native.prepareContent(
      mapDocument: match.mapDocument!,
      rulesetId: match.rulesetId,
      expectedMapHash: match.mapHash,
      expectedRulesetHash: match.rulesetHash,
    ),
  );
  final command = _translateNative(
    () => service._native.prepareTurnTimeout(
      content: content,
      behaviorFingerprint: match.replayBehaviorFingerprint,
      canonicalState: _persistedState(match),
      expectedRevision: match.revision,
      nextTurnStartedAt: now,
    ),
  );
  if (command == null) {
    throw StateError('An expired turn has no participants left to finalize.');
  }
  final participant = await _timeoutOutcomeRecipient(
    session,
    transaction,
    match.id!,
  );
  final context = _CommandContext(
    match: match,
    participant: participant,
    duplicate: null,
    activityHistories: await _loadActivityHistories(
      session,
      transaction,
      match.id!,
    ),
  );
  final applied = _executeSystemCommand(service, context, command);
  if (applied.rejection != null) {
    throw StateError('The canonical engine rejected an expired turn scope.');
  }
  await _persistSystemTurn(session, transaction, context, applied, command);
  return true;
}

Future<GameParticipant> _timeoutOutcomeRecipient(
  Session session,
  Transaction transaction,
  int matchId,
) async {
  final participants = await _matchParticipants(
    session,
    matchId,
    transaction: transaction,
    lock: true,
  );
  final active = participants.where(_isActiveParticipant).toList()
    ..sort(_compareParticipantJoinOrder);
  if (active.isEmpty) {
    throw StateError('An expired match has no active recipient.');
  }
  return active.first;
}

Future<void> _persistSystemTurn(
  Session session,
  Transaction transaction,
  _CommandContext context,
  _AppliedTurn applied,
  Map<String, Object?> command,
) async {
  await _updateMatch(session, transaction, context.match, applied);
  await _persistReplayEntry(
    session,
    transaction,
    context.match,
    applied,
    actorPlayerId: null,
    command: command,
  );
  await _insertEvents(session, transaction, context.match.id!, applied);
  await _persistRecipientSnapshots(
    session,
    context.match.id!,
    applied.finalOffset,
    applied.recipients,
    applied.now,
    transaction,
  );
}

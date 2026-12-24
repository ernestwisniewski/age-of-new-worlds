part of 'game_match_service.dart';

Future<GameCommandLedger> _insertLedger(
  Session session,
  Transaction transaction,
  _CommandContext context,
  _CommandInput input,
  _AppliedTurn applied,
) => GameCommandLedger.db.insertRow(
  session,
  GameCommandLedger(
    matchId: context.match.id!,
    playerId: context.participant.playerId,
    clientCommandId: input.clientCommandId,
    expectedRevision: input.expectedRevision,
    initialEventOffset: applied.initialOffset,
    finalEventOffset: applied.finalOffset,
    requestJson: jsonEncode(input.command),
    recipientOutcomeJson: applied.safeOutcomeJson,
    createdAt: applied.now,
  ),
  transaction: transaction,
);

Future<GameCommandLedger?> _commandLedger(
  Session session,
  Transaction transaction,
  int matchId,
  String playerId,
  String clientCommandId,
) => GameCommandLedger.db.findFirstRow(
  session,
  where: (table) =>
      (table.matchId.equals(matchId)) &
      (table.playerId.equals(playerId)) &
      (table.clientCommandId.equals(clientCommandId)),
  transaction: transaction,
);

GameCommandOutcome _retryOutcome(
  _CommandInput input,
  GameCommandLedger ledger,
) {
  final request = ledger.requestJson;
  if (request == null ||
      ledger.expectedRevision != input.expectedRevision ||
      !_sameCommandValue(jsonDecode(request), input.command)) {
    throw _error(
      'command_id_conflict',
      'The command ID does not match the stored request.',
    );
  }
  return _ledgerOutcome(input.matchId, ledger, duplicate: true);
}

// Compare decoded JSON so key order is irrelevant, but array order and the
// distinction between integer and floating-point fields survive a retry.
bool _sameCommandValue(Object? saved, Object? submitted) {
  if (saved is Map<String, Object?>) {
    return submitted is Map<String, Object?> &&
        saved.length == submitted.length &&
        saved.keys.every(
          (key) =>
              submitted.containsKey(key) &&
              _sameCommandValue(saved[key], submitted[key]),
        );
  }
  if (saved is List<Object?>) {
    if (submitted is! List<Object?> || saved.length != submitted.length) {
      return false;
    }
    for (var index = 0; index < saved.length; index++) {
      if (!_sameCommandValue(saved[index], submitted[index])) return false;
    }
    return true;
  }
  return saved.runtimeType == submitted.runtimeType && saved == submitted;
}

GameCommandOutcome _ledgerOutcome(
  String matchId,
  GameCommandLedger ledger, {
  required bool duplicate,
}) => GameCommandOutcome(
  matchId: matchId,
  clientCommandId: ledger.clientCommandId,
  initialEventOffset: ledger.initialEventOffset,
  finalEventOffset: ledger.finalEventOffset,
  duplicate: duplicate,
  outcomeJson: duplicate
      ? _translateNative(
          () => storedOutcomeForClient(
            ledger.recipientOutcomeJson,
            ledger.playerId,
          ),
        )
      : ledger.recipientOutcomeJson,
);

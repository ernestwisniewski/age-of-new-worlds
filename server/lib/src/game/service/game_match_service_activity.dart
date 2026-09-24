part of 'game_match_service.dart';

/// Reads only server-owned auxiliary state while the enclosing match is locked.
Future<List<Map<String, Object?>>> _loadActivityHistories(
  Session session,
  Transaction transaction,
  int matchId,
) async {
  final rows = await GameRecipientSnapshot.db.find(
    session,
    where: (table) => table.matchId.equals(matchId),
    transaction: transaction,
  );
  final histories = <Map<String, Object?>>[];
  for (final row in rows) {
    final document = row.activityHistoryJson;
    if (document != null) {
      histories.add(decodeGameObjectDocument(document, 'activityHistory'));
    }
  }
  if (histories.isNotEmpty && histories.length != rows.length) {
    throw StateError('Persisted activity journals omit a match participant.');
  }
  return histories;
}

bool _isActivityQuery(Map<String, Object?> query) =>
    query['type'] == 'activityHistory' || query['type'] == 'activityTimeline';

Future<Map<String, Object?>?> _recipientActivityHistory(
  Session session,
  Transaction transaction,
  int matchId,
  String playerId,
) async {
  final row = await _snapshot(
    session,
    matchId,
    playerId,
    transaction: transaction,
  );
  final document = row.activityHistoryJson;
  return document == null
      ? null
      : decodeGameObjectDocument(document, 'activityHistory');
}

Map<String, Object?> _replayActivityHistory(
  Map<String, Object?> result,
  String recipient,
) {
  for (final value in _list(
    result['activityHistories'],
    'replay.activityHistories',
  )) {
    final history = _object(value, 'replay.activityHistory');
    if (history['recipientPlayerId'] == recipient) return history;
  }
  throw StateError(
    'Verified replay omitted the authenticated recipient journal.',
  );
}

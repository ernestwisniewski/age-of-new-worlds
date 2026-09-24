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

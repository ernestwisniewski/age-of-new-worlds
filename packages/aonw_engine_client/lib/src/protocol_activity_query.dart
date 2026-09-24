part of 'protocol_query.dart';

final class AonwActivityHistoryResult extends AonwQueryResult {
  AonwActivityHistoryResult({
    required this.stamp,
    required this.recipientPlayerId,
    required this.currentTurn,
    required this.startedAtRevision,
    required this.truncated,
    required this.category,
    required this.nextBeforeSequence,
    required List<AonwActivityRecord> entries,
  }) : entries = List.unmodifiable(entries);

  factory AonwActivityHistoryResult.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {
      'type',
      'stamp',
      'recipientPlayerId',
      'currentTurn',
      'startedAtRevision',
      'truncated',
      'category',
      'nextBeforeSequence',
      'entries',
    }, 'activity history');
    final metadata = _activityMetadata(value);
    final category = value['category'] == null
        ? null
        : AonwActivityCategory.fromJson(value['category']);
    final cursor = value['nextBeforeSequence'] == null
        ? null
        : readUnsigned(value['nextBeforeSequence'], 'activity cursor');
    final entries = readList(
      value['entries'],
      'activity entries',
      (v, _) => AonwActivityRecord.fromJson(v),
    );
    _validateActivityPage(entries, metadata, category, cursor);
    return AonwActivityHistoryResult(
      stamp: metadata.stamp,
      recipientPlayerId: metadata.recipient,
      currentTurn: metadata.turn,
      startedAtRevision: metadata.started,
      truncated: readBool(value['truncated'], 'activity truncation'),
      category: category,
      nextBeforeSequence: cursor,
      entries: entries,
    );
  }

  final AonwSessionStamp stamp;
  final String recipientPlayerId;
  final int currentTurn;
  final int startedAtRevision;
  final bool truncated;
  final AonwActivityCategory? category;
  final int? nextBeforeSequence;
  final List<AonwActivityRecord> entries;
}

final class AonwActivityTimelineResult extends AonwQueryResult {
  AonwActivityTimelineResult({
    required this.stamp,
    required this.recipientPlayerId,
    required this.currentTurn,
    required this.startedAtRevision,
    required this.truncated,
    required List<AonwActivityTimelinePoint> points,
  }) : points = List.unmodifiable(points);

  factory AonwActivityTimelineResult.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {
      'type',
      'stamp',
      'recipientPlayerId',
      'currentTurn',
      'startedAtRevision',
      'truncated',
      'points',
    }, 'activity timeline');
    final metadata = _activityMetadata(value);
    final points = readList(
      value['points'],
      'activity timeline points',
      (v, _) => AonwActivityTimelinePoint.fromJson(v),
    );
    var previousTurn = -1;
    var count = 0;
    for (final point in points) {
      count +=
          point.combat +
          point.city +
          point.diplomacy +
          point.technology +
          point.other;
      if (point.turn <= previousTurn ||
          point.turn > metadata.turn ||
          count > 2048) {
        throw const FormatException(
          'Invalid activity timeline bounds or order.',
        );
      }
      previousTurn = point.turn;
    }
    return AonwActivityTimelineResult(
      stamp: metadata.stamp,
      recipientPlayerId: metadata.recipient,
      currentTurn: metadata.turn,
      startedAtRevision: metadata.started,
      truncated: readBool(value['truncated'], 'activity truncation'),
      points: points,
    );
  }

  final AonwSessionStamp stamp;
  final String recipientPlayerId;
  final int currentTurn;
  final int startedAtRevision;
  final bool truncated;
  final List<AonwActivityTimelinePoint> points;
}

typedef _ActivityMetadata = ({
  AonwSessionStamp stamp,
  String recipient,
  int turn,
  int started,
});

_ActivityMetadata _activityMetadata(Map<String, Object?> value) {
  final stamp = AonwSessionStamp.fromJson(value['stamp']);
  final recipient = readString(
    value['recipientPlayerId'],
    'activity recipient',
  );
  final turn = readUnsigned(value['currentTurn'], 'activity current turn');
  final started = readUnsigned(
    value['startedAtRevision'],
    'activity start revision',
  );
  if (recipient.isEmpty || started > stamp.revision) {
    throw const FormatException('Invalid activity history identity.');
  }
  return (stamp: stamp, recipient: recipient, turn: turn, started: started);
}

void _validateActivityPage(
  List<AonwActivityRecord> entries,
  _ActivityMetadata metadata,
  AonwActivityCategory? category,
  int? cursor,
) {
  _validateActivityCursor(entries, cursor);
  int? previousSequence;
  var revision = metadata.stamp.revision;
  var turn = metadata.turn;
  for (final entry in entries) {
    if (previousSequence != null && entry.sequence >= previousSequence ||
        entry.revision <= metadata.started ||
        entry.revision > revision ||
        entry.turn > turn ||
        category != null && entry.category != category) {
      throw const FormatException('Invalid activity history order or filter.');
    }
    previousSequence = entry.sequence;
    revision = entry.revision;
    turn = entry.turn;
  }
}

void _validateActivityCursor(List<AonwActivityRecord> entries, int? cursor) {
  if (entries.length > 64 || cursor == 0) {
    throw const FormatException('Invalid activity history page boundary.');
  }
  if (cursor != null &&
      (entries.length != 64 || cursor != entries.last.sequence)) {
    throw const FormatException('Invalid activity history cursor.');
  }
}

part of 'game_match_service.dart';

const _onlineReferenceFormat = 'aonw.online-reference';

/// A portable locator, never a canonical save or an authorization credential.
Future<String> _exportMatchReference(Session session, String rawMatchId) async {
  final participant = await _archiveParticipant(session, rawMatchId);
  return jsonEncode(_referenceFields(participant));
}

Future<GameMatchHistoryEntry> _matchArchive(
  Session session,
  String rawMatchId,
) async => _historyEntry(await _archiveParticipant(session, rawMatchId));

Future<GameMatchHistoryEntry> _inspectMatchReference(
  Session session,
  String document,
) async {
  _requireUser(session);
  _document(document, 'reference', maximumBytes: 4096);
  final value = _translateNative(
    () => decodeGameObjectDocument(document, 'reference'),
  );
  if (value['format'] != _onlineReferenceFormat || value['version'] != 1) {
    throw _error('incompatible_reference');
  }
  final participant = await _archiveParticipant(
    session,
    _string(value['matchId'], 'matchId'),
  );
  final expected = _referenceFields(participant);
  if (value.length != expected.length ||
      !expected.entries.every((entry) => value[entry.key] == entry.value)) {
    throw _error('incompatible_reference');
  }
  return _historyEntry(participant);
}

Future<GameParticipant> _archiveParticipant(
  Session session,
  String rawMatchId,
) async {
  final user = _requireUser(session);
  final match = await _matchByPublicId(
    session,
    _identifier(rawMatchId, 'matchId'),
  );
  final participant = await _participantForUser(session, match.id!, user);
  if (participant == null || participant.leftAt != null) {
    throw _error('not_participant');
  }
  if (!_hasReplayCheckpoint(match) ||
      !{
        _matchStateLobby,
        _matchStateRunning,
        _matchStateFinished,
      }.contains(match.state)) {
    throw _error('replay_unavailable');
  }
  return participant.copyWith(match: match);
}

Map<String, Object?> _referenceFields(GameParticipant participant) {
  final match = participant.match!;
  return {
    'format': _onlineReferenceFormat,
    'version': 1,
    'matchId': match.publicId,
    'playerId': participant.playerId,
    'mapId': match.mapId,
    'mapHash': match.mapHash,
    'rulesetId': match.rulesetId,
    'rulesetHash': match.rulesetHash,
    'behaviorFingerprint': match.replayBehaviorFingerprint,
  };
}

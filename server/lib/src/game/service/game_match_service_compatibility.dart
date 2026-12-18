part of 'game_match_service.dart';

/// Validates the locked persisted checkpoint before server-owned lobby writes.
/// Missing historical identity is passed to Rust without assuming compatibility.
void _requireCompatibleMatch(GameMatchService service, GameMatch match) {
  _translateNative(() => _projectStoredMatch(service, match));
}

Map<String, Object?> _projectStoredMatch(
  GameMatchService service,
  GameMatch match,
) {
  final content = service._native.prepareContent(
    mapDocument: match.mapDocument!,
    rulesetId: match.rulesetId,
    expectedMapHash: match.mapHash,
    expectedRulesetHash: match.rulesetHash,
  );
  return service._native.projectState(
    content: content,
    behaviorFingerprint: match.replayBehaviorFingerprint,
    canonicalState: _persistedState(match),
  );
}

Map<String, Object?>? _reprojectStoredRecipient(
  GameMatchService service,
  GameMatch match,
  String playerId,
) {
  if (match.mapDocument == null ||
      match.canonicalStateJson == null ||
      match.replayBehaviorFingerprint == null) {
    return null;
  }
  try {
    final result = _projectStoredMatch(service, match);
    return _recipientSnapshots(result['recipients'])[playerId];
  } on AonwServerNativeException catch (error) {
    // Older, incompatible checkpoints can still serve their recipient records.
    if (error.code == 'behavior_fingerprint_mismatch') return null;
    rethrow;
  }
}

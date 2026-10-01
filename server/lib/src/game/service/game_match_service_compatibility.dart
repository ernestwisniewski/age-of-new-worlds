part of 'game_match_service.dart';

/// Validates the locked persisted checkpoint before server-owned lobby writes.
/// Missing historical identity is passed to Rust without assuming compatibility.
void _requireCompatibleMatch(GameMatchService service, GameMatch match) {
  _translateNative(() {
    final content = service._native.prepareContent(
      mapDocument: match.mapDocument!,
      rulesetId: match.rulesetId,
      expectedMapHash: match.mapHash,
      expectedRulesetHash: match.rulesetHash,
    );
    service._native.projectState(
      content: content,
      behaviorFingerprint: match.replayBehaviorFingerprint,
      canonicalState: _persistedState(match),
    );
  });
}

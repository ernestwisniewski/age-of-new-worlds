part of 'diplomacy_history_workflow.dart';

DiplomacyHistoryView _merge(
  DiplomacyHistoryView page,
  DiplomacyHistoryView? prior,
  PlayerMapView player,
  String counterpart,
) {
  final stamp = page.stamp;
  final current = player.stamp;
  if ((stamp.revision, stamp.stateDigest, stamp.mapHash, stamp.rulesetHash) !=
          (
            current.revision,
            current.stateDigest,
            current.mapHash,
            current.rulesetHash,
          ) ||
      page.counterpartPlayerId != counterpart ||
      page.currentTurn != player.turn ||
      page.currentScore !=
          player.diplomacy.relationWith(counterpart)?.relationScore) {
    throw const DiplomacySessionException(
      code: 'invalid_session_protocol',
      message: 'The diplomacy history no longer matches this recipient.',
    );
  }
  if (prior == null) return page;
  if ((page.earlierCursor ?? 0) + page.points.length != prior.earlierCursor ||
      page.points.isEmpty ||
      prior.points.isEmpty ||
      page.points.last.turn > prior.points.first.turn) {
    throw const DiplomacySessionException(
      code: 'invalid_session_protocol',
      message: 'The diplomacy history pages do not join.',
    );
  }
  return DiplomacyHistoryView(
    stamp: stamp,
    counterpartPlayerId: counterpart,
    currentTurn: page.currentTurn,
    currentScore: page.currentScore,
    earlierCursor: page.earlierCursor,
    points: [...page.points, ...prior.points],
  );
}

sealed class ActivityFactView {
  const ActivityFactView();
}

enum ActivityContentKind {
  building,
  wonder,
  unit,
  technology,
  improvement,
  proposal,
  topic,
  response,
  relation,
  stability,
  objective,
  scoreReason,
  outcome,
}

final class ActivityContentFact extends ActivityFactView {
  const ActivityContentFact(this.kind, this.code);
  final ActivityContentKind kind;
  final String code;
}

enum ActivityMetric {
  production,
  delta,
  score,
  expires,
  net,
  holdTurns,
  requiredHoldTurns,
  victoryPoints,
  goldPerTurn,
  controlPercent,
  requiredControlPercent,
}

final class ActivityNumberFact extends ActivityFactView {
  const ActivityNumberFact(this.metric, this.value);
  final ActivityMetric metric;
  final num value;
}

final class ActivityPlayerFact extends ActivityFactView {
  const ActivityPlayerFact(this.playerId);
  final String playerId;
}

final class ActivityDecisionFact extends ActivityFactView {
  const ActivityDecisionFact(this.accepted);
  final bool accepted;
}

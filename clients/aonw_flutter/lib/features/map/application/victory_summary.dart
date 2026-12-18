import 'dart:math' show max;

import '../read_model/player_victory_view.dart';

typedef VictorySummary = ({
  VictoryStatusView status,
  VictoryGuidanceView guidance,
});

/// Selects a compact objective from recipient-visible progress. The same
/// selection drives the resource strip and the detailed objective card.
VictorySummary victorySummary({
  required String recipient,
  required bool conquestEnabled,
  required int? remainingTurns,
  required Map<String, int> scores,
  required List<DominationVictoryProgressView> domination,
  required int territoryHold,
  required CulturalVictoryProgressView? ownCulture,
  required int artifactCount,
  required int artifactHold,
}) {
  final rival = _leader(domination, excluding: recipient);
  final threat = rival == null ? null : _threat(rival, territoryHold);

  final leader = _leader(domination);
  final culture = _culturalGoal(
    recipient,
    ownCulture,
    artifactCount,
    artifactHold,
    leader,
    territoryHold,
    threat,
  );
  if (remainingTurns != null &&
      (remainingTurns <= 5 || (leader == null && culture == null))) {
    return _summary(
      VictoryStatusKindView.score,
      VictoryGoalView.awaitScore,
      remaining: remainingTurns,
      critical: remainingTurns <= 5,
      leader: _scoreLeader(scores),
      threat: threat,
    );
  }
  if (culture != null) return culture;
  if (leader != null) {
    final own = domination
        .where(
          (entry) =>
              entry.playerId == recipient && entry.totalPassableHexes > 0,
        )
        .firstOrNull;
    return _territorialGoal(own, territoryHold, leader, threat);
  }
  return conquestEnabled
      ? _summary(VictoryStatusKindView.conquest, VictoryGoalView.conquest)
      : _summary(VictoryStatusKindView.none, VictoryGoalView.none);
}

VictorySummary _summary(
  VictoryStatusKindView kind,
  VictoryGoalView goal, {
  int remaining = 0,
  String? leader,
  bool critical = false,
  DominationThreatView? threat,
}) => (
  status: VictoryStatusView(
    kind: kind,
    critical: critical,
    leaderPlayerId: leader,
  ),
  guidance: VictoryGuidanceView(
    goal: goal,
    remaining: remaining,
    threat: threat,
  ),
);

VictorySummary? _culturalGoal(
  String recipient,
  CulturalVictoryProgressView? culture,
  int artifactCount,
  int artifactHold,
  DominationVictoryProgressView? leader,
  int territoryHold,
  DominationThreatView? threat,
) {
  if (culture == null || culture.uniqueStoredArtifacts == 0) return null;
  final missing = max(0, artifactCount - culture.uniqueStoredArtifacts);
  final turns = max(0, artifactHold - culture.holdTurns);
  if (leader != null &&
      leader.missingControlHexes == 0 &&
      (missing > 0 || turns >= max(0, territoryHold - leader.holdTurns))) {
    return null;
  }
  return _summary(
    VictoryStatusKindView.culture,
    _goal(
      missing,
      turns,
      VictoryGoalView.collectArtifacts,
      VictoryGoalView.holdArtifacts,
    ),
    remaining: missing > 0 ? missing : turns,
    critical: culture.holdTurns > 0,
    leader: recipient,
    threat: threat,
  );
}

VictorySummary _territorialGoal(
  DominationVictoryProgressView? own,
  int territoryHold,
  DominationVictoryProgressView leader,
  DominationThreatView? threat,
) {
  final missing = own?.missingControlHexes ?? 0;
  final turns = own == null ? 0 : max(0, territoryHold - own.holdTurns);
  return _summary(
    VictoryStatusKindView.domination,
    own == null
        ? VictoryGoalView.none
        : _goal(
            missing,
            turns,
            VictoryGoalView.expandTerritory,
            VictoryGoalView.holdTerritory,
          ),
    remaining: missing > 0 ? missing : turns,
    critical: threat != null,
    leader: leader.playerId,
    threat: threat,
  );
}

VictoryGoalView _goal(
  int missing,
  int turns,
  VictoryGoalView gather,
  VictoryGoalView hold,
) {
  if (missing > 0) return gather;
  return turns > 0 ? hold : VictoryGoalView.ready;
}

String? _scoreLeader(Map<String, int> scores) {
  if (scores.isEmpty) return null;
  final best = scores.values.reduce(max);
  final winners = scores.keys.where((id) => scores[id] == best);
  return winners.length == 1 ? winners.single : null;
}

DominationVictoryProgressView? _leader(
  List<DominationVictoryProgressView> progress, {
  String? excluding,
}) {
  DominationVictoryProgressView? best;
  for (final entry in progress) {
    if (entry.totalPassableHexes == 0 || entry.playerId == excluding) continue;
    if (best == null || _precedes(entry, best)) best = entry;
  }
  return best;
}

bool _precedes(
  DominationVictoryProgressView a,
  DominationVictoryProgressView b,
) {
  if (a.controlledPassableHexes != b.controlledPassableHexes) {
    return a.controlledPassableHexes > b.controlledPassableHexes;
  }
  if (a.holdTurns != b.holdTurns) return a.holdTurns > b.holdTurns;
  return a.playerId.compareTo(b.playerId) < 0;
}

DominationThreatView? _threat(
  DominationVictoryProgressView rival,
  int required,
) {
  final atTarget = rival.missingControlHexes == 0;
  final remaining = atTarget ? max(0, required - rival.holdTurns) : required;
  // The archive warns early only when control can win within three turns.
  // Progress is already measured against the exact configured threshold.
  final level = _threatLevel(
    atTarget,
    remaining,
    required,
    rival.targetProgressPercent,
  );
  if (level == null) return null;
  return DominationThreatView(
    playerId: rival.playerId,
    level: level,
    missingControlHexes: rival.missingControlHexes,
    remainingHoldTurns: remaining,
  );
}

DominationThreatLevelView? _threatLevel(
  bool atTarget,
  int remaining,
  int required,
  int progress,
) {
  if (atTarget) {
    if (remaining <= 1) return DominationThreatLevelView.imminent;
    return required <= 3 ? DominationThreatLevelView.holding : null;
  }
  if (required > 3) return null;
  final threshold = required <= 2 ? 90 : 95;
  return progress >= threshold ? DominationThreatLevelView.approaching : null;
}

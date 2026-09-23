enum VictoryGoalView {
  none,
  conquest,
  expandTerritory,
  holdTerritory,
  collectArtifacts,
  holdArtifacts,
  awaitScore,
  ready,
}

enum DominationThreatLevelView { approaching, holding, imminent }

final class VictoryGuidanceView {
  const VictoryGuidanceView({
    required this.goal,
    required this.remaining,
    required this.threat,
  });
  static const empty = VictoryGuidanceView(
    goal: VictoryGoalView.none,
    remaining: 0,
    threat: null,
  );
  final VictoryGoalView goal;
  final int remaining;
  final DominationThreatView? threat;
}

final class DominationThreatView {
  const DominationThreatView({
    required this.playerId,
    required this.level,
    required this.missingControlHexes,
    required this.remainingHoldTurns,
  });
  final String playerId;
  final DominationThreatLevelView level;
  final int missingControlHexes;
  final int remainingHoldTurns;
}

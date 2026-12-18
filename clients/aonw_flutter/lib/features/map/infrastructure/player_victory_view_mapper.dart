import 'package:aonw_engine_client/aonw_engine_client.dart';

import '../application/victory_summary.dart';
import '../read_model/player_victory_view.dart';

PlayerVictoryView mapPlayerVictoryView(
  AonwPlayerVictoryView value, {
  required String actorPlayerId,
}) {
  final domination = [
    for (final progress in value.domination)
      DominationVictoryProgressView(
        playerId: progress.playerId,
        controlledPassableHexes: progress.controlledPassableHexes,
        totalPassableHexes: progress.totalPassableHexes,
        missingControlHexes: progress.missingControlHexes,
        targetProgressPercent: progress.targetProgressPercent,
        holdTurns: progress.holdTurns,
      ),
  ];
  final culture = CulturalVictoryProgressView(
    uniqueStoredArtifacts: value.ownCultural.uniqueStoredArtifacts,
    holdTurns: value.ownCultural.holdTurns,
  );
  final summary = victorySummary(
    recipient: actorPlayerId,
    conquestEnabled: value.conquestEnabled,
    remainingTurns: value.remainingTurns,
    scores: value.scoreByPlayerId,
    domination: value.dominationEnabled ? domination : const [],
    territoryHold: value.dominationRequiredHoldTurns,
    ownCulture: value.culturalEnabled ? culture : null,
    artifactCount: value.culturalRequiredArtifacts,
    artifactHold: value.culturalRequiredHoldTurns,
  );
  return PlayerVictoryView(
    guidance: summary.guidance,
    status: summary.status,
    conquestEnabled: value.conquestEnabled,
    dominationEnabled: value.dominationEnabled,
    dominationRequiredControlPercent: value.dominationRequiredControlPercent,
    dominationRequiredHoldTurns: value.dominationRequiredHoldTurns,
    culturalEnabled: value.culturalEnabled,
    culturalRequiredArtifacts: value.culturalRequiredArtifacts,
    culturalRequiredHoldTurns: value.culturalRequiredHoldTurns,
    scoreFallbackEnabled: value.scoreFallbackEnabled,
    turnLimit: value.turnLimit,
    remainingTurns: value.remainingTurns,
    scoreByPlayerId: value.scoreByPlayerId,
    domination: domination,
    ownCultural: culture,
    mapObjectives: [
      for (final progress in value.mapObjectives)
        MapObjectiveProgressView(
          objectiveId: progress.objectiveId,
          status: MapObjectiveStatusView.values.byName(progress.status.name),
          controllerPlayerId: progress.controllerPlayerId,
          holdTurns: progress.holdTurns,
        ),
    ],
  );
}

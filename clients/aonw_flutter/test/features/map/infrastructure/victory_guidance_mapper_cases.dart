part of 'player_map_view_mapper_test.dart';

void registerVictoryGuidanceMapperCases(PlayerMapViewMapper mapper) {
  PlayerMapView mapped(String rival) => mapper.fromWire(
    _snapshot(
      const [],
      victory: _victory(
        guidance: AonwVictoryGuidance(
          goal: AonwVictoryGoal.collectArtifacts,
          remaining: 17,
          threat: AonwDominationThreat(
            playerId: rival,
            level: AonwDominationThreatLevel.approaching,
            missingControlHexes: 19,
            remainingHoldTurns: 7,
          ),
        ),
      ),
    ),
    map: testMapScene().map,
    actorPlayerId: 'player-1',
  );
  test(
    'copies authoritative guidance without deriving counts from HUD totals',
    () {
      final guidance = mapped('player-2').victory.guidance;
      expect(guidance.goal, VictoryGoalView.collectArtifacts);
      expect(guidance.remaining, 17);
      expect(guidance.threat?.playerId, 'player-2');
      expect(guidance.threat?.missingControlHexes, 19);
      expect(guidance.threat?.remainingHoldTurns, 7);
      expect(guidance.threat?.level, DominationThreatLevelView.approaching);
    },
  );
  test('rejects undisclosed and recipient identities in foreign threat', () {
    for (final rival in ['private-player', 'player-1']) {
      expect(() => mapped(rival), throwsFormatException);
    }
  });
}

part of 'player_map_view_mapper_test.dart';

void registerVictoryGuidanceMapperCases(PlayerMapViewMapper mapper) {
  PlayerVictoryView mapped(AonwPlayerVictoryView victory) => mapper
      .fromWire(
        _snapshot(const [], victory: victory),
        map: testMapScene().map,
        actorPlayerId: 'player-1',
      )
      .victory;

  test('score warnings preempt other goals only in the final five turns', () {
    expect(
      mapped(_victory(remainingTurns: 6)).status.kind,
      VictoryStatusKindView.culture,
    );
    for (final remaining in [5, 0]) {
      final result = mapped(
        _victory(
          remainingTurns: remaining,
          scoreByPlayerId: const {'player-1': 37, 'player-2': 37},
          domination: [_territory('player-2', 60, held: 4)],
        ),
      );
      expect(result.status.kind, VictoryStatusKindView.score);
      expect(result.status.critical, isTrue);
      expect(result.status.leaderPlayerId, isNull);
      expect(result.guidance.goal, VictoryGoalView.awaitScore);
      expect(result.guidance.remaining, remaining);
      expect(result.guidance.threat?.level, DominationThreatLevelView.imminent);
    }
    final score = mapped(_victory(territory: false, culture: false));
    expect(score.status.leaderPlayerId, 'player-1');
    expect(score.status.critical, isFalse);
    expect(score.guidance.remaining, 13);
  });

  test('a complete collection must finish before territorial control', () {
    final rival = _territory('player-2', 60, held: 2);
    final own = _territory('player-1', 10);
    final progress = [own, rival];
    final tie = mapped(_victory(stored: 6, held: 2, domination: progress));
    expect(tie.status.kind, VictoryStatusKindView.domination);
    expect(tie.guidance.goal, VictoryGoalView.expandTerritory);
    expect(tie.guidance.remaining, 50);
    final ahead = mapped(_victory(stored: 6, held: 3, domination: progress));
    expect(ahead.status.kind, VictoryStatusKindView.culture);
    expect(ahead.guidance.goal, VictoryGoalView.holdArtifacts);
    expect(ahead.guidance.remaining, 2);
    final ready = mapped(_victory(stored: 6, held: 7, domination: progress));
    expect(ready.guidance.goal, VictoryGoalView.ready);
    expect(ready.guidance.remaining, 0);
    final collecting = mapped(_victory(stored: 2, held: 0));
    expect(collecting.guidance.goal, VictoryGoalView.collectArtifacts);
    expect(collecting.guidance.remaining, 4);
    expect(collecting.status.critical, isFalse);
  });

  test(
    'uses exact engine facts even when the displayed threshold rounds down',
    () {
      final below = _territory('player-1', 60, missing: 1, progress: 99);
      final result = mapped(_victory(culture: false, domination: [below]));
      expect(result.guidance.goal, VictoryGoalView.expandTerritory);
      expect(result.guidance.remaining, 1);
      expect(result.guidance.threat, isNull);
      final own = _territory('player-1', 60, held: 4);
      final holding = mapped(_victory(domination: [own]));
      expect(holding.guidance.goal, VictoryGoalView.holdTerritory);
      expect(holding.guidance.remaining, 1);
      expect(holding.status.critical, isFalse);
      expect(holding.guidance.threat, isNull);
      final ready = mapped(
        _victory(domination: [_territory('player-1', 60, held: 5)]),
      );
      expect(ready.guidance.goal, VictoryGoalView.ready);
    },
  );

  _registerRivalCases(mapped);
}

void _registerRivalCases(
  PlayerVictoryView Function(AonwPlayerVictoryView) mapped,
) {
  test('uses archived rival warnings and ignores stale holds below target', () {
    for (final (required, percent, held, level) in [
      (2, 89, 0, null),
      (2, 90, 99, DominationThreatLevelView.approaching),
      (3, 94, 0, null),
      (3, 95, 99, DominationThreatLevelView.approaching),
      (4, 99, 0, null),
      (3, 100, 0, DominationThreatLevelView.holding),
      (5, 100, 3, null),
      (5, 100, 4, DominationThreatLevelView.imminent),
    ]) {
      final rival = _territory(
        'player-2',
        percent == 100 ? 60 : 54,
        held: held,
        progress: percent,
      );
      final result = mapped(
        _victory(culture: false, territoryHold: required, domination: [rival]),
      );
      final threat = result.guidance.threat;
      expect(result.status.critical, level != null);
      expect(result.guidance.goal, VictoryGoalView.none);
      expect(threat?.level, level);
      if (threat != null) {
        expect(threat.playerId, 'player-2');
        expect(
          threat.remainingHoldTurns,
          percent == 100 ? required - held : required,
        );
        expect(threat.missingControlHexes, rival.missingControlHexes);
      }
    }
  });

  test('breaks domination ties by hold and then by player id', () {
    for (final held in [0, 1]) {
      final result = mapped(
        _victory(
          domination: [
            _territory('player-1', 60),
            _territory('player-2', 60, held: held),
          ],
        ),
      );
      expect(result.status.leaderPlayerId, held == 1 ? 'player-2' : 'player-1');
    }
    expect(
      () => mapped(_victory(domination: [_territory('private-player', 60)])),
      throwsFormatException,
    );
  });

  test('skips disabled goals and empty maps', () {
    const empty = AonwDominationVictoryProgress(
      playerId: 'player-1',
      controlledPassableHexes: 0,
      totalPassableHexes: 0,
      missingControlHexes: 0,
      targetProgressPercent: 0,
      holdTurns: 0,
    );
    final conquest = mapped(
      _victory(remainingTurns: null, culture: false, domination: const [empty]),
    );
    expect(conquest.guidance.goal, VictoryGoalView.conquest);
    final none = mapped(
      _victory(
        remainingTurns: null,
        conquest: false,
        territory: false,
        culture: false,
      ),
    );
    expect(none.status.kind, VictoryStatusKindView.none);
    expect(none.guidance.goal, VictoryGoalView.none);
  });
}

AonwDominationVictoryProgress _territory(
  String player,
  int controlled, {
  int held = 0,
  int? missing,
  int? progress,
}) => AonwDominationVictoryProgress(
  playerId: player,
  controlledPassableHexes: controlled,
  totalPassableHexes: 100,
  holdTurns: held,
  missingControlHexes: missing ?? (60 - controlled).clamp(0, 60),
  targetProgressPercent: progress ?? (controlled * 100 ~/ 60).clamp(0, 100),
);

import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_victory_view.dart';
import 'package:aonw_flutter/features/objectives/read_model/active_objectives.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

const _actor = 'preview-player';
const _rival = 'rival';
const _sites = [
  MapObjectiveView(
    id: 'pass',
    type: MapObjectiveType.strategicPass,
    coordinate: (col: 2, row: 3),
    requiredHoldTurns: 3,
    victoryPoints: 2,
    goldPerTurn: 1,
  ),
  MapObjectiveView(
    id: 'ruins',
    type: MapObjectiveType.ruins,
    coordinate: (col: 4, row: 3),
    requiredHoldTurns: 6,
    victoryPoints: 10,
    goldPerTurn: 3,
  ),
];

void main() {
  for (final (owner, task) in [
    (_actor, ObjectiveTask.secureMapObjective),
    (_rival, ObjectiveTask.breakMapObjectiveHold),
  ]) {
    test('a new hold by $owner is visible until the site is completed', () {
      for (var turn = 0; turn < 3; turn++) {
        final goals = _goals([_progress('pass', owner, turn)]);
        expect(goals.first.task, task);
        expect(goals.first.progress, '$turn/3');
      }
      final complete = _progress(
        'pass',
        owner,
        3,
        status: MapObjectiveStatusView.completed,
      );
      expect(
        _goals([complete]).map((g) => g.task),
        _goals([]).map((g) => g.task),
      );
    });

    test(
      'fewest remaining turns outrank elapsed turns and rewards for $owner',
      () {
        for (final other in [_actor, _rival]) {
          final goals = _goals([
            _progress('ruins', other, 4),
            _progress('pass', owner, 2),
          ]);
          expect(goals.first.task, task);
          expect(goals.first.progress, '2/3');
          expect(goals.first.site?.id, 'pass');
        }
      },
    );
  }

  test('a rival wins a tie in turns remaining in either list order', () {
    final own = _progress('ruins', _actor, 5);
    final rival = _progress('pass', _rival, 2);
    for (final progress in [
      [own, rival],
      [rival, own],
    ]) {
      final first = _goals(progress).first;
      expect(first.task, ObjectiveTask.breakMapObjectiveHold);
      expect(first.progress, '2/3');
      expect(first.site?.id, 'pass');
    }
  });

  test('a tied hold for the same player favors the higher reward', () {
    final first = _goals([
      _progress('pass', _actor, 2),
      _progress('ruins', _actor, 5),
    ]).first;
    expect(first.site?.id, 'ruins');
    expect(first.progress, '5/6');
  });

  test('undisclosed and inactive sites never displace development goals', () {
    final baseline = _goals([]).map((g) => g.task).toList();
    for (final entry in [
      for (final status in [
        MapObjectiveStatusView.unknown,
        MapObjectiveStatusView.contested,
        MapObjectiveStatusView.neutral,
      ]) ...[
        _progress('pass', null, 0, status: status),
        // A stale counter cannot override the disclosed status.
        _progress('pass', _rival, 2, status: status),
      ],
      _progress('pass', null, 1),
      _progress('pass', _actor, 3),
      _progress('missing-site', _rival, 2),
    ]) {
      expect(
        _goals([entry]).map((g) => g.task),
        baseline,
        reason: entry.status.name,
      );
    }
  });

  test('score and domination still take priority over an imminent site', () {
    final progress = [_progress('pass', _rival, 2)];
    expect(
      _goals(progress, score: true).first.task,
      ObjectiveTask.holdScoreLead,
    );
    expect(
      _goals(progress, domination: true).first.task,
      ObjectiveTask.holdDomination,
    );
  });
}

MapObjectiveProgressView _progress(
  String id,
  String? owner,
  int turns, {
  MapObjectiveStatusView status = MapObjectiveStatusView.holding,
}) => MapObjectiveProgressView(
  objectiveId: id,
  controllerPlayerId: owner,
  holdTurns: turns,
  status: status,
);

List<ActiveObjective> _goals(
  List<MapObjectiveProgressView> progress, {
  bool score = false,
  bool domination = false,
}) {
  final base = testMapScene(cols: 7, rows: 7, objectives: _sites).player;
  final victory = PlayerVictoryView(
    guidance: VictoryGuidanceView.empty,
    status: VictoryStatusView.empty,
    conquestEnabled: false,
    dominationEnabled: domination,
    dominationRequiredControlPercent: 60,
    dominationRequiredHoldTurns: 5,
    culturalEnabled: false,
    culturalRequiredArtifacts: 6,
    culturalRequiredHoldTurns: 5,
    scoreFallbackEnabled: score,
    turnLimit: score ? 5 : null,
    remainingTurns: score ? 4 : null,
    scoreByPlayerId: const {_actor: 8, _rival: 7},
    domination: [
      if (domination)
        const DominationVictoryProgressView(
          playerId: _actor,
          controlledPassableHexes: 8,
          totalPassableHexes: 10,
          missingControlHexes: 0,
          targetProgressPercent: 100,
          holdTurns: 1,
        ),
    ],
    ownCultural: base.victory.ownCultural,
    mapObjectives: progress,
  );
  return activeObjectives(
    player: PlayerMapView(
      actorPlayerId: _actor,
      stamp: base.stamp,
      turnMode: base.turnMode,
      participants: base.participants,
      fog: base.fog,
      research: base.research,
      economy: base.economy,
      victory: victory,
      turnView: base.turnView,
      diplomacy: base.diplomacy,
      units: base.units,
    ),
    sites: _sites,
    mapTileCount: 49,
  );
}

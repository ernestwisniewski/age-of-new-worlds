import 'package:aonw_flutter/design_system/widgets/aonw_hud_surface.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_victory_view.dart';
import 'package:aonw_flutter/features/objectives/presentation/active_objective_row.dart';
import 'package:aonw_flutter/features/objectives/presentation/objective_card.dart';
import 'package:aonw_flutter/features/objectives/presentation/objective_overlay.dart';
import 'package:aonw_flutter/features/objectives/read_model/active_objectives.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

part 'opening_milestone_checks.dart';

const _actor = 'preview-player';
const _rival = 'rival';
const _trigger = ValueKey('open-objectives');
const _sites = [
  MapObjectiveView(
    id: 'ruin',
    type: MapObjectiveType.ruins,
    coordinate: (col: 2, row: 3),
    requiredHoldTurns: 4,
    victoryPoints: 7,
    goldPerTurn: 2,
  ),
];

void main() {
  test('opening tasks depend on player progress, not the map site count', () {
    final active = _goals(_player());
    expect(active.map((g) => g.task), [
      ObjectiveTask.chooseResearch,
      ObjectiveTask.foundCapital,
      ObjectiveTask.exploreNearby,
    ]);
    expect(active.last.progress, '16/28');
    final shorter = _victory(limit: 120, control: 45, hold: 10);
    expect(_goals(_player(victory: shorter)).last.progress, '16/24');
    expect(
      _goals(_player(victory: _victory(limit: 120))).last.progress,
      '16/28',
    );
  });

  _openingMilestoneChecks();

  test('only recipient units, queues and controlled improvements count', () {
    final foreign = _player(
      cities: [testCityView(ownerPlayerId: _rival, owned: false)],
      units: [
        testVisibleUnit(kind: VisibleUnitKind.worker, ownerPlayerId: _rival),
      ],
      explored: 32,
    );
    expect(_goals(foreign).map((g) => g.task), [
      ObjectiveTask.chooseResearch,
      ObjectiveTask.foundCapital,
      ObjectiveTask.exploreRegion,
    ]);
    final own = _player(
      explored: 32,
      cities: [_workerCity()],
      units: [testVisibleUnit(kind: VisibleUnitKind.worker)],
      improvements: const [
        FieldImprovementView(
          coordinate: (col: 0, row: 0),
          improvement: FieldImprovementKind.farm,
        ),
        FieldImprovementView(
          coordinate: (col: 3, row: 1),
          improvement: FieldImprovementKind.mine,
        ),
      ],
    );
    final goals = _goals(
      own,
      research: testResearchOptionsView(
        activeTechnology: TechnologyIdView.mining,
      ),
    );
    expect(goals.map((g) => g.task), [
      ObjectiveTask.foundSecondCity,
      ObjectiveTask.buildFirstBuilding,
      ObjectiveTask.improveThreeHexes,
    ]);
    expect(goals.last.progress, '1/3');
  });

  test(
    'research options from a different revision cannot suppress guidance',
    () {
      final stale = testResearchOptionsView(
        revision: 1,
        activeTechnology: TechnologyIdView.mining,
      );
      expect(
        _goals(_player(), research: stale).first.task,
        ObjectiveTask.chooseResearch,
      );
    },
  );

  test('an earlier score deadline takes priority, domination wins a tie', () {
    final tied = _victory(turns: 2, holds: {_rival: 3});
    final sooner = _victory(turns: 1, holds: {_rival: 3});
    final own = _victory(holds: {_actor: 1, _rival: 3});
    expect(
      _goals(_player(victory: tied)).first.task,
      ObjectiveTask.breakDominationHold,
    );
    expect(
      _goals(_player(victory: sooner)).first.task,
      ObjectiveTask.holdScoreLead,
    );
    expect(
      _goals(_player(victory: own)).first.task,
      ObjectiveTask.holdDomination,
    );
    expect(
      _goals(_player(victory: _victory(turns: 6))).first.task,
      ObjectiveTask.chooseResearch,
    );
  });

  test('a tied score needs one more point than the current top score', () {
    final goals = _goals(_player(victory: _victory(turns: 5, rivalScore: 8)));
    expect(goals, hasLength(3));
    expect(goals.first.task, ObjectiveTask.overtakeScoreLeader);
    expect(goals.first.progress, '8/9');
    expect(goals[1].task, ObjectiveTask.chooseResearch);
  });

  test('only disclosed ongoing holds promote an authored site', () {
    ActiveObjective first(String? owner, MapObjectiveStatusView status) =>
        _goals(
          _player(
            victory: _victory(
              progress: [
                MapObjectiveProgressView(
                  objectiveId: 'ruin',
                  status: status,
                  controllerPlayerId: owner,
                  holdTurns: owner == null ? 0 : 2,
                ),
              ],
            ),
          ),
        ).first;
    expect(
      first(null, MapObjectiveStatusView.unknown).task,
      ObjectiveTask.chooseResearch,
    );
    expect(
      first(_actor, MapObjectiveStatusView.holding).task,
      ObjectiveTask.secureMapObjective,
    );
    final threat = first(_rival, MapObjectiveStatusView.holding);
    expect(threat.task, ObjectiveTask.breakMapObjectiveHold);
    expect(threat.progress, '2/4');
  });

  test(
    'completed tasks leave no counter and an empty slot is never padded',
    () {
      final cities = [
        for (var i = 0; i < 3; i++) _workerCity(index: i, built: true),
      ];
      final improvements = [
        for (var i = 0; i < 3; i++)
          FieldImprovementView(
            coordinate: (col: i, row: 0),
            improvement: FieldImprovementKind.farm,
          ),
      ];
      List<ActiveObjective> goals(int combatants) => _goals(
        _player(
          explored: 70,
          cities: cities,
          improvements: improvements,
          units: [
            for (var i = 0; i < combatants; i++)
              testVisibleUnit(id: 'warrior-$i', kind: VisibleUnitKind.warrior),
            testVisibleUnit(id: 'scout', kind: VisibleUnitKind.scout),
          ],
        ),
        research: testResearchOptionsView(
          activeTechnology: TechnologyIdView.mining,
        ),
      );
      expect(goals(2).single.progress, '2/3');
      expect(goals(3), isEmpty);
    },
  );

  _widgetTests();
}

void _widgetTests() {
  testWidgets(
    'numeric badge and tooltip follow the active list across updates',
    (tester) async {
      await _show(tester, _player());
      final trigger = find.byKey(_trigger);
      AonwHudIconButton button() => tester.widget<AonwHudIconButton>(trigger);
      expect(button().badgeLabel, '3');
      expect(button().tooltip, contains('Choose research (0/1, 3 objectives)'));
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      expect(find.byType(ActiveObjectiveRow), findsNWidgets(3));
      expect(find.text('16/28'), findsOneWidget);
      final text = tester.element(trigger).aonwL10n;
      expect(find.text(text.objectiveOverviewGuidanceLabel), findsOneWidget);
      expect(
        find.text(
          text.objectiveOverviewTitleLabel(text.objectiveChooseResearchTitle),
        ),
        findsOneWidget,
      );
      expect(
        find.text(text.objectiveOverviewProgressLabel('0/1')),
        findsOneWidget,
      );
      expect(find.text(text.objectivePhaseFoundation), findsNWidgets(3));
      final reason = find.byKey(
        const ValueKey(('objective-reason', ObjectiveTask.chooseResearch)),
      );
      final tooltip = tester.widget<Tooltip>(reason);
      expect(tooltip.message, text.objectiveExplanation('chooseResearch'));
      expect(
        find.text(text.objectiveBenefit('chooseResearch')),
        findsOneWidget,
      );

      expect(button().tooltip, startsWith('Close objectives'));
      await _show(tester, _player(victory: _victory(turns: 2)));
      expect(button().badgeLabel, 'PTS');
      expect(button().badgeTone, AonwHudBadgeTone.score);
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      expect(
        find.text(text.objectiveOverviewScoreProtectLabel),
        findsOneWidget,
      );
      expect(find.text(text.objectivePhaseEndgame), findsOneWidget);
      await _show(tester, _player(victory: _victory(holds: {_rival: 1})));
      expect(button().badgeLabel, 'DOM');
      expect(button().badgeTone, AonwHudBadgeTone.domination);
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      expect(
        find.text(text.objectiveOverviewDominationThreatLabel),
        findsOneWidget,
      );
      expect(button().tooltip, contains('domination threat'));
    },
  );

  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    testWidgets('active tasks and authored sites scroll at 200% in $language', (
      tester,
    ) async {
      const size = Size(390, 844);
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _show(tester, _player(), locale: Locale(language), scale: 2);
      await tester.tap(find.byKey(_trigger));
      await tester.pumpAndSettle();
      final strings = tester.element(find.byKey(_trigger)).aonwL10n;
      expect(find.text(strings.objectiveChooseResearchTitle), findsOneWidget);
      for (final task in ObjectiveTask.values) {
        expect(
          strings.objectiveBenefit(task.name),
          isNotEmpty,
          reason: task.name,
        );
        expect(
          strings.objectiveExplanation(task.name),
          isNotEmpty,
          reason: task.name,
        );
      }
      await tester.scrollUntilVisible(
        find.byType(ObjectiveCard),
        360,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('objective-list')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(find.byType(ObjectiveCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _show(
  WidgetTester tester,
  PlayerMapView player, {
  Locale locale = const Locale('en'),
  double scale = 1,
}) async {
  var open = false;
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: locale,
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, update) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: ObjectiveOverlay.forPlayer(
              player: player,
              objectives: _sites,
              mapTileCount: 100,
              research: null,
              open: open,
              onOpenChanged: (value) => update(() => open = value),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

List<ActiveObjective> _goals(
  PlayerMapView player, {
  ResearchOptionsView? research,
  int mapTileCount = 100,
}) => activeObjectives(
  player: player,
  sites: _sites,
  mapTileCount: mapTileCount,
  research: research,
);

PlayerMapView _player({
  int explored = 16,
  List<CityView> cities = const [],
  List<VisibleUnitView> units = const [],
  List<FieldImprovementView> improvements = const [],
  PlayerVictoryView? victory,
}) {
  final base = testMapScene().player;
  return PlayerMapView(
    actorPlayerId: _actor,
    stamp: testSessionStamp(),
    turnMode: base.turnMode,
    participants: base.participants,
    fog: MapFogView(
      enabled: true,
      visibleHexes: const [(col: 0, row: 0)],
      discoveredHexes: [for (var i = 0; i < explored; i++) (col: i, row: 0)],
    ),
    research: base.research,
    economy: base.economy,
    victory: victory ?? base.victory,
    turnView: base.turnView,
    diplomacy: base.diplomacy,
    units: units,
    cities: cities,
    fieldImprovements: improvements,
  );
}

CityView _workerCity({int index = 0, bool built = false}) => CityView(
  id: 'city-$index',
  ownerPlayerId: _actor,
  name: 'Warsaw',
  center: (col: index, row: 1),
  visibleControlledHexes: [(col: index, row: 0)],
  hitPoints: 10,
  ownedDetails: OwnedCityDetailsView(
    population: 1,
    storedFood: 0,
    maxHexes: 4,
    territoryRadius: 2,
    preferredExpansionHex: null,
    workedHexes: const [],
    buildings: [if (built) 'granary'],
    productionQueue: CityProductionQueueView(
      targetKind: 'unit',
      target: 'worker',
      investedProduction: 2,
      resourceAllocation: const {},
    ),
  ),
);

PlayerVictoryView _victory({
  int? turns,
  int hold = 5,
  int rivalScore = 7,
  int? limit,
  double control = 60,
  Map<String, int> holds = const {},
  List<MapObjectiveProgressView> progress = const [],
}) => PlayerVictoryView(
  guidance: VictoryGuidanceView.empty,
  status: VictoryStatusView.empty,
  conquestEnabled: false,
  dominationEnabled: true,
  dominationRequiredControlPercent: control,
  dominationRequiredHoldTurns: hold,
  culturalEnabled: false,
  culturalRequiredArtifacts: 6,
  culturalRequiredHoldTurns: 5,
  scoreFallbackEnabled: turns != null,
  turnLimit: limit,
  remainingTurns: turns,
  scoreByPlayerId: {_actor: 8, _rival: rivalScore},
  domination: [
    for (final entry in holds.entries)
      DominationVictoryProgressView(
        playerId: entry.key,
        controlledPassableHexes: 8,
        totalPassableHexes: 10,
        missingControlHexes: 0,
        targetProgressPercent: 100,
        holdTurns: entry.value,
      ),
  ],
  ownCultural: const CulturalVictoryProgressView(
    uniqueStoredArtifacts: 0,
    holdTurns: 0,
  ),
  mapObjectives: progress,
);

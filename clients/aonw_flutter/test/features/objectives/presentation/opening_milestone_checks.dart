part of 'active_objectives_test.dart';

void _openingMilestoneChecks() {
  test(
    'exploration advances one tier at a time and ends at full discovery',
    () {
      List<String> exploration(int explored, int size) =>
          _goals(_player(explored: explored), mapTileCount: size)
              .where(
                (goal) =>
                    goal.task == ObjectiveTask.exploreNearby ||
                    goal.task == ObjectiveTask.exploreRegion,
              )
              .map((goal) => goal.progress)
              .toList();

      expect(exploration(15, 16), ['15/16']);
      expect(exploration(16, 16), isEmpty);
      expect(exploration(27, 49), ['27/28']);
      expect(exploration(28, 49), ['28/49']);
      expect(exploration(49, 49), isEmpty);
      expect(exploration(48, 1200), ['48/70']);
    },
  );

  test('only the next improvement and expansion milestones are offered', () {
    final goals = _goals(
      _player(
        cities: [_workerCity(built: true), _workerCity(index: 1, built: true)],
        units: [testVisibleUnit(kind: VisibleUnitKind.worker)],
        explored: 70,
      ),
      research: testResearchOptionsView(
        activeTechnology: TechnologyIdView.mining,
      ),
    );
    expect(goals.map((goal) => goal.task), [
      ObjectiveTask.improveFirstHex,
      ObjectiveTask.foundThirdCity,
      ObjectiveTask.buildCombatForce,
    ]);
    expect(goals[1].progress, '2/3');
  });

  test('the last worker charge does not restart completed guidance', () {
    const fields = [(col: 0, row: 1), (col: 1, row: 2), (col: 2, row: 2)];
    final cities = [testCityView(visibleControlledHexes: fields)];
    Iterable<ObjectiveTask> goals(int count) => _goals(
      _player(
        explored: 49,
        cities: cities,
        improvements: [
          for (final hex in fields.take(count))
            FieldImprovementView(
              coordinate: hex,
              improvement: FieldImprovementKind.farm,
            ),
        ],
      ),
      mapTileCount: 49,
    ).map((goal) => goal.task);
    expect(goals(2), contains(ObjectiveTask.queueWorker));
    expect(goals(3), isNot(contains(ObjectiveTask.queueWorker)));
  });

  testWidgets('a newly occupied site names the precise tile at zero progress', (
    tester,
  ) async {
    final player = _player(
      victory: _victory(
        progress: const [
          MapObjectiveProgressView(
            objectiveId: 'ruin',
            status: MapObjectiveStatusView.holding,
            controllerPlayerId: _actor,
            holdTurns: 0,
          ),
        ],
      ),
    );
    await _show(tester, player);
    await tester.tap(find.byKey(_trigger));
    await tester.pumpAndSettle();
    final title = tester
        .element(find.byKey(_trigger))
        .aonwL10n
        .objectiveType('ruins');
    expect(find.text('$title · (2, 3)'), findsOneWidget);
    expect(find.text('0/4'), findsOneWidget);
  });
}

part of 'objective_overlay_test.dart';

void objectiveGoldenTests() {
  group('objective panel regression images', () {
    setUpAll(() async {
      for (final font in [
        ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
        ('Lato', 'assets/fonts/Lato-Regular.ttf'),
        ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      ]) {
        await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
      }
    });
    testWidgets(
      'opening goals without map sites fit the phone panel beside the rail',
      (tester) async {
        await _setViewport(tester, const Size(390, 844));
        await tester.pumpWidget(
          LocalizedTestApp(
            theme: AonwTheme.dark,
            locale: const Locale('pl'),
            home: Scaffold(
              body: _ObjectiveHarness(
                active: _openingGoals,
                objectives: const [],
                outcome: _ongoing(),
              ),
            ),
          ),
        );
        await tester.tap(find.byKey(const ValueKey('open-objectives')));
        await tester.pumpAndSettle();
        final panel = find.byKey(const ValueKey('active-objectives-panel'));
        expect(tester.getRect(panel), const Rect.fromLTWH(64, 86, 286, 406));
        final strings = tester.element(panel).aonwL10n;
        expect(find.text(strings.objectivesEmpty), findsNothing);
        expect(find.text(strings.objectivesAuthoredRules), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    for (final sample in [
      (name: 'phone', size: const Size(390, 844), locale: const Locale('pl')),
      (name: 'tablet', size: const Size(1024, 768), locale: const Locale('de')),
      (
        name: 'desktop',
        size: const Size(1440, 900),
        locale: const Locale('en'),
      ),
    ]) {
      testWidgets('objectives golden ${sample.name}', (tester) async {
        await _setViewport(tester, sample.size);
        await tester.pumpWidget(
          LocalizedTestApp(
            theme: AonwTheme.dark,
            locale: sample.locale,
            home: Scaffold(
              body: RepaintBoundary(
                key: const ValueKey('objective-golden'),
                child: _ObjectiveHarness(
                  active: _openingGoals,
                  progress: [
                    for (final kind in MapObjectiveType.values)
                      MapObjectiveProgressView(
                        status: kind.index.isEven
                            ? MapObjectiveStatusView.holding
                            : MapObjectiveStatusView.unknown,
                        objectiveId: kind.name,
                        controllerPlayerId: kind.index.isEven
                            ? 'player-1'
                            : null,
                        holdTurns: kind.index.isEven ? 3 : 0,
                      ),
                  ],
                  playerNames: const {'player-1': 'Aleksandra'},
                  objectives: [
                    for (final kind in MapObjectiveType.values)
                      MapObjectiveView(
                        id: kind.name,
                        type: kind,
                        coordinate: (col: 2 + kind.index, row: 3),
                        requiredHoldTurns: 4,
                        victoryPoints: 7,
                        goldPerTurn: 2,
                      ),
                  ],
                  outcome: _ongoing(),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byKey(const ValueKey('open-objectives')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final rows = tester.widgetList<ActiveObjectiveRow>(
          find.byType(ActiveObjectiveRow),
        );
        final priority = tester.widget<ActiveObjectiveOverview>(
          find.byType(ActiveObjectiveOverview),
        );
        expect(rows, hasLength(3));
        expect(priority.objective, same(rows.first.objective));
        final panel = tester.getRect(
          find.byKey(const ValueKey('active-objectives-panel')),
        );
        final phone = sample.name == 'phone';
        expect(
          panel.topLeft,
          phone ? const Offset(64, 86) : const Offset(68, 70),
        );
        expect(panel.width, phone ? 286 : 292);
        expect(panel.right, lessThanOrEqualTo(sample.size.width));
        await expectLater(
          find.byKey(const ValueKey('objective-golden')),
          matchesGoldenFile('goldens/objectives_${sample.name}.png'),
        );
      });
    }
  });
}

const _openingGoals = [
  ActiveObjective(ObjectiveTask.chooseResearch, 0, 1),
  ActiveObjective(ObjectiveTask.foundCapital, 0, 1),
  ActiveObjective(ObjectiveTask.exploreNearby, 8, 28),
];

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

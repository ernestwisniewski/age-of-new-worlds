part of 'research_overlay_test.dart';

void researchEtaCases() {
  testWidgets('option without ETA does not borrow recommendation estimate', (
    tester,
  ) async {
    await tester.pumpWidget(
      _treeApp(_etaOptions(agricultureTurns: null), (_) {}, language: 'en'),
    );
    final card = find.byKey(const ValueKey(('research-option', 'agriculture')));
    expect(card, findsOneWidget);
    expect(
      find.descendant(
        of: card,
        matching: find.textContaining('Estimated turns:'),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('catalog and active summary show ETA outside recommendations', (
    tester,
  ) async {
    const size = Size(1440, 900);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final selected = <TechnologyIdView>[];
    await tester.pumpWidget(
      _treeApp(
        _etaOptions(),
        selected.add,
        size: size,
        language: 'en',
        scale: 1,
      ),
    );
    expect(find.text('Estimated turns: 17'), findsOneWidget);
    expect(
      find.text('Active technology: Fishing · Estimated turns: 29'),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('research-recommendations-mode')),
    );
    await tester.pumpAndSettle();
    final hunting = find.byKey(const ValueKey(('research-option', 'hunting')));
    await tester.ensureVisible(hunting);
    expect(
      find.descendant(of: hunting, matching: find.text('Estimated turns: 43')),
      findsOneWidget,
    );
    final fishing = find.byKey(const ValueKey(('research-option', 'fishing')));
    expect(
      find.descendant(of: fishing, matching: find.text('Estimated turns: 29')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<AonwButton>(
            find.byKey(const ValueKey(('select-technology', 'fishing'))),
          )
          .onPressed,
      isNull,
    );
    final choose = find.byKey(const ValueKey(('select-technology', 'hunting')));
    await tester.ensureVisible(choose);
    await tester.tap(choose);
    expect(selected, [TechnologyIdView.hunting]);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'graph and details refresh engine ETA and remove absent forecasts',
    (tester) async {
      const size = Size(390, 844);
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final selected = <TechnologyIdView>[];
      Widget app(ResearchOptionsView options) =>
          _treeApp(options, selected.add, size: size, language: 'en', scale: 2);
      await tester.pumpWidget(app(_etaOptions()));
      await tester.tap(find.byKey(const ValueKey('research-view-mode')));
      await tester.pumpAndSettle();
      final node = find.byKey(
        const ValueKey(('research-tree-node', 'hunting')),
      );
      await tester.ensureVisible(node);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: node, matching: find.text('Estimated turns: 43')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(node);
      await tester.pumpAndSettle();
      final details = find.byKey(
        const ValueKey(('research-option', 'hunting')),
      );
      expect(
        find.descendant(of: details, matching: find.text('3/90 • 43 turns')),
        findsOneWidget,
      );
      await tester.pumpWidget(app(_etaOptions(revision: 1, huntingTurns: 5)));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: details, matching: find.text('3/90 • 5 turns')),
        findsOneWidget,
      );
      await tester.pumpWidget(
        app(_etaOptions(revision: 2, huntingTurns: null, activeTurns: null)),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: details, matching: find.textContaining('3/90 •')),
        findsNothing,
      );
      expect(
        find.descendant(of: details, matching: find.text('no progress')),
        findsOneWidget,
      );
      expect(find.text('Active technology: Fishing'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: node,
          matching: find.textContaining('Estimated turns:'),
        ),
        findsNothing,
      );
      expect(selected, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}

ResearchOptionsView _etaOptions({
  int revision = 0,
  int? agricultureTurns = 17,
  int? huntingTurns = 43,
  int? activeTurns = 29,
}) {
  final base = testResearchOptionsView(revision: revision);
  final turns = <TechnologyIdView, int?>{
    TechnologyIdView.agriculture: agricultureTurns,
    TechnologyIdView.woodworking: 9,
    TechnologyIdView.mining: 7,
    TechnologyIdView.hunting: huntingTurns,
    TechnologyIdView.fishing: activeTurns,
  };
  return ResearchOptionsView(
    stamp: base.stamp,
    playerId: base.playerId,
    activeTechnology: TechnologyIdView.fishing,
    scienceOverflow: 0,
    scienceYield: ScienceYieldBreakdownView(
      total: 5,
      byCityId: const {'preview-city': 5},
      sources: const [
        ScienceYieldSourceView(
          cityId: 'preview-city',
          amount: 5,
          kind: ScienceYieldSourceKindView.cityScience,
        ),
      ],
    ),
    options: [
      for (final entry in turns.entries)
        ResearchOptionView(
          era: PlayerTechnologyEraView.foundation,
          technology: entry.key,
          availability: entry.key == TechnologyIdView.fishing
              ? TechnologyAvailabilityView.active
              : TechnologyAvailabilityView.available,
          effectiveCost: 90,
          progress: 3,
          turnsRemaining: entry.value,
          boostDiscountBasisPoints: 0,
          prerequisites: [],
          blockedBy: [],
          unlocks: [],
        ),
    ],
    recommendations: [
      for (final technology in turns.keys.take(3))
        ResearchRecommendationView(
          technology: technology,
          catalogColumn: technology == TechnologyIdView.woodworking ? 1 : 0,
          catalogRow: technology == TechnologyIdView.agriculture ? 0 : 4,
          score: 100 - technology.index,
          turnsRemaining: technology == TechnologyIdView.agriculture
              ? 17
              : turns[technology],
          reasons: [],
        ),
    ],
  );
}

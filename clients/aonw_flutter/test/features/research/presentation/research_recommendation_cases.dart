part of 'research_overlay_test.dart';

void researchRecommendationCases() {
  testWidgets('panel ranks three cards and preserves ETA and selection', (
    tester,
  ) async {
    final selected = <TechnologyIdView>[];
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _treeApp(_recommendedOptions(), selected.add, language: 'en', scale: 1),
    );
    expect(
      find.byKey(const ValueKey('research-recommendations')),
      findsOneWidget,
    );
    final title = find.text('Mining');
    final estimate = find.text('17 turns');
    final reason = find.text(
      'New tile improvements quickly turn resources into yield.',
    );
    expect(
      tester.widget<Text>(title).style!.fontSize,
      greaterThanOrEqualTo(14),
    );
    expect(
      tester.widget<Text>(estimate).style!.fontSize,
      greaterThanOrEqualTo(14),
    );
    expect(
      tester.getBottomLeft(title).dy,
      lessThan(tester.getTopLeft(estimate).dy),
    );
    expect(
      tester.getBottomLeft(estimate).dy,
      lessThan(tester.getTopLeft(reason).dy),
    );
    final cards = tester.widgetList<Card>(find.byType(Card)).toList();
    expect(cards.map((card) => card.key), [
      const ValueKey(('research-option', 'mining')),
      const ValueKey(('research-option', 'fishing')),
      const ValueKey(('research-option', 'agriculture')),
    ]);
    final centers = ['mining', 'fishing', 'agriculture'].map(
      (id) =>
          tester.getCenter(find.byKey(ValueKey(('select-technology', id)))).dy,
    );
    expect(centers.toSet(), hasLength(1));
    await tester.tap(
      find.byKey(const ValueKey('research-recommendations-mode')),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('research-options')), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('research-recommendations-mode')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('research-view-mode')));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(
      find.byKey(const ValueKey('research-recommendations')),
      findsOneWidget,
    );
    expect(selected, isEmpty);
    await tester.tap(
      find.byKey(const ValueKey(('select-technology', 'mining'))),
    );
    expect(selected, [TechnologyIdView.mining]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a recommended unlock returns to its card without selecting it', (
    tester,
  ) async {
    const size = Size(390, 844);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final commands = <TechnologyIdView>[];
    await tester.pumpWidget(
      _treeApp(_recommendedOptions(), commands.add, size: size, language: 'en'),
    );
    final entry = _unlockButton(_unlockSamples[3]);
    await tester.ensureVisible(entry);
    await tester.pumpAndSettle();
    final focus = tester.widget<TextButton>(entry).focusNode!;
    expect(tester.getSize(entry).height, greaterThanOrEqualTo(48));
    await tester.tap(entry);
    await tester.pumpAndSettle();
    final details = tester.widget<ResearchUnlockDetails>(
      find.byType(ResearchUnlockDetails),
    );
    expect(details.unlock.target, 'farm');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(ResearchUnlockDetails), findsNothing);
    expect(focus.hasFocus, isTrue);
    expect(entry.hitTestable(), findsOneWidget);
    expect(commands, isEmpty);
  });

  for (final sample in [
    (size: const Size(390, 844), language: 'pl', scale: 1.3),
    (size: const Size(1024, 768), language: 'de', scale: 1.0),
    (size: const Size(1440, 900), language: 'en', scale: 1.0),
  ]) {
    testWidgets('recommendations golden ${sample.language}', (tester) async {
      await tester.binding.setSurfaceSize(sample.size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _treeApp(
          _recommendedOptions(),
          (_) {},
          size: sample.size,
          language: sample.language,
          scale: sample.scale,
        ),
      );
      await tester.pumpAndSettle();
      await preloadPanelOrnaments(tester);
      await expectLater(
        find.byKey(const ValueKey('tree-golden')),
        matchesGoldenFile('goldens/recommendations_${sample.language}.png'),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'recommendation inspection cannot select during a pending command',
    (tester) async {
      final commands = <TechnologyIdView>[];
      await tester.pumpWidget(
        _treeApp(_recommendedOptions(), commands.add, pending: true),
      );
      await tester.pump();
      final card = find.byKey(const ValueKey(('inspect-technology', 'mining')));
      await tester.ensureVisible(card);
      await tester.pump();
      await tester.tap(card);
      await tester.pump();
      final action = find.byKey(const ValueKey(('select-detail', 'mining')));
      expect(tester.widget<AonwButton>(action).onPressed, isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(action, findsNothing);
      expect(
        find.byKey(const ValueKey('research-recommendations')),
        findsOneWidget,
      );
      expect(commands, isEmpty);
    },
  );

  for (final language in ['pl', 'en', 'de', 'fr', 'es', 'nl']) {
    testWidgets('recommendations at 200 percent in $language', (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (final size in const [
        Size(390, 844),
        Size(667, 375),
        Size(740, 360),
      ]) {
        await tester.binding.setSurfaceSize(size);
        await tester.pumpWidget(
          _treeApp(
            _recommendedOptions(),
            (_) {},
            size: size,
            language: language,
            scale: 2,
            pending: true,
          ),
        );
        await tester.pump();
        final select = find.byKey(
          const ValueKey(('select-technology', 'mining')),
        );
        await tester.ensureVisible(select);
        await tester.pump();
        expect(tester.widget<AonwButton>(select).onPressed, isNull);
        expect(tester.takeException(), isNull);
      }
    });
  }
}

ResearchOptionsView _recommendedOptions() {
  const improvement = TechnologyUnlockKindView.improvement;
  final base = testResearchOptionsView(
    turnsRemaining: {
      TechnologyIdView.mining: 17,
      TechnologyIdView.agriculture: 2,
    },
  );
  return ResearchOptionsView(
    stamp: base.stamp,
    playerId: base.playerId,
    activeTechnology: null,
    scienceOverflow: base.scienceOverflow,
    scienceYield: ScienceYieldBreakdownView(
      total: 2,
      byCityId: const {'city': 2},
      sources: const [],
    ),
    options: [
      for (final option in base.options)
        switch (option.technology) {
          TechnologyIdView.agriculture => _branchOption(
            option.technology,
            option.era,
            6,
            [],
            [
              (improvement, 'farm'),
              (improvement, 'riverFarm'),
              (improvement, 'orchard'),
            ],
            availability: option.availability,
            progress: 2,
            turns: option.turnsRemaining,
          ),
          TechnologyIdView.mining => _branchOption(
            option.technology,
            option.era,
            34,
            [],
            [(improvement, 'mine')],
            availability: option.availability,
            turns: option.turnsRemaining,
          ),
          TechnologyIdView.fishing => _branchOption(
            option.technology,
            PlayerTechnologyEraView.settlement,
            6,
            [],
            [(improvement, 'fishingBoats')],
            availability: option.availability,
          ),
          _ => option,
        },
    ],
    recommendations: [
      ResearchRecommendationView(
        technology: TechnologyIdView.woodworking,
        catalogColumn: 1,
        catalogRow: 4,
        score: 40,
        turnsRemaining: null,
        reasons: [ResearchRecommendationReasonView.workerYields],
      ),
      ResearchRecommendationView(
        technology: TechnologyIdView.mining,
        catalogColumn: 0,
        catalogRow: 4,
        score: 90,
        turnsRemaining: 17,
        reasons: [ResearchRecommendationReasonView.workerYields],
      ),
      ResearchRecommendationView(
        technology: TechnologyIdView.fishing,
        catalogColumn: 1,
        catalogRow: 9,
        score: 80,
        turnsRemaining: null,
        reasons: [ResearchRecommendationReasonView.unlocks],
      ),
      ResearchRecommendationView(
        technology: TechnologyIdView.agriculture,
        catalogColumn: 0,
        catalogRow: 0,
        score: 70,
        turnsRemaining: 2,
        reasons: [ResearchRecommendationReasonView.nearCompletion],
      ),
    ],
  );
}

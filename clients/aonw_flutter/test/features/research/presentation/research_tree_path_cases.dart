part of 'research_overlay_test.dart';

void researchTreePathCases() {
  testWidgets('selected path shows researched, active and blocked states', (
    tester,
  ) async {
    const size = Size(1440, 1100);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final commands = <TechnologyIdView>[];
    await tester.pumpWidget(
      _treeApp(
        _pathOptions(),
        commands.add,
        size: size,
        language: 'en',
        scale: 1,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('research-view-mode')));
    await tester.pumpAndSettle();
    final target = find.byKey(
      const ValueKey(('research-tree-node', 'engineering')),
    );
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(find.text('• Blocked by: Woodworking'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('RESEARCHED'), findsNWidgets(2));
    expect(find.text('ACTIVE'), findsOneWidget);
    expect(find.text('Blocked by: Woodworking'), findsOneWidget);
    expect(find.byTooltip('Blocked by technology'), findsOneWidget);
    expect(
      tester.widget<ResearchTree>(find.byType(ResearchTree)).pathTarget,
      TechnologyIdView.engineering,
    );
    for (final id in ['agriculture', 'mining', 'engineering']) {
      expect(
        tester
            .widget<TextButton>(
              find.byKey(ValueKey(('research-tree-select', id))),
            )
            .onPressed,
        isNull,
      );
    }
    await preloadPanelOrnaments(tester);
    await expectLater(
      find.byKey(const ValueKey('tree-golden')),
      matchesGoldenFile('goldens/tree_selected_path.png'),
    );
    expect(commands, isEmpty);
    expect(tester.takeException(), isNull);
  });
}

ResearchOptionsView _pathOptions() => _treeOptions(
  active: TechnologyIdView.mining,
  optionList: [
    _pathOption(
      TechnologyIdView.agriculture,
      TechnologyAvailabilityView.unlocked,
      [],
    ),
    _pathOption(TechnologyIdView.mining, TechnologyAvailabilityView.active, [
      TechnologyIdView.agriculture,
    ]),
    _pathOption(
      TechnologyIdView.engineering,
      TechnologyAvailabilityView.lockedByTechnology,
      [TechnologyIdView.mining],
      blockedBy: [TechnologyIdView.woodworking],
    ),
    _pathOption(
      TechnologyIdView.woodworking,
      TechnologyAvailabilityView.unlocked,
      [],
    ),
  ],
);

ResearchOptionView _pathOption(
  TechnologyIdView id,
  TechnologyAvailabilityView availability,
  List<TechnologyIdView> prerequisites, {
  List<TechnologyIdView> blockedBy = const [],
}) => ResearchOptionView(
  era: PlayerTechnologyEraView.foundation,
  technology: id,
  availability: availability,
  effectiveCost: 12,
  progress: availability == TechnologyAvailabilityView.unlocked ? 12 : 6,
  boostDiscountBasisPoints: 0,
  prerequisites: prerequisites,
  blockedBy: blockedBy,
  unlocks: [],
);

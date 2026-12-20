part of 'research_overlay_test.dart';

const _unlockSamples = [
  TechnologyUnlockView(
    kind: TechnologyUnlockKindView.building,
    target: 'granary',
  ),
  TechnologyUnlockView(kind: TechnologyUnlockKindView.unit, target: 'warrior'),
  TechnologyUnlockView(
    kind: TechnologyUnlockKindView.wonder,
    target: 'greatLibrary',
  ),
  TechnologyUnlockView(
    kind: TechnologyUnlockKindView.improvement,
    target: 'farm',
  ),
  TechnologyUnlockView(
    kind: TechnologyUnlockKindView.resourceVisibility,
    target: 'iron',
  ),
];

void researchUnlockCases() {
  testWidgets(
    'every unlock opens without a city and restores catalog scroll and focus',
    (tester) async {
      const size = Size(390, 844);
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final commands = <TechnologyIdView>[];
      await tester.pumpWidget(
        _treeApp(_unlockOptions(), commands.add, size: size, language: 'en'),
      );
      for (final unlock in _unlockSamples) {
        final button = _unlockButton(unlock);
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        final focus = tester.widget<AonwButton>(button).focusNode!;
        focus.requestFocus();
        await tester.pump();
        final before = _unlockCatalogScroll(tester).pixels;
        await tester.tap(button);
        await tester.pumpAndSettle();
        final details = tester.widget<ResearchUnlockDetails>(
          find.byType(ResearchUnlockDetails),
        );
        expect(details.unlock.target, unlock.target);
        expect(details.source.technology, TechnologyIdView.agriculture);
        final portrait = find.descendant(
          of: find.byType(ResearchUnlockDetails),
          matching: find.byType(ResearchUnlockPortrait),
        );
        expect(
          tester.getSize(portrait),
          Size.square(unlock.kind == TechnologyUnlockKindView.unit ? 30 : 50),
        );
        expect(find.text('REQUIREMENTS'), findsOneWidget);
        expect(find.text('Unlocked by: Agriculture'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('close-research-unlock')));
        await tester.pumpAndSettle();
        expect(find.byType(ResearchUnlockDetails), findsNothing);
        expect(_unlockCatalogScroll(tester).pixels, before);
        expect(focus.hasFocus, isTrue);
      }
      expect(commands, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  _unlockTreeCases();
  _unlockRefreshCases();
  _unlockGuardCases();
  _unlockGamepadCases();
}

void _unlockTreeCases() {
  testWidgets('unlock Escape returns to technology details before the tree', (
    tester,
  ) async {
    await tester.pumpWidget(_treeApp(_unlockOptions(), (_) {}));
    await tester.tap(find.byKey(const ValueKey('research-view-mode')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey(('research-tree-node', 'agriculture'))),
    );
    await tester.pumpAndSettle();
    final button = _unlockButton(_unlockSamples.last);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    final focus = tester.widget<InkWell>(button).focusNode!;
    final scroll = tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byKey(
                  const PageStorageKey((
                    'research-tree-details',
                    TechnologyIdView.agriculture,
                  )),
                ),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    final before = scroll.pixels;
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(ResearchUnlockDetails), findsNothing);
    expect(scroll.pixels, before);
    expect(focus.hasFocus, isTrue);
    expect(
      find.byKey(
        const PageStorageKey((
          'research-tree-details',
          TechnologyIdView.agriculture,
        )),
      ),
      findsOneWidget,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(ResearchTree), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _unlockRefreshCases() {
  testWidgets(
    'unlock inspection uses fresh options and clears on recipient or catalog change',
    (tester) async {
      await tester.pumpWidget(
        _treeApp(_unlockOptions(), (_) {}, language: 'en'),
      );
      await tester.tap(_unlockButton(_unlockSamples.first));
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _treeApp(_unlockOptions(revision: 1), (_) {}, language: 'en'),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ResearchUnlockDetails>(find.byType(ResearchUnlockDetails))
            .source
            .progress,
        4,
      );
      await tester.pumpWidget(
        _treeApp(
          _unlockOptions(revision: 2, unlocks: []),
          (_) {},
          language: 'en',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ResearchUnlockDetails), findsNothing);
      await tester.pumpWidget(
        _treeApp(_unlockOptions(revision: 3), (_) {}, language: 'en'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ResearchUnlockDetails), findsNothing);
      await tester.tap(_unlockButton(_unlockSamples.first));
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _treeApp(_unlockOptions(player: 'next-player'), (_) {}, language: 'en'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ResearchUnlockDetails), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'loading restores current unlock inspection and its return target',
    (tester) async {
      const size = Size(390, 844);
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(_treeApp(_unlockOptions(), (_) {}, size: size));
      final button = _unlockButton(_unlockSamples.last);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      final offset = _unlockCatalogScroll(tester).pixels;
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _treeApp(_unlockOptions(), (_) {}, loading: true, size: size),
      );
      await tester.pump();
      expect(find.byType(ResearchUnlockDetails), findsNothing);
      await tester.pumpWidget(
        _treeApp(_unlockOptions(revision: 1), (_) {}, size: size),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ResearchUnlockDetails>(find.byType(ResearchUnlockDetails))
            .source
            .progress,
        4,
      );
      await tester.tap(find.byKey(const ValueKey('close-research-unlock')));
      await tester.pumpAndSettle();
      expect(_unlockCatalogScroll(tester).pixels, offset);
      expect(tester.widget<AonwButton>(button).focusNode!.hasFocus, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}

void _unlockGamepadCases() {
  testWidgets('gamepad cancel returns from unlock to its browser and focus', (
    tester,
  ) async {
    var returnedToMap = 0;
    final navigation = MapGamepadNavigation(
      onOwnerChanged: () {},
      returnToMap: () => returnedToMap++,
    );
    addTearDown(navigation.dispose);
    await tester.pumpWidget(
      MapGamepadNavigationScope(
        navigation: navigation,
        child: _treeApp(_unlockOptions(), (_) {}),
      ),
    );
    final button = _unlockButton(_unlockSamples.first);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(navigation.handleCommand(MapInputCommand.cancel), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(ResearchUnlockDetails), findsNothing);
    expect(tester.widget<AonwButton>(button).focusNode!.hasFocus, isTrue);
    expect(
      navigation.highlighted,
      same(tester.widget<AonwButton>(button).focusNode),
    );
    expect(returnedToMap, 0);
    expect(navigation.handleCommand(MapInputCommand.activate), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(ResearchUnlockDetails), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _unlockGuardCases() {
  for (final guard in ['pending', 'readOnly']) {
    testWidgets('unlock inspection is read only with $guard', (tester) async {
      final commands = <TechnologyIdView>[];
      await tester.pumpWidget(
        _treeApp(
          _unlockOptions(),
          commands.add,
          pending: guard == 'pending',
          readOnly: guard == 'readOnly',
        ),
      );
      final button = _unlockButton(_unlockSamples.first);
      await tester.ensureVisible(button);
      await tester.pump();
      await tester.tap(button);
      await tester.pump();
      expect(find.byType(ResearchUnlockDetails), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('close-research-unlock')));
      await tester.pump();
      expect(
        tester
            .widget<AonwButton>(
              find.byKey(const ValueKey(('select-technology', 'agriculture'))),
            )
            .onPressed,
        isNull,
      );
      expect(commands, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }
}

Finder _unlockButton(TechnologyUnlockView unlock) => find.byKey(
  ValueKey((
    'research-unlock',
    TechnologyIdView.agriculture,
    unlock.kind,
    unlock.target,
  )),
);

ScrollPosition _unlockCatalogScroll(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(const ValueKey('research-options')),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

ResearchOptionsView _unlockOptions({
  int revision = 0,
  String player = 'preview-player',
  List<TechnologyUnlockView> unlocks = _unlockSamples,
}) => _treeOptions(
  player: player,
  stamp: SessionStampView(
    revision: revision,
    stateDigest: 'digest-$revision',
    mapHash: 'map',
    rulesetHash: 'ruleset',
  ),
  optionList: [
    ResearchOptionView(
      era: PlayerTechnologyEraView.foundation,
      technology: TechnologyIdView.agriculture,
      availability: TechnologyAvailabilityView.available,
      effectiveCost: 12,
      progress: 3 + revision,
      boostDiscountBasisPoints: 0,
      prerequisites: [],
      blockedBy: [],
      unlocks: unlocks,
    ),
  ],
);

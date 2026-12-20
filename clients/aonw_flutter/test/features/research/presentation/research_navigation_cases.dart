part of 'research_overlay_test.dart';

void researchNavigationCases() {
  _refreshNavigationCases();
  _isolationNavigationCases();
  _selectionNavigationCases();
}

void _refreshNavigationCases() {
  testWidgets(
    'refresh preserves tree mode, selection and both scroll offsets',
    (tester) async {
      const size = Size(390, 844);
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final options = _navigationOptions();
      await tester.pumpWidget(_treeApp(options, (_) {}, size: size));
      await tester.tap(find.byKey(const ValueKey('research-view-mode')));
      await tester.pumpAndSettle();
      final horizontal = _treeScroll(tester, Axis.horizontal);
      final vertical = _treeScroll(tester, Axis.vertical);
      horizontal.jumpTo(80);
      vertical.jumpTo(70);
      await tester.pumpAndSettle();
      final horizontalOffset = horizontal.pixels;
      final verticalOffset = vertical.pixels;
      expect(horizontalOffset, greaterThan(0));
      expect(verticalOffset, greaterThan(0));
      await tester.pumpWidget(
        _treeApp(_navigationOptions(revision: 1), (_) {}, size: size),
      );
      await tester.pumpAndSettle();
      expect(_treeScroll(tester, Axis.horizontal).pixels, horizontalOffset);
      expect(_treeScroll(tester, Axis.vertical).pixels, verticalOffset);

      final selected = find.byKey(
        const ValueKey(('research-tree-node', 'agriculture')),
      );
      await tester.ensureVisible(selected);
      await tester.pumpAndSettle();
      await tester.tap(selected);
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _treeApp(options, (_) {}, size: size, loading: true),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('research-options')), findsNothing);
      expect(find.textContaining('Landwirtschaft'), findsNothing);
      await tester.pumpWidget(
        _treeApp(_navigationOptions(revision: 2), (_) {}, size: size),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(
          const PageStorageKey((
            'research-tree-details',
            TechnologyIdView.agriculture,
          )),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey(('research-option', 'agriculture'))),
          matching: find.text('7/12'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('loading refresh restores the catalog scroll without old data', (
    tester,
  ) async {
    await tester.pumpWidget(_treeApp(_options(), (_) {}));
    final catalog = find.byKey(const ValueKey('research-options'));
    await tester.drag(catalog, const Offset(0, -500));
    await tester.pumpAndSettle();
    final before = tester
        .state<ScrollableState>(
          find.descendant(of: catalog, matching: find.byType(Scrollable)).first,
        )
        .position
        .pixels;
    expect(before, greaterThan(0));
    await tester.pumpWidget(_treeApp(_options(), (_) {}, loading: true));
    await tester.pump();
    expect(catalog, findsNothing);
    await tester.pumpWidget(_treeApp(_options(), (_) {}));
    await tester.pumpAndSettle();
    expect(
      tester
          .state<ScrollableState>(
            find
                .descendant(of: catalog, matching: find.byType(Scrollable))
                .first,
          )
          .position
          .pixels,
      before,
    );
  });
}

void _isolationNavigationCases() {
  for (final change in ['recipient', 'map', 'ruleset', 'session']) {
    testWidgets('$change change clears private research navigation', (
      tester,
    ) async {
      await tester.pumpWidget(_treeApp(_navigationOptions(), (_) {}));
      await tester.tap(find.byKey(const ValueKey('research-view-mode')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey(('research-tree-node', 'agriculture'))),
      );
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _treeApp(_navigationOptions(), (_) {}, loading: true),
      );
      await tester.pump();
      await tester.pumpWidget(
        _treeApp(
          _navigationOptions(
            player: change == 'recipient' ? 'next-player' : 'preview-player',
            map: change == 'map' ? 'next-map' : 'map',
            ruleset: change == 'ruleset' ? 'next-ruleset' : 'ruleset',
          ),
          (_) {},
          session: change == 'session' ? 'next-session' : 'test-session',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('research-options')), findsOneWidget);
      expect(
        find.byKey(const PageStorageKey('research-tree-horizontal')),
        findsNothing,
      );
      expect(
        find.byKey(
          const PageStorageKey((
            'research-tree-details',
            TechnologyIdView.agriculture,
          )),
        ),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey('research-view-mode')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<ResearchTree>(find.byType(ResearchTree)).pathTarget,
        isNull,
      );
      expect(_treeScroll(tester, Axis.horizontal).pixels, 0);
      expect(_treeScroll(tester, Axis.vertical).pixels, 0);
    });
  }
}

void _selectionNavigationCases() {
  testWidgets('removed selection stays cleared if the option returns', (
    tester,
  ) async {
    await tester.pumpWidget(_treeApp(_treeOptions(), (_) {}));
    await tester.tap(find.byKey(const ValueKey('research-view-mode')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey(('research-tree-node', 'agriculture'))),
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      _treeApp(
        _treeOptions(
          optionList: [_treeOption(TechnologyIdView.woodworking, [])],
        ),
        (_) {},
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(_treeApp(_treeOptions(), (_) {}));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const PageStorageKey('research-tree-horizontal')),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const PageStorageKey((
          'research-tree-details',
          TechnologyIdView.agriculture,
        )),
      ),
      findsNothing,
    );
    expect(
      tester.widget<ResearchTree>(find.byType(ResearchTree)).pathTarget,
      isNull,
    );
  });

  for (final guard in ['pending', 'readOnly']) {
    testWidgets('preserved details obey updated $guard guard', (tester) async {
      final commands = <TechnologyIdView>[];
      await tester.pumpWidget(_treeApp(_navigationOptions(), commands.add));
      await tester.tap(find.byKey(const ValueKey('research-view-mode')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey(('research-tree-node', 'agriculture'))),
      );
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _treeApp(
          _navigationOptions(revision: 1),
          commands.add,
          pending: guard == 'pending',
          readOnly: guard == 'readOnly',
        ),
      );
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
    });
  }
}

ScrollPosition _treeScroll(WidgetTester tester, Axis axis) {
  final scroll = find.byKey(
    PageStorageKey(
      'research-tree-${axis == Axis.horizontal ? 'horizontal' : 'vertical'}',
    ),
  );
  return tester
      .state<ScrollableState>(
        find.descendant(of: scroll, matching: find.byType(Scrollable)).first,
      )
      .position;
}

ResearchOptionsView _navigationOptions({
  int revision = 0,
  String player = 'preview-player',
  String map = 'map',
  String ruleset = 'ruleset',
}) => _treeOptions(
  player: player,
  stamp: SessionStampView(
    revision: revision,
    stateDigest: 'digest-$revision',
    mapHash: map,
    rulesetHash: ruleset,
  ),
  optionList: [
    for (final id in TechnologyIdView.values.take(14))
      id == TechnologyIdView.agriculture
          ? ResearchOptionView(
              era: PlayerTechnologyEraView.foundation,
              technology: id,
              availability: TechnologyAvailabilityView.available,
              effectiveCost: 12,
              progress: 5 + revision,
              boostDiscountBasisPoints: 0,
              prerequisites: [],
              blockedBy: [],
              unlocks: [],
            )
          : _treeOption(
              id,
              id.index < 12 ? [] : [TechnologyIdView.agriculture],
            ),
  ],
);

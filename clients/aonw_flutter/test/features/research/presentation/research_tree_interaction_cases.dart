part of 'research_overlay_test.dart';

void researchTreeInteractionCases() {
  test(
    'dependency path includes only supplied ancestors and is cycle safe',
    () {
      final path = ResearchTreePath(
        _treeOptions().options,
        TechnologyIdView.fishing,
      );
      expect(path.contains(TechnologyIdView.fishing), isTrue);
      expect(path.contains(TechnologyIdView.agriculture), isTrue);
      expect(path.contains(TechnologyIdView.woodworking), isTrue);
      expect(path.contains(TechnologyIdView.hunting), isFalse);
      expect(
        path.connects(TechnologyIdView.mining, TechnologyIdView.fishing),
        isTrue,
      );
      expect(
        path.connects(TechnologyIdView.mining, TechnologyIdView.hunting),
        isFalse,
      );
      final cycle = ResearchTreePath([
        _treeOption(TechnologyIdView.agriculture, [TechnologyIdView.mining]),
        _treeOption(TechnologyIdView.mining, [TechnologyIdView.agriculture]),
      ], TechnologyIdView.agriculture);
      expect(cycle.contains(TechnologyIdView.mining), isTrue);
    },
  );

  testWidgets(
    'graph inspection and research CTA have separate semantics and effects',
    (tester) async {
      final commands = <TechnologyIdView>[];
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          _treeApp(_treeOptions(), commands.add, language: 'en'),
        );
        await tester.tap(find.byKey(const ValueKey('research-view-mode')));
        await tester.pumpAndSettle();
        final action = find.byKey(
          const ValueKey(('research-tree-select', 'agriculture')),
        );
        final inspection = find.byKey(
          const ValueKey(('research-tree-node', 'agriculture')),
        );
        expect(find.descendant(of: inspection, matching: action), findsNothing);
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        expect(tester.getSemantics(action).label, contains('Agriculture'));
        expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
        final style = tester.widget<TextButton>(action).style!;
        final ink = style.foregroundColor!.resolve({})!.computeLuminance();
        final fill = style.backgroundColor!.resolve({})!.computeLuminance();
        expect((fill + .05) / (ink + .05), greaterThanOrEqualTo(4.5));
        expect(
          style.textStyle!.resolve({})!.fontSize,
          greaterThanOrEqualTo(14),
        );
        await tester.tap(action);
        expect(commands, [TechnologyIdView.agriculture]);
        expect(
          tester.widget<ResearchTree>(find.byType(ResearchTree)).pathTarget,
          isNull,
        );
        await tester.ensureVisible(inspection);
        await tester.pumpAndSettle();
        await tester.tap(inspection);
        await tester.pumpAndSettle();
        expect(commands, [TechnologyIdView.agriculture]);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(
          tester.widget<ResearchTree>(find.byType(ResearchTree)).pathTarget,
          TechnologyIdView.agriculture,
        );
        expect(
          find.byKey(const ValueKey('research-locate-selection')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    },
  );

  _researchTreeBoardCases();
  _researchTreeGuardCases();
  _researchTreeLocateCases();
  _researchTreeEstimateCases();
}

void _researchTreeGuardCases() {
  for (final guard in ['pending', 'readOnly']) {
    testWidgets('graph CTA observes refreshed $guard and unavailable guards', (
      tester,
    ) async {
      final commands = <TechnologyIdView>[];
      await tester.pumpWidget(_treeApp(_treeOptions(), commands.add));
      await tester.tap(find.byKey(const ValueKey('research-view-mode')));
      await tester.pumpAndSettle();
      for (final technology in ['agriculture', 'woodworking']) {
        final button = tester.widget<TextButton>(
          find.byKey(ValueKey(('research-tree-select', technology))),
        );
        expect(button.onPressed != null, technology == 'agriculture');
      }
      await tester.pumpWidget(
        _treeApp(
          _treeOptions(),
          commands.add,
          pending: guard == 'pending',
          readOnly: guard == 'readOnly',
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        tester
            .widget<ResearchOverlay>(find.byType(ResearchOverlay))
            .state
            .commandPending,
        guard == 'pending',
      );
      expect(
        tester
            .widget<TextButton>(
              find.byKey(
                const ValueKey(('research-tree-select', 'agriculture')),
              ),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(
        find.byKey(const ValueKey(('research-tree-node', 'agriculture'))),
      );
      await tester.pump();
      expect(
        find.byKey(
          const PageStorageKey((
            'research-tree-details',
            TechnologyIdView.agriculture,
          )),
        ),
        findsOneWidget,
      );
      expect(commands, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }
}

void _researchTreeLocateCases() {
  testWidgets(
    'locating active and inspected research centers without commands',
    (tester) async {
      const size = Size(390, 844);
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final commands = <TechnologyIdView>[];
      await tester.pumpWidget(
        _treeApp(
          testResearchOptionsView(activeTechnology: TechnologyIdView.fishing),
          commands.add,
          size: size,
        ),
      );
      await tester.tap(find.byKey(const ValueKey('research-view-mode')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('research-locate-active')));
      await tester.pumpAndSettle();
      expect(_treeScroll(tester, Axis.horizontal).pixels, greaterThan(0));
      expect(_treeScroll(tester, Axis.vertical).pixels, greaterThan(0));
      final tree = tester.widget<ResearchTree>(find.byType(ResearchTree));
      expect(tree.pathTarget, TechnologyIdView.fishing);
      _treeScroll(tester, Axis.horizontal).jumpTo(0);
      _treeScroll(tester, Axis.vertical).jumpTo(0);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('research-locate-selection')));
      await tester.pumpAndSettle();
      expect(_treeScroll(tester, Axis.horizontal).pixels, greaterThan(0));
      expect(_treeScroll(tester, Axis.vertical).pixels, greaterThan(0));
      expect(commands, isEmpty);
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(tester.takeException(), isNull);
    },
  );
}

void _researchTreeEstimateCases() {
  testWidgets('all research modes use only projected option estimates', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _treeApp(_recommendedOptions(), (_) {}, language: 'en', scale: 1),
    );
    for (final toggle in [null, 'research-recommendations-mode']) {
      if (toggle != null) {
        await tester.tap(find.byKey(ValueKey(toggle)));
        await tester.pumpAndSettle();
      }
      final mining = find.byKey(const ValueKey(('research-option', 'mining')));
      final fishing = find.byKey(
        const ValueKey(('research-option', 'fishing')),
      );
      expect(mining, findsOneWidget);
      expect(fishing, findsOneWidget);
      if (toggle == null) {
        expect(
          find.descendant(of: fishing, matching: find.text('no progress')),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(
          of: mining,
          matching: find.text(
            toggle == null ? '17 turns' : 'Estimated turns: 17',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: fishing,
          matching: find.textContaining('Estimated turns:'),
        ),
        findsNothing,
      );
    }
    await tester.tap(find.byKey(const ValueKey('research-view-mode')));
    await tester.pumpAndSettle();
    expect(_treeStatus(tester, 'mining'), '17 turns');
    expect(_treeStatus(tester, 'fishing'), 'Available');
    final node = find.byKey(const ValueKey(('research-tree-node', 'mining')));
    await tester.ensureVisible(node);
    await tester.pumpAndSettle();
    await tester.tap(node);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey(('research-option', 'mining'))),
        matching: find.textContaining(' • 17 turns'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

String? _treeStatus(WidgetTester tester, String technology) => tester
    .widget<Text>(find.byKey(ValueKey(('research-tree-status', technology))))
    .data;

void _researchTreeBoardCases() {
  testWidgets(
    'compact board shows adjacent lanes and scrolls from the bottom track',
    (tester) async {
      const size = Size(390, 844);
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _treeApp(testResearchOptionsView(), (_) {}, size: size, scale: 1),
      );
      await tester.tap(find.byKey(const ValueKey('research-view-mode')));
      await tester.pumpAndSettle();
      Rect node(String name) =>
          tester.getRect(find.byKey(ValueKey(('research-tree-card', name))));
      final first = node('agriculture');
      final adjacent = node('animalHusbandry');
      expect(first.width, 164);
      expect(adjacent.left - first.right, 34);
      expect(adjacent.top, first.top);
      expect(node('trade').top - adjacent.top, 182);
      final track = find.byKey(const ValueKey('research-tree-track'));
      final scroll = _treeScroll(tester, Axis.horizontal);
      expect(scroll.pixels, 0);
      await tester.tapAt(
        tester.getRect(track).centerRight - const Offset(2, 0),
      );
      await tester.pumpAndSettle();
      expect(scroll.pixels, scroll.maxScrollExtent);
      await tester.dragFrom(tester.getCenter(track), const Offset(-160, 0));
      await tester.pumpAndSettle();
      expect(scroll.pixels, lessThan(scroll.maxScrollExtent));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('one tree inspection leads to every unlock without research', (
    tester,
  ) async {
    final commands = <TechnologyIdView>[];
    await tester.pumpWidget(_treeApp(_unlockOptions(), commands.add, scale: 1));
    await tester.tap(find.byKey(const ValueKey('research-view-mode')));
    await tester.pumpAndSettle();
    final node = find.byKey(
      const ValueKey(('research-tree-node', 'agriculture')),
    );
    expect(
      find.descendant(of: node, matching: find.byType(InkResponse)),
      findsNothing,
    );
    await tester.tap(node);
    await tester.pumpAndSettle();
    for (final unlock in _unlockSamples) {
      final button = _unlockButton(unlock);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      final focus = tester.widget<InkWell>(button).focusNode!;
      expect(tester.getSize(button).height, greaterThanOrEqualTo(44));
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ResearchUnlockDetails>(find.byType(ResearchUnlockDetails))
            .unlock
            .target,
        unlock.target,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isTrue);
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(node.hitTestable(), findsOneWidget);
    expect(
      tester.widget<ResearchTree>(find.byType(ResearchTree)).pathTarget,
      TechnologyIdView.agriculture,
    );
    expect(commands, isEmpty);
    expect(tester.takeException(), isNull);
  });
}

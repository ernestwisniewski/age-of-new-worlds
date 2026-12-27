part of 'research_overlay_test.dart';

void researchResponsiveCases() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(() async {
    await frames.preload([
      for (final technology in TechnologyIdView.values)
        SpriteFrameId('technology.${technology.name}'),
      for (final unlock in _unlockSamples) researchUnlockArtwork(unlock),
    ]);
    await (FontLoader('Cinzel')..addFont(
          rootBundle.load('assets/fonts/Cinzel-VariableFont_wght.ttf'),
        ))
        .load();
    await (FontLoader(
      'Lato',
    )..addFont(rootBundle.load('assets/fonts/Lato-Regular.ttf'))).load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  for (final sample in const [
    (size: Size(390, 844), language: 'pl', scale: 2.0),
    (size: Size(1024, 768), language: 'en', scale: 1.0),
  ]) {
    testWidgets(
      'research announces the current view and returns to the catalog in ${sample.language}',
      (tester) async {
        await tester.binding.setSurfaceSize(sample.size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final commands = <TechnologyIdView>[];
        await tester.pumpWidget(
          _treeApp(
            _recommendedOptions(),
            commands.add,
            size: sample.size,
            scale: sample.scale,
            language: sample.language,
          ),
        );
        await tester.pumpAndSettle();
        final heading = find.byKey(const ValueKey('research-current-view'));
        final list = find.byKey(
          const ValueKey('research-recommendations-mode'),
        );
        final tree = find.byKey(const ValueKey('research-view-mode'));
        final close = find.byKey(const ValueKey('close-research'));
        final copy = ResearchCopy.of(tester.element(heading));
        final catalog = copy.text(ResearchText.catalog);
        void expectView(String label) {
          expect(
            tester.getSemantics(heading),
            isSemantics(label: label, isHeader: true, isLiveRegion: true),
          );
          expect(commands, isEmpty);
        }

        expect(
          find.ancestor(of: close, matching: find.byType(AonwDialogHeader)),
          findsOneWidget,
        );
        for (final action in [close, list, tree]) {
          expect(action.hitTestable(), findsOneWidget);
          expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
        }
        expectView(copy.recommendedResearch);
        await tester.tap(list);
        await tester.pumpAndSettle();
        expectView(catalog);
        await tester.tap(tree);
        await tester.pumpAndSettle();
        expectView(copy.fullTree);
        expect(tester.widget<AonwButton>(tree).label, catalog);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expectView(catalog);
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final sample in [
    (name: 'phone', size: const Size(390, 844), language: 'pl', scale: 1.3),
    (name: 'tablet', size: const Size(1024, 768), language: 'de', scale: 1.0),
    (name: 'desktop', size: const Size(1440, 900), language: 'en', scale: 1.0),
    (name: 'landscape', size: const Size(740, 360), language: 'fr', scale: 1.3),
  ]) {
    testWidgets('${sample.name} research stays inside the viewport', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(sample.size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final selected = <TechnologyIdView>[];
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: Locale(sample.language),
          theme: AonwTheme.dark,
          home: RepaintBoundary(
            key: const ValueKey('research-golden'),
            child: Scaffold(
              body: Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    size: sample.size,
                    textScaler: TextScaler.linear(sample.scale),
                  ),
                  child: ResearchOverlay(
                    state: ResearchState(
                      requestedRevision: 0,
                      options: _options(),
                    ),
                    selectionRequired: true,
                    trailingReserve: 60,
                    open: true,
                    onOpenChanged: (_) {},
                    onSelect: selected.add,
                    onRetry: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final surface = find.byType(ResearchOverlay);
      expect(tester.getRect(surface).width, sample.size.width);
      final close = find.byKey(const ValueKey('close-research'));
      expect(
        tester.getRect(close).right,
        lessThanOrEqualTo(sample.size.width - 60),
      );
      final first = find.byKey(
        const ValueKey(('research-option', 'agriculture')),
      );
      final second = find.byKey(
        const ValueKey(('research-option', 'woodworking')),
      );
      expect(tester.getRect(first).left, greaterThanOrEqualTo(0));
      expect(
        tester.getRect(first).right,
        lessThanOrEqualTo(sample.size.width - 60),
      );
      if (sample.size.width > 1000) {
        expect(
          tester.getRect(first).left,
          greaterThanOrEqualTo((sample.size.width - 60 - 980) / 2),
        );
        expect(tester.getRect(first).top, tester.getRect(second).top);
        expect(
          tester.getRect(second).left,
          greaterThan(tester.getRect(first).left),
        );
      }
      expect(
        find.byType(Card).evaluate().length,
        lessThan(TechnologyIdView.values.length),
      );
      if (sample.name != 'landscape') {
        await preloadPanelOrnaments(tester);
        await expectLater(
          find.byKey(const ValueKey('research-golden')),
          matchesGoldenFile('goldens/research_${sample.name}.png'),
        );
        final select = find.byKey(
          const ValueKey(('select-technology', 'agriculture')),
        );
        await tester.ensureVisible(select);
        await tester.pumpAndSettle();
        await tester.tap(select);
        expect(selected, [TechnologyIdView.agriculture]);
      }
      expect(tester.takeException(), isNull);
    });
  }
}

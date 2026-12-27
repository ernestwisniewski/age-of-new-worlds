part of 'research_overlay_test.dart';

void researchInitialTechnologyCases() {
  const law = TechnologyIdView.law;
  const civil = TechnologyIdView.civilService;
  const administration = TechnologyIdView.administration;
  const era = PlayerTechnologyEraView.specialization;
  final commands = <TechnologyIdView>[];
  Finder details(TechnologyIdView id) =>
      find.byKey(ValueKey(('research-detail', id.name)));
  Finder choose(TechnologyIdView id) =>
      find.byKey(ValueKey(('select-detail', id.name)));
  final close = find.byKey(const ValueKey('close-technology-details'));

  Widget app(
    TechnologyIdView? initial, {
    Widget? returnButton,
    bool open = true,
    bool readOnly = false,
    bool completed = false,
    String player = 'preview-player',
  }) => LocalizedTestApp(
    theme: AonwTheme.dark,
    home: Scaffold(
      body: ResearchOverlay(
        initialTechnology: initial,
        returnButton: returnButton,
        state: ResearchState(
          options: _treeOptions(
            player: player,
            active: administration,
            optionList: [
              _branchOption(
                law,
                era,
                20,
                [],
                [],
                availability: completed
                    ? TechnologyAvailabilityView.unlocked
                    : TechnologyAvailabilityView.available,
              ),
              _branchOption(civil, era, 24, [administration], []),
              _branchOption(
                administration,
                era,
                20,
                [],
                [],
                availability: TechnologyAvailabilityView.active,
              ),
            ],
          ),
        ),
        readOnly: readOnly,
        open: open,
        selectionRequired: false,
        onOpenChanged: (_) {},
        onSelect: commands.add,
        onRetry: () => fail('Unexpected retry'),
      ),
    ),
  );

  group('initial research details', () {
    setUp(commands.clear);
    testWidgets('open once per visit and reset on ordinary entry', (
      tester,
    ) async {
      await tester.pumpWidget(app(law));
      expect(details(law), findsOneWidget);
      await tester.tap(close);
      await tester.pumpAndSettle();
      await tester.pumpWidget(app(law));
      expect(close, findsNothing);

      await tester.pumpWidget(app(null, open: false));
      await tester.pumpWidget(app(civil));
      expect(details(law), findsNothing);
      expect(details(civil), findsOneWidget);
      expect(
        find.descendant(
          of: details(civil),
          matching: find.text('• Administration'),
        ),
        findsOneWidget,
      );
      expect(tester.widget<AonwButton>(choose(civil)).onPressed, isNull);

      await tester.pumpWidget(app(null, open: false));
      await tester.pumpWidget(app(null));
      expect(close, findsNothing);
      expect(find.byKey(const ValueKey('research-options')), findsOneWidget);
      expect(commands, isEmpty);
    });

    testWidgets('only the visible header offers the return action', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 680);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      var returns = 0;
      const key = ValueKey('return-to-empire-test');
      final button = find.byKey(key, skipOffstage: false);
      await tester.pumpWidget(
        app(
          law,
          returnButton: IconButton(
            key: key,
            onPressed: () => returns++,
            icon: const Icon(Icons.arrow_back),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(button, findsOneWidget);
      expect(
        find.descendant(of: details(law), matching: button),
        findsOneWidget,
      );
      await tester.tap(button);
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(details(law), findsNothing);
      expect(button, findsOneWidget);
      await tester.tap(button);
      expect(returns, 2);
      expect(commands, isEmpty);
    });

    testWidgets('only an explicit choice changes the current research', (
      tester,
    ) async {
      await tester.pumpWidget(app(law));
      expect(details(law), findsOneWidget);
      expect(commands, isEmpty);
      await tester.tap(choose(law));
      await tester.pump();
      expect(commands, [law]);
    });

    testWidgets(
      'read-only, active and completed details cannot issue commands',
      (tester) async {
        await tester.pumpWidget(app(law, readOnly: true));
        expect(tester.widget<AonwButton>(choose(law)).onPressed, isNull);
        await tester.pumpWidget(app(null, open: false));
        await tester.pumpWidget(app(administration));
        expect(
          tester.widget<AonwButton>(choose(administration)).onPressed,
          isNull,
        );
        await tester.pumpWidget(app(null, open: false));
        await tester.pumpWidget(app(law, completed: true));
        expect(tester.widget<AonwButton>(choose(law)).onPressed, isNull);
        expect(commands, isEmpty);
      },
    );

    testWidgets(
      'discard absent targets and reset details on recipient change',
      (tester) async {
        await tester.pumpWidget(app(TechnologyIdView.writing));
        expect(close, findsNothing);
        await tester.pumpWidget(app(null, open: false));
        await tester.pumpWidget(app(law));
        expect(details(law), findsOneWidget);
        await tester.pumpWidget(app(law, player: 'next'));
        expect(close, findsNothing);
        expect(commands, isEmpty);
      },
    );
  });
}

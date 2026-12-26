part of 'first_turn_guide_overlay_test.dart';

void _movementTipTests() {
  setUpAll(() async {
    final font = FontLoader('Lato');
    font.addFont(rootBundle.load('assets/fonts/Lato-Regular.ttf'));
    await font.load();
  });

  testWidgets('a first move leaves the map clear until help is requested', (
    tester,
  ) async {
    final h = await _showFirstSelection(tester);
    final tip = find.byKey(const ValueKey('first-turn-movement-tip'));
    expect(_panel, findsNothing);
    expect(tip, findsOneWidget);
    expect(tip.hitTestable(), findsNothing);
    expect(tester.getTopLeft(tip).dy, greaterThan(844 / 2));
    expect(h.controller.firstTurnGuide!.hasProgress('preview-player'), isFalse);
    h.controller.toggleMoveTargeting();
    await tester.pumpAndSettle();
    expect(tip, findsNothing);
    h.controller.toggleMoveTargeting();
    await tester.pumpAndSettle();
    expect(tip, findsOneWidget);
    final hints = find.byKey(const ValueKey('open-map-hints'));
    Future<void> openGuide() async {
      await tester.tap(hints);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey(('map-hint', 'tutorial'))));
      await tester.pumpAndSettle();
    }

    expect(tester.widget<AonwHudIconButton>(hints).badgeLabel, isNull);
    await openGuide();
    expect(_panel, findsOneWidget);
    expect(tip, findsNothing);
    await _tap(tester, 'next');
    await _tap(tester, 'minimize');
    expect(_panel, findsNothing);
    expect(tip, findsNothing);
    expect(tester.widget<AonwHudIconButton>(hints).badgeLabel, isNull);
    await openGuide();
    expect(h.progress.step, FirstTurnGuideStep.resources);
    await _tap(tester, 'skip');
    expect(tester.widget<AonwHudIconButton>(hints).badgeLabel, isNull);
    expect(tip, findsNothing);
    expect(h.session.unitActionCalls, 0);
    expect(h.session.endTurnCalls, 0);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('a small phone with $scale text keeps the unit visible', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _showFirstSelection(
        tester,
        language: 'es',
        size: const Size(320, 568),
      );
      final tip = find.byKey(const ValueKey('first-turn-movement-tip'));
      if (scale == 1) {
        expect(tester.getTopLeft(tip).dy, greaterThan(568 / 2));
      } else {
        expect(tip, findsNothing);
      }
      expect(
        find.byKey(const ValueKey('open-map-hints')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final language in ['pl', 'en', 'de', 'fr', 'es', 'nl']) {
    testWidgets('$language moves the hint out of the way on rotation', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _showFirstSelection(
        tester,
        language: language,
        size: const Size(800, 1100),
      );
      final tip = find.byKey(const ValueKey('first-turn-movement-tip'));
      expect(tip, findsOneWidget);
      expect(tester.getTopLeft(tip).dy, greaterThan(1100 / 2));
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(tip, findsNothing);
      expect(
        find.byKey(const ValueKey('open-map-hints')).hitTestable(),
        findsOneWidget,
      );
      tester.view.physicalSize = const Size(667, 375);
      await tester.pumpAndSettle();
      expect(tip, findsNothing);
      expect(
        find.byKey(const ValueKey('open-map-hints')).hitTestable(),
        findsOneWidget,
      );
    });
  }
}

Future<_Harness> _showFirstSelection(
  WidgetTester tester, {
  String language = 'en',
  Size size = const Size(390, 844),
}) async {
  final h = _Harness();
  final settings = ClientSettingsController.ephemeral();
  addTearDown(settings.dispose);
  addTearDown(h.controller.dispose);
  await settings.load();
  await h.controller.load();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: Locale(language),
      home: ClientSettingsScope(
        controller: settings,
        child: MapScreen(
          controller: h.controller,
          autoLoad: false,
          onReturnToMenu: () {},
          onOpenSettings: () {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  h.controller.selectUnit('preview-commander');
  await tester.pumpAndSettle();

  return h;
}

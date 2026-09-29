part of 'research_overlay_test.dart';

void researchUnlockResponsiveCases() {
  for (final sample in [
    (name: 'phone', size: const Size(390, 844), language: 'pl', scale: 1.3),
    (name: 'desktop', size: const Size(1440, 900), language: 'en', scale: 1.0),
  ]) {
    testWidgets('${sample.name} unlock inspection uses the shared panel', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(sample.size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _treeApp(
          _unlockOptions(),
          (_) {},
          size: sample.size,
          language: sample.language,
          scale: sample.scale,
        ),
      );
      final button = _unlockButton(_unlockSamples.first);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      await preloadPanelOrnaments(tester);
      await expectLater(
        find.byKey(const ValueKey('tree-golden')),
        matchesGoldenFile('goldens/unlock_${sample.name}.png'),
      );
      expect(tester.takeException(), isNull);
    });
  }
  _unlockLargeTextCases();
}

void _unlockLargeTextCases() {
  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    testWidgets('unlock inspection fits doubled $language text on phone', (
      tester,
    ) async {
      await _checkUnlockViewport(tester, const Size(390, 844), language);
    });
  }
  testWidgets('unlock inspection scrolls at doubled text in landscape', (
    tester,
  ) async {
    await _checkUnlockViewport(tester, const Size(740, 360), 'de');
  });
}

Future<void> _checkUnlockViewport(
  WidgetTester tester,
  Size size,
  String language,
) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    _treeApp(
      _unlockOptions(),
      (_) {},
      size: size,
      language: language,
      scale: 2,
    ),
  );
  final button = _unlockButton(_unlockSamples.first);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
  final close = find.byKey(const ValueKey('close-research-unlock'));
  final panel = find.byKey(const ValueKey('research-unlock-details'));
  expect(tester.getRect(panel).left, greaterThanOrEqualTo(0));
  expect(tester.getRect(panel).right, lessThanOrEqualTo(size.width - 60));
  expect(tester.getRect(panel).bottom, lessThanOrEqualTo(size.height));
  expect(tester.getRect(close).height, greaterThanOrEqualTo(48));
  final scroll = find.descendant(of: panel, matching: find.byType(Scrollable));
  final position = tester.state<ScrollableState>(scroll).position;
  position.jumpTo(position.maxScrollExtent);
  await tester.pumpAndSettle();
  expect(close.hitTestable(), findsOneWidget);
  await tester.tap(close);
  await tester.pumpAndSettle();
  expect(tester.widget<AonwButton>(button).focusNode!.hasFocus, isTrue);
  expect(tester.takeException(), isNull);
}

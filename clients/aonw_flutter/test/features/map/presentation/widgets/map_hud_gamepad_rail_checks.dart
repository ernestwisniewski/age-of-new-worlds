part of 'map_hud_gamepad_test.dart';

void _liveHudNavigationChecks() {
  const landscape = Size(667, 375);
  testWidgets('D-pad follows the horizontal map actions in landscape', (
    tester,
  ) async {
    final harness = await _Harness.mount(
      tester,
      liveMenu: true,
      size: landscape,
    );
    await harness.press(tester, GamepadButton.leftStick);
    await harness.press(tester, GamepadButton.dpadDown);
    harness.expectFocus(tester, 'open-objectives');
    for (final action in ['open-research', 'open-empire', 'open-activity']) {
      await harness.press(tester, GamepadButton.dpadRight);
      harness.expectFocus(tester, action);
    }
    await harness.press(tester, GamepadButton.dpadLeft);
    harness.expectFocus(tester, 'open-empire');
    await harness.press(tester, GamepadButton.a);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('close-empire')), findsOneWidget);
    expect(harness.session.endTurnCalls, 0);
  });

  testWidgets('D-pad reaches turn links before scrolling the timeline', (
    tester,
  ) async {
    final harness = await _Harness.mount(
      tester,
      liveMenu: true,
      size: landscape,
    );
    await tester.tap(find.byKey(const ValueKey('resource-turn')));
    await tester.pumpAndSettle();
    harness.expectFocus(tester, 'close-resource-details');
    final history = find.byKey(const ValueKey('open-turn-history'));
    expect(history, findsOneWidget);
    expect(history.hitTestable(), findsNothing);
    for (final key in ['resource-resources', 'resource-victory']) {
      await harness.press(tester, GamepadButton.dpadDown);
      harness.expectFocus(tester, key);
      expect(find.byKey(ValueKey(key)).hitTestable(), findsOneWidget);
    }
    await harness.press(tester, GamepadButton.a);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('resource-details-victory')),
      findsOneWidget,
    );
    await harness.press(tester, GamepadButton.b);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('close-resource-details')), findsNothing);
    expect(harness.session.endTurnCalls, 0);
  });
}

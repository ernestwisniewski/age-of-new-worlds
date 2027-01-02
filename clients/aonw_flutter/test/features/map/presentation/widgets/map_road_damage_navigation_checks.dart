part of 'map_empire_city_test.dart';

void _roadDamageNavigation() {
  const hex = (col: 7, row: 3);
  testWidgets('a damaged mine remains reachable in Economy after dismissal', (
    tester,
  ) async {
    final h = await _Harness.mount(
      tester,
      manual: true,
      fields: const [
        FieldImprovementView(
          coordinate: hex,
          improvement: FieldImprovementKind.mine,
          pillaged: true,
          ownedByRecipient: true,
        ),
      ],
    );
    final banner = tester.widget<TurnBanner>(find.byType(TurnBanner));
    await tester.pump(banner.duration);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('improvement-damage-dismiss')));
    await tester.pumpAndSettle();
    final target = find.byKey(
      const ValueKey(('improvement-damage-focus', hex)),
    );
    await h.openCities(tester, _economy, target);
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(h.ready.empireOverview, isNull);
    final camera = h.game.mapCamera;
    final viewport = camera.debugTransform!.viewport;
    expect(
      camera.hexAtScreen((x: viewport.width / 2, y: viewport.height / 2)),
      hex,
    );
    h.expectNoCommands();
  });

  const roads = [
    RoadView(
      coordinate: hex,
      condition: TransportConditionView.pillaged,
      ownedDamage: true,
    ),
  ];
  for (final automatic in [true, false]) {
    final source = automatic
        ? 'alert after research'
        : 'Economy after dismissal';
    testWidgets('center a damaged road from $source', (tester) async {
      final h = await _Harness.mount(
        tester,
        manual: !automatic,
        researchOnly: automatic,
        roads: roads,
      );
      final dismiss = find.byKey(const ValueKey('road-damage-dismiss'));
      final banner = tester.widget<TurnBanner>(find.byType(TurnBanner));
      expect(dismiss, findsNothing);
      await tester.pump(banner.duration);
      await tester.pumpAndSettle();
      if (automatic) {
        expect(dismiss, findsNothing);
        await tester.tap(find.byKey(const ValueKey('close-research')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey(('road-damage-focus', hex))),
        );
      } else {
        await tester.tap(dismiss);
        await tester.pumpAndSettle();
        final network = find.byKey(const ValueKey('empire-road-network'));
        await h.openCities(tester, _economy, network);
        await tester.tap(network);
        await tester.pumpAndSettle();
        final target = find.byKey(const ValueKey(('empire-road-damage', hex)));
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
      }
      await tester.pumpAndSettle();
      expect(dismiss, findsNothing);
      expect(h.ready.empireOverview, isNull);
      final camera = h.game.mapCamera;
      final viewport = camera.debugTransform!.viewport;
      final middle = (x: viewport.width / 2, y: viewport.height / 2);
      expect(camera.hexAtScreen(middle), hex);
      h.expectNoCommands();
    });
  }
}

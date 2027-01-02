part of 'strategic_resource_navigation_test.dart';

void _fuelDamageCases() {
  const damaged = FieldImprovementView(
    coordinate: _oilHex,
    improvement: FieldImprovementKind.oilWell,
    ownedByRecipient: true,
    pillaged: true,
  );

  testWidgets('a fuel shortage locates a raided well without sending orders', (
    tester,
  ) async {
    final inspection = FakeHexInspectionSession(
      scene: testMapScene(cols: 7, rows: 7),
    );
    final (_, session) = await _mount(
      tester,
      player: _fuelPlayer(site: damaged, atWar: true),
      inspection: inspection,
    );
    expect(find.textContaining('Pillaged'), findsWidgets);
    expect(find.byKey(const ValueKey('fuel-importOil')), findsNothing);
    final target = find.byKey(const ValueKey('fuel-inspectOil'));
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(inspection.requests, [(revision: 0, coordinate: _oilHex)]);
    expect(session.workerCommandCalls, 0);
    expect(session.diplomacyCommandCalls, 0);
    expect(tester.takeException(), isNull);
  });

  for (final (label, site, hidden) in [
    ('hidden well', damaged, true),
    (
      'foreign well',
      const FieldImprovementView(
        coordinate: _oilHex,
        improvement: FieldImprovementKind.oilWell,
        pillaged: true,
      ),
      false,
    ),
    (
      'damaged farm',
      const FieldImprovementView(
        coordinate: _oilHex,
        improvement: FieldImprovementKind.farm,
        ownedByRecipient: true,
        pillaged: true,
      ),
      false,
    ),
  ]) {
    testWidgets('the fuel shortcut ignores a $label', (tester) async {
      await _mount(
        tester,
        player: _fuelPlayer(site: site, hidden: hidden, atWar: true),
      );
      expect(find.byKey(const ValueKey('fuel-inspectOil')), findsNothing);
    });
  }
}

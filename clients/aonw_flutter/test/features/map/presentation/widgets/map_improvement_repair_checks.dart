part of 'map_empire_city_test.dart';

const _oil = ValueKey(('improvement-repair-preview', 'east', _front));
const _farm = ValueKey(('improvement-repair-preview', 'west', _port));
const _planSites = ValueKey('improvement-damage-plan');
const _damagedFields = [
  FieldImprovementView(
    coordinate: _front,
    improvement: FieldImprovementKind.oilWell,
    pillaged: true,
    ownedByRecipient: true,
  ),
  FieldImprovementView(
    coordinate: _port,
    improvement: FieldImprovementKind.farm,
    pillaged: true,
    ownedByRecipient: true,
  ),
];

Future<_Harness> _openSites(
  WidgetTester tester,
  _RepairWorkers workers, {
  bool empire = false,
}) async {
  final h = await _Harness.mount(
    tester,
    manual: true,
    workers: workers,
    locale: Locale(empire ? 'pl' : 'en'),
    fields: _damagedFields,
    roads: [
      if (workers.roads)
        for (final site in [_front, _port])
          RoadView(
            coordinate: site,
            condition: TransportConditionView.pillaged,
            ownedDamage: true,
          ),
    ],
  );
  final banner = tester.widget<TurnBanner>(find.byType(TurnBanner));
  await tester.pump(banner.duration);
  await tester.pumpAndSettle();
  if (empire) {
    await _repairTap(tester, const ValueKey('improvement-damage-dismiss'));
    await h.openCities(tester, _economy, find.byKey(_planSites));
  }
  await _repairTap(
    tester,
    workers.roads ? const ValueKey('road-damage-plan') : _planSites,
  );
  h.session.reachableResult = testReachableView(unitId: 'east');
  return h;
}

void _fieldRepairs() {
  for (final empire in [true, false]) {
    testWidgets('field-only repairs on mobile from Empire=$empire', (
      tester,
    ) async {
      if (empire) {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      }
      final workers = _RepairWorkers(fields: true, roads: false);
      final h = await _openSites(tester, workers, empire: empire);
      expect(workers.queries, unorderedEquals(['east', 'west']));
      double top(Key key) => tester.getTopLeft(find.byKey(key)).dy;
      expect(top(_oil), lessThan(top(_farm)));
      expect(
        find.byKey(const ValueKey(('road-repair-priority', 'army'))),
        findsNothing,
      );
      for (final option in ['economy', 'speed']) {
        await _repairTap(tester, ValueKey(('road-repair-priority', option)));
        expect(top(_farm), lessThan(top(_oil)));
      }
      await _repairTap(
        tester,
        const ValueKey(('road-repair-priority', 'shortage')),
      );
      expect(top(_oil), lessThan(top(_farm)));
      expect(workers.queries, hasLength(2));
      await _repairTap(tester, _oil);
      expect(h.ready.empireOverview, isNull);
      expect(h.game.world.roadPlanLayer.debugSiteCount, 1);
      expect(workers.orders, isEmpty);
      if (!empire) {
        expect(find.textContaining('Helps with a shortage'), findsWidgets);
        expect(find.textContaining('Oil per turn +1'), findsWidgets);
      }
      await _repairTap(tester, _approve);
      final order = workers.orders.single as BuildRoadActionView;
      expect(order.unitId, 'east');
      expect(order.plan?.repair, _front);
      expect(
        order.plan?.fieldRepair?.improvement,
        FieldImprovementKind.oilWell,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'one repair dialog distinguishes two layers and rejects stale shortages',
    (tester) async {
      final workers = _RepairWorkers(fields: true);
      final h = await _openSites(tester, workers);
      expect(find.byKey(_planSites), findsNothing);
      double top(Key key) => tester.getTopLeft(find.byKey(key)).dy;
      expect(top(_east), lessThan(top(_oil)));
      await _repairTap(
        tester,
        const ValueKey(('road-repair-priority', 'shortage')),
      );
      expect(top(_oil), lessThan(top(_east)));
      workers.changed = true;
      await _repairTap(tester, _oil);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(h.game.world.roadPlanLayer.debugSiteCount, 0);
      expect(find.byKey(_approve), findsNothing);
      expect(workers.orders, isEmpty);
    },
  );

  testWidgets('same hex offers separate road and oil well previews', (
    tester,
  ) async {
    final workers = _RepairWorkers(fields: true);
    final h = await _openSites(tester, workers);
    await _repairTap(tester, _oil);
    expect(
      h.ready.interaction.worker?.previewedRoad?.fieldRepair?.shortage,
      isTrue,
    );
    expect(h.game.world.roadPlanLayer.debugSiteCount, 1);
    expect(workers.orders, isEmpty);
    await _repairTap(tester, const ValueKey('cancel-map-decision'));
    expect(h.game.world.roadPlanLayer.debugSiteCount, 0);
    expect(workers.orders, isEmpty);
    expect(tester.takeException(), isNull);
  });
}

part of 'map_empire_city_test.dart';

const _front = (col: 4, row: 4);
const _port = (col: 7, row: 2);
const _east = ValueKey(('road-repair-preview', 'east', _front));
const _west = ValueKey(('road-repair-preview', 'west', _port));
const _approve = ValueKey('worker-road-confirm');

Future<void> _repairTap(WidgetTester tester, Key key) async {
  final target = find.byKey(key);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<_Harness> _openRepairs(
  WidgetTester tester,
  _RepairWorkers workers, {
  bool empire = false,
}) async {
  final h = await _Harness.mount(
    tester,
    manual: true,
    workers: workers,
    locale: Locale(empire ? 'pl' : 'en'),
    roads: [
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
    await _repairTap(tester, const ValueKey('road-damage-dismiss'));
    final network = find.byKey(const ValueKey('empire-road-network'));
    await h.openCities(tester, _economy, network);
    await _repairTap(tester, const ValueKey('empire-road-network'));
    await _repairTap(tester, const ValueKey('empire-road-repairs'));
  } else {
    if (workers.pending == null) {
      await _repairTap(tester, const ValueKey('road-damage-plan'));
    } else {
      await tester.tap(find.byKey(const ValueKey('road-damage-plan')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
    }
  }
  h.session.unitActionOptionsResult = null;
  h.session.reachableResult = testReachableView(
    unitId: empire ? 'west' : 'east',
  );
  return h;
}

void _repairPlanner() {
  for (final empire in [true, false]) {
    testWidgets(
      'rank available workers and confirm one map repair, empire=$empire',
      (tester) async {
        if (empire) {
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        }
        final workers = _RepairWorkers();
        final h = await _openRepairs(tester, workers, empire: empire);
        expect(workers.queries, unorderedEquals(['east', 'west']));
        double top(Key key) => tester.getTopLeft(find.byKey(key)).dy;
        expect(top(_east), lessThan(top(_west)));
        for (final option in ['economy', 'speed']) {
          await _repairTap(tester, ValueKey(('road-repair-priority', option)));
          expect(top(_west), lessThan(top(_east)));
        }
        expect(workers.queries, hasLength(2));
        await _repairTap(tester, empire ? _west : _east);
        expect(h.ready.empireOverview, isNull);
        expect(workers.queries, hasLength(3));
        expect(h.game.world.roadPlanLayer.debugSiteCount, 1);
        expect(workers.orders, isEmpty);
        await _repairTap(tester, _approve);
        final order = workers.orders.single as BuildRoadActionView;
        expect(order.unitId, empire ? 'west' : 'east');
        expect(order.plan?.repair, empire ? _port : _front);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('stop searching when the planner closes during a worker query', (
    tester,
  ) async {
    final pending = Completer<void>();
    final workers = _RepairWorkers()..pending = pending;
    final h = await _openRepairs(tester, workers);
    expect(workers.queries, hasLength(1));
    await tester.tap(find.byKey(const ValueKey('road-repair-close')));
    await tester.pump();
    pending.complete();
    await tester.pumpAndSettle();
    expect(workers.queries, hasLength(1));
    expect(h.game.world.roadPlanLayer.debugSiteCount, 0);
    expect(workers.orders, isEmpty);
  });

  testWidgets('cancel map repair without changing orders', (tester) async {
    final workers = _RepairWorkers();
    final h = await _openRepairs(tester, workers);
    await _repairTap(tester, _east);
    expect(h.game.world.roadPlanLayer.debugSiteCount, 1);
    await _repairTap(tester, const ValueKey('cancel-map-decision'));
    expect(h.game.world.roadPlanLayer.debugSiteCount, 0);
    expect(find.byKey(_approve), findsNothing);
    expect(workers.orders, isEmpty);
  });

  testWidgets('discard changed repair forecasts on reselection', (
    tester,
  ) async {
    final workers = _RepairWorkers();
    final h = await _openRepairs(tester, workers);
    workers.changed = true;
    await _repairTap(tester, _east);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(h.game.world.roadPlanLayer.debugSiteCount, 0);
    expect(find.byKey(_approve), findsNothing);
    expect(workers.orders, isEmpty);
  });
  testWidgets(
    'dismissing the repair planner keeps damage available and issues no orders',
    (tester) async {
      final workers = _RepairWorkers();
      final h = await _openRepairs(tester, workers);
      await _repairTap(tester, const ValueKey('road-repair-close'));
      expect(find.byKey(const ValueKey('road-damage-plan')), findsOneWidget);
      expect(h.game.world.roadPlanLayer.debugSiteCount, 0);
      expect(workers.orders, isEmpty);
    },
  );
}

final class _RepairWorkers implements WorkerSessionPort {
  _RepairWorkers({this.fields = false, this.roads = true});

  final bool fields;
  final bool roads;
  final queries = <String>[];
  final orders = <WorkerActionView>[];
  bool changed = false;
  Completer<void>? pending;
  final units = [
    testVisibleUnit(
      id: 'east',
      name: 'E',
      kind: VisibleUnitKind.worker,
      coordinate: (col: 4, row: 2),
    ),
    testVisibleUnit(
      id: 'west',
      name: 'W',
      kind: VisibleUnitKind.worker,
      coordinate: (col: 7, row: 1),
    ),
    testVisibleUnit(
      id: 'busy',
      kind: VisibleUnitKind.worker,
      coordinate: (col: 5, row: 4),
      movementUnits: 0,
    ),
    testVisibleUnit(
      id: 'foreign',
      kind: VisibleUnitKind.worker,
      coordinate: (col: 5, row: 2),
      ownerPlayerId: 'other',
    ),
  ];

  @override
  Future<WorkerOptionsView> workerOptions({
    required int expectedRevision,
    required String unitId,
  }) async {
    queries.add(unitId);
    if (pending case final wait?) await wait.future;
    final start = units.singleWhere((unit) => unit.id == unitId).coordinate;
    final east = unitId == 'east';
    final path = east ? [start, (col: 4, row: 3), _front] : [start, _port];
    return WorkerOptionsView(
      stamp: testSessionStamp(revision: expectedRevision),
      unitId: unitId,
      coordinate: start,
      improvements: const [],
      canAssign: false,
      canBuildRoad: false,
      automation: null,
      roadPlans: [
        if (fields)
          RoadPlanView.repair(
            path: path,
            turns: path.length - 1,
            restoredCities: 0,
            restoredUnits: 0,
            fieldRepair: (
              improvement: east
                  ? FieldImprovementKind.oilWell
                  : FieldImprovementKind.farm,
              food: east ? 0 : 3,
              production: east ? 1 : 0,
              gold: 0,
              defense: 0,
              resource: east ? MapResource.oil : null,
              amountPerTurn: east ? 1 : 0,
              shortage: east && !changed,
            ),
          ),
        if (roads)
          RoadPlanView.repair(
            path: path,
            turns: path.length - 1,
            restoredCities: east ? 0 : 1,
            restoredUnits: east && !changed ? 2 : 0,
          ),
      ],
    );
  }

  @override
  Future<WorkerCommandResultView> executeWorkerAction({
    required int expectedRevision,
    required WorkerActionView action,
  }) async {
    orders.add(action);
    return const WorkerCommandResultView.rejected(
      rejectionCode: WorkerRejectionCodeView.workerRoadUnavailable,
    );
  }
}

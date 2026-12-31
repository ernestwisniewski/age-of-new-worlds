part of 'map_screen_supply_test.dart';

const _crewStart = (col: 10, row: 8);
const _detour = (col: 11, row: 8);
const _search = ValueKey('supply-find-bypass');
const _lead = ValueKey(('supply-bypass-worker', 'crew'));
const _backup = ValueKey(('supply-bypass-worker', 'city-crew'));
const _build = ValueKey('worker-road-confirm');

void _bypassTests() {
  for (final (size, locale) in const [
    (Size(1280, 800), 'en'),
    (Size(360, 640), 'pl'),
  ]) {
    testWidgets('compare bypasses, preview and confirm once at $size', (
      tester,
    ) async {
      final workers = _BypassWorkers();
      final (game, _, session) = await _openDisruptions(
        tester,
        size,
        1,
        locale,
        workers: workers,
      );
      await _tapReport(tester, _search);
      expect(workers.queries, ['city-crew', 'crew']);
      expect(
        tester.getTopLeft(find.byKey(_lead)).dy,
        lessThan(tester.getTopLeft(find.byKey(_backup)).dy),
      );
      expect(workers.orders, isEmpty);
      final id = locale == 'en' ? 'crew' : 'city-crew';
      session.reachableResult = testReachableView(unitId: id);
      session.unitActionOptionsResult = null;
      await _tapReport(tester, locale == 'en' ? _lead : _backup);
      expect(find.byKey(_report), findsNothing);
      expect(workers.queries.last, id);
      expect(workers.queries, hasLength(3));
      expect(workers.orders, isEmpty);
      expect(game.world.roadPlanLayer.debugSiteCount, 1);
      expect(find.byKey(_build).hitTestable(), findsOneWidget);
      await tester.tap(find.byKey(_build));
      await tester.pumpAndSettle();
      final action = workers.orders.single as BuildRoadActionView;
      expect(action.unitId, id);
      expect(action.plan?.bypass, _detour);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('refresh discards a bypass with a changed forecast', (
    tester,
  ) async {
    final workers = _BypassWorkers();
    final (game, _, session) = await _openDisruptions(
      tester,
      const Size(1024, 720),
      1,
      'en',
      workers: workers,
    );
    await _tapReport(tester, _search);
    workers.changed = true;
    session.reachableResult = testReachableView(unitId: 'crew');
    session.unitActionOptionsResult = null;
    await _tapReport(tester, _lead);
    expect(find.textContaining('Could not verify the bypass'), findsOneWidget);
    expect(game.world.roadPlanLayer.debugSiteCount, 0);
    expect(find.byKey(_build), findsNothing);
    expect(workers.orders, isEmpty);
  });

  testWidgets(
    'closing the report cancels a pending search before the next worker',
    (tester) async {
      final pending = Completer<void>();
      final workers = _BypassWorkers()..pending = pending;
      final (game, _, _) = await _openDisruptions(
        tester,
        const Size(1280, 800),
        1,
        'en',
        workers: workers,
      );
      await tester.tap(find.byKey(_search));
      await tester.pump();
      expect(workers.queries, ['city-crew']);
      await tester.tap(find.byKey(const ValueKey('close-supply-disruptions')));
      await tester.pump();
      pending.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(_report), findsNothing);
      expect(workers.queries, ['city-crew']);
      expect(workers.orders, isEmpty);
      expect(game.world.roadPlanLayer.debugSiteCount, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'foreign roads do not take search slots and further checks keep previous choices',
    (tester) async {
      final workers = _BypassWorkers();
      for (var col = 2; col < 9; col++) {
        final hex = (col: col, row: 13);
        workers.roads.add(
          RoadView(
            coordinate: hex,
            condition: TransportConditionView.operational,
            network: RoadNetworkStatusView.isolated,
          ),
        );
        workers.units.add(
          testVisibleUnit(
            id: 'spare-$col',
            kind: VisibleUnitKind.worker,
            coordinate: hex,
          ),
        );
      }
      await _openDisruptions(
        tester,
        const Size(1280, 800),
        1,
        'en',
        workers: workers,
      );
      await _tapReport(tester, _search);
      expect(workers.queries, hasLength(8));
      expect(workers.queries, isNot(contains('foreign-road')));
      expect(workers.queries, isNot(contains('in-danger')));
      expect(find.text('Check more workers'), findsOneWidget);
      expect(find.byKey(_lead), findsOneWidget);
      await _tapReport(tester, _search);
      expect(workers.queries, hasLength(9));
      expect(workers.queries.toSet(), hasLength(9));
      expect(find.text('Check more workers'), findsNothing);
      expect(find.byKey(_lead), findsOneWidget);
      expect(workers.orders, isEmpty);
    },
  );

  for (final available in [true, false]) {
    testWidgets('explain missing bypass when workers available = $available', (
      tester,
    ) async {
      final workers = _BypassWorkers()..empty = true;
      await _openDisruptions(
        tester,
        const Size(320, 640),
        2,
        'en',
        workers: available ? workers : null,
      );
      await _tapReport(tester, _search);
      expect(
        find.textContaining(available ? 'No safe bypass' : 'No free worker'),
        findsOneWidget,
      );
      expect(find.byKey(_build), findsNothing);
      expect(workers.orders, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _tapReport(WidgetTester tester, Key key) async {
  final target = find.byKey(key);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

final class _BypassWorkers implements WorkerSessionPort {
  final queries = <String>[];
  final orders = <WorkerActionView>[];
  Completer<void>? pending;
  bool changed = false;
  bool empty = false;

  final roads = [
    const RoadView(
      coordinate: (col: 9, row: 5),
      condition: TransportConditionView.operational,
    ),
  ];
  final units = [
    testVisibleUnit(
      id: 'in-danger',
      kind: VisibleUnitKind.worker,
      coordinate: _delivery,
    ),
    testVisibleUnit(
      id: 'foreign-road',
      kind: VisibleUnitKind.worker,
      coordinate: (col: 9, row: 5),
    ),
    testVisibleUnit(
      id: 'city-crew',
      name: 'East',
      kind: VisibleUnitKind.worker,
      coordinate: _city,
    ),
    testVisibleUnit(
      id: 'crew',
      name: 'West',
      kind: VisibleUnitKind.worker,
      coordinate: _crewStart,
    ),
    testVisibleUnit(
      id: 'busy',
      kind: VisibleUnitKind.worker,
      coordinate: (col: 12, row: 7),
      movementUnits: 0,
    ),
    testVisibleUnit(
      id: 'foreign',
      kind: VisibleUnitKind.worker,
      coordinate: (col: 12, row: 6),
      ownerPlayerId: 'other',
    ),
  ];

  @override
  Future<WorkerOptionsView> workerOptions({
    required int expectedRevision,
    required String unitId,
  }) async {
    queries.add(unitId);
    if (pending case final gate?) await gate.future;
    final start = units.singleWhere((unit) => unit.id == unitId).coordinate;
    final plan = RoadPlanView(
      destination: 'preview-city',
      destinationName: 'Port',
      bypass: _detour,
      restoredUnits: unitId == 'crew' && !changed ? 2 : 1,
      path: [start, _detour],
      buildHexes: const [_detour],
      turns: unitId == 'crew' ? 4 : 3,
      gold: 0,
      supply: 0,
    );
    return WorkerOptionsView(
      stamp: testSessionStamp(revision: expectedRevision),
      unitId: unitId,
      coordinate: start,
      improvements: const [],
      canAssign: false,
      canBuildRoad: false,
      automation: null,
      roadPlans: empty || unitId.startsWith('spare-') ? const [] : [plan],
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

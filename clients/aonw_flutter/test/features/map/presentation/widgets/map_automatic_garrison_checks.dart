part of 'map_automatic_turn_test.dart';

void automaticGarrisonTests() {
  testWidgets('restoring an idle map does not requery the garrison', (
    tester,
  ) async {
    final orders = _Garrison();
    final h = orders.harness();
    await h.mount(tester, settle: false);
    expect(h.ready.interaction.selectedUnitId, orders.first.id);
    final queries = h.session.pendingTurnActionsRevisions.length;
    expect(queries, greaterThan(0));
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
      await tester.pump();
    }
    await _pumpResearchUi(tester);
    expect(h.session.pendingTurnActionsRevisions, hasLength(queries));
    expect(h.ready.interaction.selectedUnitId, orders.first.id);
    expect(orders.skipped, isEmpty);
    expect(h.session.endTurnCalls, 0);
  });

  testWidgets(
    'skipping a unit in a city focuses another unit before production and research',
    (tester) async {
      final orders = _Garrison();
      final h = orders.harness();
      await h.mount(tester, settle: false);
      expect(h.ready.interaction.selectedUnitId, orders.first.id);
      expect(h.ready.interaction.city?.cityId, orders.city.id);

      await _skipSelected(tester);
      expect(orders.skipped, [orders.first.id]);
      expect(h.ready.recipient.stamp.revision, 1);
      expect(h.ready.interaction.selectedUnitId, orders.second.id);
      expect(h.ready.interaction.moveTargeting, isTrue);
      expect(h.ready.interaction.researchFocused, isFalse);
      expect(find.byKey(const ValueKey('production-modal')), findsNothing);

      await _skipSelected(tester);
      expect(orders.skipped, [orders.first.id, orders.second.id]);
      expect(h.ready.interaction.selectedUnitId, isNull);
      expect(h.ready.interaction.city?.cityId, orders.city.id);
      expect(h.ready.interaction.production?.catalogOpen, isTrue);
      expect(h.ready.interaction.researchFocused, isFalse);
      expect(h.session.productionCommandCalls, 0);

      final produce = find.descendant(
        of: find.byKey(
          const ValueKey((
            'production-choice',
            StartBuildingActionView,
            'granary',
          )),
        ),
        matching: find.byType(FilledButton),
      );
      await tester.ensureVisible(produce);
      await tester.pump();
      await tester.tap(produce);
      await _pumpResearchUi(tester);
      expect(h.session.productionCommandCalls, 1);
      expect(h.session.lastProductionExpectedRevision, 2);
      expect(h.ready.recipient.stamp.revision, 3);
      expect(h.ready.interaction.researchFocused, isFalse);
      await tester.tap(find.byKey(const ValueKey('close-production')));
      await _pumpResearchUi(tester);
      expect(h.ready.interaction.researchFocused, isTrue);
      expect(h.session.researchCommandCalls, 0);
      expect(h.session.endTurnCalls, 0);
    },
  );

  testWidgets('manually inspecting a skipped garrison pauses auto-next', (
    tester,
  ) async {
    final orders = _Garrison();
    final h = orders.harness();
    await h.mount(tester, settle: false);
    await _skipSelected(tester);
    expect(h.ready.interaction.selectedUnitId, orders.second.id);

    h.controller.selectUnit(orders.first.id);
    await _pumpResearchUi(tester);
    expect(h.ready.interaction.moveTargeting, isFalse);
    expect(h.ready.interaction.selectedUnitId, orders.first.id);
    expect(h.ready.interaction.production?.catalogOpen, isFalse);
    expect(orders.skipped, [orders.first.id]);
    expect(h.session.endTurnCalls, 0);
  });

  testWidgets(
    'manual focus stays on a skipped garrison with auto-next disabled',
    (tester) async {
      final orders = _Garrison();
      final h = orders.harness();
      h.store.value = ClientSettings.defaults.copyWith(
        automation: const ClientAutomationSettings(advanceActions: false),
      );
      await h.mount(tester, settle: false);
      h.controller.selectUnit(orders.first.id);
      await _pumpResearchUi(tester);
      await _skipSelected(tester);
      expect(orders.skipped, [orders.first.id]);
      expect(h.ready.recipient.stamp.revision, 1);
      expect(h.ready.interaction.selectedUnitId, orders.first.id);
      expect(h.ready.interaction.production?.catalogOpen, isFalse);
      expect(h.ready.interaction.researchFocused, isFalse);
      expect(h.session.endTurnCalls, 0);
    },
  );
}

Future<void> _skipSelected(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey(('unit-action', 'skip'))));
  await _pumpResearchUi(tester);
}

final class _Garrison implements UnitActionSessionPort, MovementSessionPort {
  final city = testCityView();
  late final first = testVisibleUnit(coordinate: city.center);
  final second = testVisibleUnit(id: 'second');
  final skipped = <String>[];

  _Harness harness() {
    final scene = testMapScene(
      cols: 7,
      rows: 7,
      units: [first, second],
      cities: [city],
    );
    final session = FakeGameSession.success(
      scene,
      cityInspection: testCityInspectionView(),
      productionOverviewResults: [_overview(0), _overview(2), _overview(3)],
      productionResult: ProductionCommandResultView.accepted(
        player: _snapshot(3),
      ),
    );
    session.pendingTurnActionsHandler = (revision) async =>
        PendingTurnActionsView(
          stamp: testSessionStamp(revision: revision),
          actorPlayerId: scene.player.actorPlayerId,
          canActivate: true,
          actions: [
            for (final unit in _snapshot(revision).units)
              if (unit.movementUnits > 0)
                PendingUnitTurnActionView(
                  unitId: unit.id,
                  coordinate: unit.coordinate,
                ),
            if (revision < 3)
              PendingCityProductionTurnActionView(
                cityId: city.id,
                coordinate: city.center,
              ),
            _research,
          ],
        );
    final controller = MapPresentationController(
      capabilities: testGameSessionCapabilities(
        session,
        unitActions: this,
        movement: this,
        activity: _turnActivity(scene.player, _snapshot),
      ),
    );
    return _Harness.withSession(scene, session, controller);
  }

  PlayerMapView _snapshot(int revision) => PlayerMapView.preview(
    actorPlayerId: city.ownerPlayerId,
    stamp: testSessionStamp(revision: revision),
    turn: 1,
    pendingAction: revision == 1 || revision == 2
        ? PendingUnitTurnSkipView(
            unitId: revision == 1 ? first.id : second.id,
            restoreMovementUnits: 12,
          )
        : null,
    units: [
      if (revision == 0)
        first
      else
        testVisibleUnit(coordinate: first.coordinate, movementUnits: 0),
      if (revision < 2)
        second
      else
        testVisibleUnit(id: second.id, movementUnits: 0),
    ],
    cities: [
      if (revision < 3)
        city
      else
        testCityView(
          productionQueue: CityProductionQueueView(
            targetKind: 'building',
            target: 'granary',
            investedProduction: 0,
            resourceAllocation: const {},
          ),
        ),
    ],
  );

  @override
  Future<UnitActionOptionsView> unitActionOptions({
    required int expectedRevision,
    required String unitId,
  }) async {
    final player = _snapshot(expectedRevision);
    final unit = player.controlledUnitById(unitId)!;
    final skipped = unit.movementUnits == 0;
    return testUnitActionOptions(
      unitId: unitId,
      stamp: player.stamp,
      movementUnits: unit.movementUnits,
      isTurnSkipped: skipped,
      hasCancelableOrder: skipped,
    );
  }

  @override
  Future<UnitActionResultView> executeUnitAction({
    required int expectedRevision,
    required String unitId,
    required UnitActionKindView action,
  }) async {
    if (action != UnitActionKindView.skip ||
        expectedRevision != skipped.length) {
      throw StateError('Expected one skip at revision ${skipped.length}.');
    }
    skipped.add(unitId);
    return UnitActionResultView.accepted(
      action: action,
      unitId: unitId,
      player: _snapshot(expectedRevision + 1),
    );
  }

  @override
  Future<ReachableView> reachable({
    required int expectedRevision,
    required String unitId,
  }) async => testReachableView(
    unitId: unitId,
    revision: expectedRevision,
    availableMovementUnits: _snapshot(
      expectedRevision,
    ).controlledUnitById(unitId)!.movementUnits,
  );

  @override
  Future<MoveUnitResultView> moveUnit({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
    bool returnToSupply = false,
  }) => throw UnsupportedError('Unexpected move');

  @override
  Future<RoutePlanView> routePlan({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) => throw UnsupportedError('Unexpected route');

  ProductionOverviewFixture _overview(int revision) {
    final stamp = testSessionStamp(revision: revision);
    const target = BuildingProductionTargetView('granary');
    return (
      options: ProductionOptionsView(
        stamp: stamp,
        cityId: city.id,
        currentTarget: revision == 3 ? target : null,
        investedProduction: 0,
        productionOverflow: 0,
        rushQuote: const ProductionRushQuoteView(
          production: 0,
          goldCost: 0,
          blocker: ProductionRejectionCodeView.productionQueueEmpty,
        ),
        buildings: const [
          ProductionOptionView(
            target: target,
            cost: 18,
            blocker: null,
            availability: ProductionAvailabilityView(
              requiredTechnology: null,
              technologyUnlocked: true,
              completedInCity: false,
            ),
            forecast: ProductionForecastView(
              investedProduction: 0,
              productionPerTurn: 3,
              estimatedTurns: 6,
              projectOutput: null,
              spawnBlocked: false,
            ),
          ),
        ],
        units: const [],
        projects: const [],
        wonders: const [],
        specializations: const [],
      ),
      resources: StrategicResourceProjectionView(
        stamp: stamp,
        playerId: city.ownerPlayerId,
        output: const [],
        sources: const [],
      ),
    );
  }
}

FakeActivitySession _turnActivity(
  PlayerMapView initial,
  PlayerMapView Function(int) snapshot,
) => FakeActivitySession(player: initial)
  ..onHistory = (revision, cursor, category) =>
      FakeActivitySession(player: snapshot(revision)).activityHistory(
        expectedRevision: revision,
        beforeSequence: cursor,
        category: category,
      );

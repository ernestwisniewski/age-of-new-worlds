part of 'map_turn_withdrawal_test.dart';

void _turnRouteRiskChecks() {
  final alert = find.byKey(const ValueKey('turn-route-risks'));
  final close = find.byKey(const ValueKey('turn-route-close'));
  final unit = find.byKey(const ValueKey(('turn-route-unit', _commander)));

  testWidgets('a safe stop loses its buffer when the next turn begins', (
    tester,
  ) async {
    final h = await _Harness.mount(tester, session: _delayedRouteSession());
    _activityAfterUpdate(h, h.session.turnResult!.player!);
    expect(h.ready.recipient.turn, 7);
    expect(alert, findsNothing);
    await tester.tap(_end);
    await tester.pumpAndSettle();
    expect(h.ready.recipient.turn, 8);
    expect(alert, findsOneWidget);
    expect(find.text('Routes at risk'), findsOneWidget);
    expect(
      find.descendant(of: alert, matching: find.textContaining('Berlin')),
      findsWidgets,
    );
    expect(_review, findsNothing);
    await tester.tap(close);
    await tester.pumpAndSettle();
    h.controller.selectUnit(_commander);
    await tester.pumpAndSettle();
    h.controller.select(null);
    await tester.pumpAndSettle();
    expect(alert, findsNothing);
    expect(h.session.endTurnCalls, 1);
    expect(h.session.unitActionCalls, 0);
  });

  for (final merchant in [false, true]) {
    testWidgets(
      'visiting a risky route preserves its order, merchant=$merchant',
      (tester) async {
        final h = await _Harness.mount(
          tester,
          automatic: true,
          session: _routeSession(merchant: merchant),
        );
        final traveler = h.ready.recipient.controlledUnitById(_commander)!;
        final order = traveler.queuedRoute ?? traveler.merchantRoute;
        expect(order, isNotNull);
        expect(alert, findsOneWidget);
        expect(h.session.endTurnCalls, 0);
        expect(h.session.selectionRequestOrder, isEmpty);
        await tester.tap(unit);
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(alert, findsNothing);
        expect(_review, findsNothing);
        expect(h.ready.interaction.selectedUnitId, traveler.id);
        expect(h.ready.interaction.selected, traveler.coordinate);
        expect(h.ready.interaction.moveTargeting, isFalse);
        final selected = h.ready.recipient.controlledUnitById(traveler.id)!;
        expect(selected.queuedRoute ?? selected.merchantRoute, same(order));
        expect(h.session.endTurnCalls, 0);
        expect(h.session.unitActionCalls, 0);
        expect(h.session.logisticsCommandCalls, 0);
        expect(h.session.diplomacyCommandCalls, 0);
      },
    );
  }

  testWidgets('Escape pauses automatic ending but preserves manual review', (
    tester,
  ) async {
    final h = await _Harness.mount(
      tester,
      session: _routeSession(),
      gamepad: false,
      automatic: true,
    );
    expect(alert, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(alert, findsNothing);
    expect(_review, findsNothing);
    expect(h.ready.interaction.selectedUnitId, isNull);
    expect(h.session.endTurnCalls, 0);
    await h.open(tester);
    expect(alert, findsNothing);
    expect(_unit(_commander), findsOneWidget);
  });

  testWidgets(
    'changing one order rechecks the remaining alerts before auto-end',
    (tester) async {
      final commander = storedRouteScene().player.units.single;
      final escort = VisibleUnitView(
        id: 'escort',
        name: 'Escort',
        kind: VisibleUnitKind.warrior,
        ownerPlayerId: commander.ownerPlayerId,
        movementUnits: 0,
        posture: VisibleUnitPosture.active,
        coordinate: commander.coordinate,
        queuedRoute: commander.queuedRoute,
      );
      final scene = testMapScene(
        cols: 20,
        rows: 16,
        units: [
          commander,
          escort,
          VisibleUnitView(
            id: 'halted',
            name: 'Halted',
            kind: VisibleUnitKind.warrior,
            ownerPlayerId: commander.ownerPlayerId,
            movementUnits: 0,
            posture: VisibleUnitPosture.active,
            coordinate: (col: 0, row: 0),
            needsArmySupply: true,
            supplyReturnStop: SupplyReturnStopView.lostSight,
          ),
        ],
      );
      final player = promisedWithdrawal(scene.player);
      final updated = targetFeedbackPlayer(
        player,
        stamp: testSessionStamp(revision: 1),
      );
      final movement = _AcceptedChange(
        MoveUnitResultView.accepted(
          player: updated,
          execution: MoveUnitExecutionView(events: const [], evidence: null),
        ),
      );
      final h = await _Harness.mount(
        tester,
        session: FakeGameSession.success(
          scene.withPlayer(player),
          moveResult: movement.result,
        ),
        movement: movement,
        automatic: true,
      );
      _activityAfterUpdate(h, updated);
      final findRoute = find.byKey(
        const ValueKey(('turn-route-find', _commander)),
      );
      final other = find.byKey(const ValueKey(('turn-route-find', 'escort')));
      final stopped = find.text('Part of the route went out of sight.');
      expect(stopped, findsOneWidget);
      expect(other, findsOneWidget);
      await tester.ensureVisible(findRoute);
      await tester.pumpAndSettle();
      await tester.tap(findRoute);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('turn-route-confirm')));
      await tester.pumpAndSettle();
      expect(h.ready.recipient.stamp.revision, 1);
      expect(movement.moves, [(_commander, (col: 9, row: 2))]);
      expect(alert, findsOneWidget);
      expect(other, findsOneWidget);
      expect(stopped, findsOneWidget);
      expect(findRoute, findsNothing);
      expect(h.session.endTurnCalls, 0);
    },
  );

  testWidgets('a viewer cannot inherit a playable session route alert', (
    tester,
  ) async {
    final previous = await _Harness.mount(tester, session: _routeSession());
    expect(alert, findsOneWidget);
    final current = await _Harness.mount(
      tester,
      session: _routeSession(),
      readOnly: true,
    );
    expect(alert, findsNothing);
    expect(current.ready.interaction.selectedUnitId, isNull);
    expect(current.session.endTurnCalls, 0);
    expect(previous.session.endTurnCalls, 0);
  });

  for (final size in [const Size(320, 600), const Size(568, 320)]) {
    testWidgets('route alerts keep Close available at 200% on $size', (
      tester,
    ) async {
      final h = await _Harness.mount(
        tester,
        session: _routeSession(),
        display: MediaQueryData(
          size: size,
          textScaler: const TextScaler.linear(2),
          disableAnimations: true,
        ),
      );
      expect(close.hitTestable(), findsOneWidget);
      await tester.ensureVisible(unit);
      await tester.pumpAndSettle();
      expect(unit.hitTestable(), findsOneWidget);
      h.input.add(MapInputCommand.cancel);
      await tester.pumpAndSettle();
      expect(alert, findsNothing);
      expect(h.session.endTurnCalls, 0);
      expect(tester.takeException(), isNull);
    });
  }
}

FakeGameSession _routeSession({
  bool merchant = false,
  int due = 9,
  List<int>? turns,
}) {
  final scene = storedRouteScene(merchant: merchant, turns: turns);
  return FakeGameSession.success(
    scene.withPlayer(promisedWithdrawal(scene.player, due: due)),
    reachableResult: testReachableView(
      availableMovementUnits: 0,
      hasQueuedPath: !merchant,
      tiles: const [],
    ),
  );
}

FakeGameSession _delayedRouteSession() {
  // The same queued order is still waiting. On turn 7 its first stop
  // leaves Berlin on turn 9. On turn 8 departure slips to the deadline.
  final scene = storedRouteScene();
  final promised = promisedWithdrawal(scene.player, due: 10);
  final earlier = PlayerMapView.preview(
    actorPlayerId: promised.actorPlayerId,
    stamp: promised.stamp,
    turn: 7,
    pendingAction: null,
    units: promised.units,
    cities: promised.cities,
    diplomacy: promised.diplomacy,
  );
  return FakeGameSession.success(
    scene.withPlayer(
      targetFeedbackPlayer(earlier, participants: promised.participants),
    ),
    reachableResult: testReachableView(
      revision: 1,
      availableMovementUnits: 0,
      hasQueuedPath: true,
      tiles: const [],
    ),
    turnResult: TurnCommandResultView.accepted(
      player: targetFeedbackPlayer(
        promised,
        stamp: testSessionStamp(revision: 1),
      ),
      activities: const [],
      evidence: TurnKernelEvidenceView(
        processors: [],
        foundedCityIds: [],
        combatExecutionCount: 0,
        resetUnitIds: [],
        movementExecutionCount: 0,
        invalidatedOrderUnitIds: [],
        finishedAutoExploreUnitIds: [],
      ),
    ),
  );
}

void _activityAfterUpdate(_Harness h, PlayerMapView updated) {
  final history = FakeActivitySession(player: updated);
  (h.capabilities.activity as FakeActivitySession).onHistory =
      (revision, cursor, category) => history.activityHistory(
        expectedRevision: revision,
        category: category,
      );
}

final class _AcceptedChange extends _ReplacementMovement {
  _AcceptedChange(this.result);

  final MoveUnitResultView result;

  @override
  Future<MoveUnitResultView> moveUnit({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
    bool returnToSupply = false,
  }) async {
    moves.add((unitId, target));
    return result;
  }
}

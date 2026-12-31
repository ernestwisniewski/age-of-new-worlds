part of 'map_turn_withdrawal_test.dart';

void _turnSupplyMonitorChecks() {
  for (final mode in MatchTurnModeView.values) {
    test(
      '$mode remembers only an interrupted return for this player and session',
      () {
        final monitor = SupplyReturnMonitor();
        final session = Object();
        final before = _returnPlayer(1, queued: true, mode: mode);
        final stopped = _returnPlayer(2, mode: mode);
        monitor.observe(before, session: session);
        final other = _returnPlayer(2, actor: 'other', mode: mode);
        expect(monitor.review(other, session: session), isEmpty);
        expect(monitor.review(stopped, session: session).single.id, _commander);
        expect(monitor.review(stopped, session: session), isEmpty);

        monitor.observe(before, session: session);
        expect(monitor.review(stopped, session: Object()), isEmpty);
        monitor.observe(before, session: session);
        expect(
          monitor.review(
            _returnPlayer(2, supplied: true, mode: mode),
            session: session,
          ),
          isEmpty,
        );
      },
    );
  }

  test('a sequential round waits for this seat’s movement reset', () {
    final session = Object();
    final monitor = SupplyReturnMonitor();
    for (final eligible in [false, true]) {
      monitor.observe(_returnPlayer(1, queued: true), session: session);
      expect(
        monitor.review(
          _returnPlayer(2, queued: true, canEndTurn: eligible),
          session: session,
        ),
        isEmpty,
      );
      final stopped = _returnPlayer(2, revision: 2);
      expect(monitor.review(stopped, session: session).single.id, _commander);
      expect(monitor.review(stopped, session: session), isEmpty);
    }
  });

  test('defer blocked reviews and recheck position after a mixed alert', () {
    final session = Object();
    final monitor = SupplyReturnMonitor();
    monitor.observe(_returnPlayer(1, queued: true), session: session);
    expect(
      monitor.review(_returnPlayer(2, canEndTurn: false), session: session),
      isEmpty,
    );
    final stopped = _returnPlayer(2, revision: 2);
    final unit = monitor.review(stopped, session: session).single;
    final resume = {unit.id: unit.coordinate};
    expect(
      monitor
          .review(
            _returnPlayer(2, revision: 3),
            session: session,
            resume: resume,
          )
          .single
          .id,
      _commander,
    );
    expect(
      monitor.review(
        _returnPlayer(2, moved: true, revision: 4),
        session: session,
        resume: resume,
      ),
      isEmpty,
    );
  });

  test(
    'manual orders, cancellations and continued returns do not raise a stop',
    () {
      final session = Object();
      final monitor = SupplyReturnMonitor();
      final before = _returnPlayer(1, queued: true);
      final after = _returnPlayer(2);
      monitor.observe(
        _returnPlayer(1, queued: true, guarded: false),
        session: session,
      );
      expect(monitor.review(after, session: session), isEmpty);
      monitor.observe(before, session: session);
      monitor.observe(_returnPlayer(1, revision: 1), session: session);
      expect(
        monitor.review(_returnPlayer(2, revision: 2), session: session),
        isEmpty,
      );
      monitor.observe(before, session: session);
      expect(
        monitor.review(_returnPlayer(2, queued: true), session: session),
        isEmpty,
      );
      monitor.observe(before, session: session);
      expect(
        monitor.review(_returnPlayer(2, moved: true), session: session),
        isEmpty,
      );
    },
  );

  for (final alternative in [true, false]) {
    testWidgets(
      'stopped return offers a fresh preview only if safe, alternative=$alternative',
      (tester) async {
        final h = await _Harness.mount(
          tester,
          session: _returnSession(alternative),
          display: const MediaQueryData(
            size: Size(360, 640),
            disableAnimations: true,
          ),
        );
        _activityAfterUpdate(h, h.session.turnResult!.player!);
        final action = find.byKey(
          const ValueKey(('stopped-supply-return', _commander)),
        );
        expect(action, findsNothing);
        await tester.tap(_end);
        await tester.pumpAndSettle();
        expect(action, findsOneWidget);
        expect(find.text('Return to supply halted'), findsOneWidget);
        await tester.tap(action);
        await tester.pumpAndSettle();
        expect(action, findsNothing);
        final current = h.ready.interaction;
        expect(current.selectedUnitId, _commander);
        expect(current.returningToSupply, alternative);
        expect(current.route?.target, alternative ? (col: 1, row: 0) : null);
        expect(h.controller.canConfirmMove, alternative);
        if (!alternative) expect(find.byType(SnackBar), findsOneWidget);
        expect(h.session.unitActionCalls, 0);
        expect(h.session.endTurnCalls, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

PlayerMapView _returnPlayer(
  int turn, {
  bool queued = false,
  bool canEndTurn = true,
  bool guarded = true,
  bool supplied = false,
  bool moved = false,
  String actor = 'preview-player',
  int? revision,
  MatchTurnModeView mode = MatchTurnModeView.sequential,
}) {
  const oldTarget = (col: 0, row: 1);
  return PlayerMapView.preview(
    actorPlayerId: actor,
    turn: turn,
    turnMode: mode,
    canEndTurn: canEndTurn,
    stamp: testSessionStamp(revision: revision ?? turn - 1),
    pendingAction: null,
    units: [
      VisibleUnitView(
        id: _commander,
        name: 'Commander',
        ownerPlayerId: actor,
        kind: VisibleUnitKind.commander,
        coordinate: moved ? oldTarget : (col: 0, row: 0),
        movementUnits: queued ? 0 : 12,
        posture: VisibleUnitPosture.active,
        needsArmySupply: !supplied,
        hasArmySupply: supplied,
        queuedRoute: queued
            ? StoredUnitRouteView(
                kind: StoredUnitRouteKind.queued,
                supplyRecovery: guarded,
                target: oldTarget,
                steps: testRoutePlanView(target: oldTarget).steps,
                stepTurns: const [1, 2],
                roadStepIndices: const [],
              )
            : null,
      ),
    ],
  );
}

FakeGameSession _returnSession(bool alternative) {
  final next = _returnPlayer(2);
  return FakeGameSession.success(
    testMapScene().withPlayer(_returnPlayer(1, queued: true)),
    reachableResult: testReachableView(revision: 1),
    routeResult: testRoutePlanView(stamp: next.stamp),
    unitActionOptionsResult: UnitActionOptionsView(
      stamp: next.stamp,
      unitId: _commander,
      canFortify: true,
      canSkip: true,
      canCancel: false,
      canHeal: false,
      movementUnits: 12,
      movementUnitsPerPoint: 2,
      supply: const ArmySupplyView(
        status: ArmySupplyStatusView.outOfRange,
        source: null,
        distance: null,
        range: null,
        recoveryPerTurn: 1,
      ),
      supplyMap: ArmySupplyMapView(
        city: const {(col: 1, row: 0)},
        road: const {},
        path: const [],
        blockades: const {},
        threatened: const {},
        recovery: alternative
            ? ArmySupplyRecoveryView(
                path: const [(col: 0, row: 0), (col: 1, row: 0)],
                totalCostUnits: 4,
                estimatedTurns: 1,
                recoveryPerTurn: 2,
              )
            : null,
      ),
    ),
    turnResult: TurnCommandResultView.accepted(
      player: next,
      activities: const [],
      evidence: TurnKernelEvidenceView(
        processors: [],
        foundedCityIds: [],
        combatExecutionCount: 0,
        resetUnitIds: [_commander],
        movementExecutionCount: 0,
        invalidatedOrderUnitIds: [_commander],
        finishedAutoExploreUnitIds: [],
      ),
    ),
  );
}

part of 'map_turn_withdrawal_test.dart';

void _turnSupplyMonitorChecks() {
  const reason = SupplyReturnStopView.enemyRange;
  for (final mode in MatchTurnModeView.values) {
    test('$mode a restored stop appears once per actor, turn and session', () {
      final monitor = SupplyReturnMonitor();
      final session = Object();
      final player = _returnPlayer(8, stop: reason, mode: mode);
      final other = _returnPlayer(8, stop: reason, mode: mode, actor: 'other');
      expect(monitor.review(player, session: session).single.id, _commander);
      expect(monitor.review(other, session: session).single.id, _commander);
      expect(monitor.review(player, session: session), isEmpty);
      expect(monitor.review(player, session: Object()).single.id, _commander);
      final next = _returnPlayer(9, stop: reason, mode: mode);
      final fresh = SupplyReturnMonitor();
      fresh.review(player, session: session);
      expect(fresh.review(next, session: session).single.id, _commander);
    });

    test('$mode a later resync can add a stop without repeating it', () {
      final monitor = SupplyReturnMonitor();
      final session = Object();
      List<VisibleUnitView> review(PlayerMapView view) =>
          monitor.review(view, session: session);
      expect(review(_returnPlayer(1, queued: true, mode: mode)), isEmpty);
      // A disappearing order on its own is not proof of interruption.
      expect(review(_returnPlayer(2, mode: mode)), isEmpty);
      final stopped = _returnPlayer(2, revision: 12, mode: mode, stop: reason);
      expect(review(stopped).single.supplyReturnStop, reason);
      expect(
        review(_returnPlayer(2, revision: 13, mode: mode, stop: reason)),
        isEmpty,
      );
    });
  }

  test('private, blocked or superseded stops do not consume the alert', () {
    final session = Object();
    final monitor = SupplyReturnMonitor();
    final stopped = _returnPlayer(2, stop: reason);
    for (final player in [
      targetFeedbackPlayer(stopped, actorPlayerId: 'other'),
      targetFeedbackPlayer(
        stopped,
        fog: MapFogView(
          enabled: true,
          visibleHexes: const [],
          discoveredHexes: const [(col: 0, row: 0)],
        ),
      ),
      _returnPlayer(2, stop: reason, canEndTurn: false),
      _returnPlayer(2, stop: reason, queued: true),
      _returnPlayer(2, stop: reason, supplied: true),
    ]) {
      expect(monitor.review(player, session: session), isEmpty);
    }
    expect(monitor.review(stopped, session: session).single.id, _commander);
  });

  test('mixed review resumes only the same unresolved stop', () {
    final session = Object();
    final monitor = SupplyReturnMonitor();
    final stopped = _returnPlayer(2, stop: reason);
    final unit = monitor.review(stopped, session: session).single;
    List<VisibleUnitView> resume(PlayerMapView current) => monitor.review(
      current,
      session: session,
      resume: {unit.id: unit.coordinate},
    );
    expect(
      resume(_returnPlayer(2, revision: 3, stop: reason)).single.id,
      _commander,
    );
    expect(
      resume(_returnPlayer(2, revision: 4, stop: reason, moved: true)),
      isEmpty,
    );
    expect(resume(_returnPlayer(2, revision: 5)), isEmpty);
  });

  test('each supply interruption has a distinct message in every locale', () {
    for (final locale in AonwLocalizations.supportedLocales) {
      final l10n = lookupAonwLocalizations(locale);
      final labels = {
        for (final value in SupplyReturnStopView.values)
          l10n.supplyReturnReason(value.name),
      };
      expect(
        labels,
        hasLength(SupplyReturnStopView.values.length),
        reason: locale.toString(),
      );
      expect(labels, isNot(contains('')));
    }
  });

  testWidgets('a restored stop remains in unit details after dismissal', (
    tester,
  ) async {
    final h = await _Harness.mount(
      tester,
      session: _returnSession(true, restored: true),
      automatic: true,
      display: const MediaQueryData(
        size: Size(320, 600),
        textScaler: TextScaler.linear(2),
        disableAnimations: true,
      ),
    );
    final cause = find.text('The destination lost its supply.');
    expect(cause, findsOneWidget);
    expect(h.session.unitActionOptionsCalls, 0);
    await tester.tap(find.byKey(const ValueKey('turn-route-close')));
    await tester.pumpAndSettle();
    expect(cause, findsNothing);
    h.controller.selectUnit(_commander);
    await tester.pumpAndSettle();
    h.controller.inspectSelectedUnit(_commander);
    await tester.pumpAndSettle();
    final details = find.byKey(const ValueKey('unit-supply-return-stop'));
    await tester.ensureVisible(cause);
    await tester.pumpAndSettle();
    expect(find.descendant(of: details, matching: cause), findsOneWidget);
    expect(find.byKey(const ValueKey('turn-route-risks')), findsNothing);
    expect(h.session.endTurnCalls, 0);
    expect(h.session.unitActionCalls, 0);
    expect(tester.takeException(), isNull);
  });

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
        expect(
          find.text('Part of the route came within enemy attack range.'),
          findsOneWidget,
        );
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
  SupplyReturnStopView? stop,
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
        supplyReturnStop: stop,
        queuedRoute: queued
            ? StoredUnitRouteView(
                kind: StoredUnitRouteKind.queued,
                supplyRecovery: true,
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

FakeGameSession _returnSession(bool alternative, {bool restored = false}) {
  final next = _returnPlayer(
    2,
    stop: restored
        ? SupplyReturnStopView.supplyLost
        : SupplyReturnStopView.enemyRange,
  );
  return FakeGameSession.success(
    testMapScene().withPlayer(restored ? next : _returnPlayer(1, queued: true)),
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

part of 'map_turn_withdrawal_test.dart';

void _withdrawalRouteChecks() {
  final search = find.byKey(const ValueKey('withdrawal-find-route'));
  final plan = find.byKey(const ValueKey('withdrawal-suggested-route'));
  final confirm = find.byKey(const ValueKey('confirm-move'));
  final cancel = find.byKey(const ValueKey('cancel-map-decision'));

  testWidgets('the turn review explains why a spent unit cannot leave', (
    tester,
  ) async {
    final h = await _Harness.mount(tester);
    await h.open(tester);
    await tester.tap(_unit(_commander));
    await tester.pumpAndSettle();
    expect(find.text('No withdrawal tile this turn'), findsOneWidget);
    expect(
      find.text('The unit does not have enough movement remaining.'),
      findsOneWidget,
    );
    expect(h.ready.interaction.moveTargeting, isFalse);
    expect(search, findsNothing);
    expect(confirm, findsNothing);
    expect(h.session.endTurnCalls, 0);
  });

  testWidgets('no free visible step explains why search is unavailable', (
    tester,
  ) async {
    final movement = _WithdrawalMovement(tiles: const []);
    await movement.selectCommander(tester);
    expect(find.text('No free, visible tile in reach'), findsOneWidget);
    expect(search, findsNothing);
    expect(movement.requests, 0);
  });

  for (final (due, risk) in [
    (8, 'high risk'),
    (9, 'tight deadline'),
    (11, 'low risk'),
  ]) {
    testWidgets('a longer withdrawal shows $risk against turn $due', (
      tester,
    ) async {
      final movement = _LongWithdrawal();
      final h = await movement.selectCommander(tester, due: due);
      expect(find.text('No withdrawal tile this turn'), findsOneWidget);
      expect(
        find.text('Tiles too close to cities covered by promises'),
        findsOneWidget,
      );
      expect(movement.requests, 0);
      await tester.tap(search);
      await tester.pumpAndSettle();
      expect(plan, findsOneWidget);
      expect(find.text('Suggested route · $risk'), findsOneWidget);
      expect(
        find.text('Berlin · leave the area on turn 9 · due on turn $due'),
        findsOneWidget,
      );
      expect(h.ready.interaction.route?.target, _LongWithdrawal.best);
      expect(movement.requests, inInclusiveRange(2, 8));
      expect(h.ready.interaction.withdrawalSuggested, isTrue);
      expect(movement.moves, isEmpty);
      final requests = movement.requests;
      await tester.tap(plan);
      await tester.pumpAndSettle();
      final camera = h.game.mapCamera;
      expect(camera.hexAtScreen(camera.viewportCenter!), _LongWithdrawal.best);
      expect(movement.requests, requests);
      expect(movement.moves, isEmpty);
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(plan, findsNothing);
      expect(h.ready.interaction.withdrawalSuggested, isFalse);
      expect(movement.moves, isEmpty);
      expect(h.session.diplomacyCommandCalls, 0);
      expect(h.session.endTurnCalls, 0);
    });
  }

  for (final (size, scale) in [
    (const Size(415, 750), 1.5),
    (const Size(320, 600), 2.0),
    (const Size(320, 720), 1.2),
    (const Size(568, 320), 2.0),
  ]) {
    testWidgets('long withdrawal fits $size with text scale $scale', (
      tester,
    ) async {
      final movement = _LongWithdrawal();
      await movement.selectCommander(
        tester,
        display: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(scale),
          disableAnimations: true,
        ),
      );
      if (search.evaluate().isEmpty) {
        await tester.tap(find.byKey(const ValueKey('map-selection-summary')));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(search);
      await tester.pumpAndSettle();
      await tester.tap(search);
      await tester.pumpAndSettle();
      expect(plan, findsOneWidget);
      expect(confirm.hitTestable(), findsOneWidget);
      expect(cancel.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(movement.moves, isEmpty);
    });
  }

  testWidgets('Enter returns to the suggested tile without confirming', (
    tester,
  ) async {
    final movement = _LongWithdrawal();
    final h = await movement.selectCommander(tester);
    final control = find.ancestor(of: search, matching: find.byType(InkWell));
    final focus = tester.widget<InkWell>(control).focusNode!;
    focus.requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(plan, findsOneWidget);
    expect(focus.hasFocus, isTrue);
    final requests = movement.requests;
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(h.ready.interaction.route?.target, _LongWithdrawal.best);
    expect(movement.requests, requests);
    expect(movement.moves, isEmpty);
  });

  testWidgets('a proposed withdrawal requires separate confirmation', (
    tester,
  ) async {
    final movement = _LongWithdrawal();
    await movement.selectCommander(tester);
    await tester.tap(search);
    await tester.pumpAndSettle();
    expect(movement.moves, isEmpty);
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(movement.moves, [(_commander, _LongWithdrawal.best)]);
    expect(plan, findsNothing);
  });

  testWidgets(
    'an unavailable route leaves targeting and manual movement intact',
    (tester) async {
      final movement = _LongWithdrawal(blocked: true);
      final h = await movement.selectCommander(tester);
      await tester.tap(search);
      await tester.pumpAndSettle();
      expect(
        find.text('No route found to nearby visible tiles'),
        findsOneWidget,
      );
      expect(h.ready.interaction.selected, _stack);
      expect(h.ready.interaction.moveTargeting, isTrue);
      expect(h.ready.interaction.movementError, isNull);
      expect(confirm, findsNothing);
      expect(movement.moves, isEmpty);
    },
  );

  testWidgets('a search can be retried after a network failure', (
    tester,
  ) async {
    final movement = _LongWithdrawal()..offline = true;
    await movement.selectCommander(tester);
    await tester.tap(search);
    await tester.pumpAndSettle();
    expect(find.text('Could not check routes. Try again.'), findsOneWidget);
    expect(confirm, findsNothing);
    movement.offline = false;
    await tester.tap(search);
    await tester.pumpAndSettle();
    expect(plan, findsOneWidget);
    expect(movement.moves, isEmpty);
  });

  testWidgets(
    'a slow search ignores repeat taps and yields to a new selection',
    (tester) async {
      final gate = Completer<void>();
      final movement = _LongWithdrawal(waitFor: gate.future);
      final h = await movement.selectCommander(tester);
      await tester.tap(search);
      await tester.tap(search);
      await tester.pump();
      expect(movement.requests, 1);
      expect(find.text('Checking routes…'), findsOneWidget);
      h.controller.select(null);
      await tester.pump();
      gate.complete();
      await tester.pumpAndSettle();
      expect(h.ready.interaction.selectedUnitId, isNull);
      expect(plan, findsNothing);
      expect(confirm, findsNothing);
      expect(movement.requests, 1);
    },
  );
}

final class _LongWithdrawal extends _WithdrawalMovement {
  _LongWithdrawal({this.blocked = false, super.waitFor})
    : super(tiles: [withdrawalTiles.last]);

  static const best = (col: 0, row: 0);
  final bool blocked;
  bool offline = false;

  @override
  Future<_Harness> selectCommander(
    WidgetTester tester, {
    int due = 9,
    MediaQueryData? display,
  }) async {
    final h = await _Harness.mount(
      tester,
      pending: true,
      movement: this,
      due: due,
      display: display,
    );
    h.controller.selectUnit(_commander);
    await tester.pumpAndSettle();
    return h;
  }

  @override
  Future<RoutePlanView> routePlan({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) async {
    requests++;
    await waitFor;
    if (offline) {
      throw const MovementSessionException(
        code: 'offline',
        message: 'Unavailable',
      );
    }
    if (blocked || (target != best && target != (col: 0, row: 1))) {
      throw const MovementSessionException(
        code: 'move_path_not_found',
        message: 'Blocked',
      );
    }
    final cost = target == best ? 14 : 16;
    return RoutePlanView(
      stamp: testSessionStamp(),
      unitId: unitId,
      target: target,
      destination: target,
      totalCostUnits: cost,
      availableMovementUnits: 12,
      remainingMovementUnits: 0,
      estimatedTurns: 2,
      stepTurns: const [1, 1, 2],
      roadStepIndices: const [],
      steps: [
        const MovementStepView(
          coordinate: _stack,
          enterCostUnits: 0,
          cumulativeCostUnits: 0,
        ),
        const MovementStepView(
          coordinate: (col: 1, row: 0),
          enterCostUnits: 12,
          cumulativeCostUnits: 12,
        ),
        MovementStepView(
          coordinate: target,
          enterCostUnits: cost - 12,
          cumulativeCostUnits: cost,
        ),
      ],
    );
  }
}

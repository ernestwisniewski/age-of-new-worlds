part of 'map_turn_withdrawal_test.dart';

void _turnRouteChangeChecks() {
  final search = find.byKey(const ValueKey(('turn-route-find', _commander)));
  final confirm = find.byKey(const ValueKey('turn-route-confirm'));
  final retry = find.byKey(const ValueKey('turn-route-retry'));
  final back = find.byKey(const ValueKey('turn-route-back'));
  final current = find.byKey(const ValueKey('turn-route-current'));
  final proposed = find.byKey(const ValueKey('turn-route-proposed'));

  Future<void> compare(WidgetTester tester) async {
    await tester.ensureVisible(search);
    await tester.pumpAndSettle();
    await tester.tap(search);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('turn-route-comparison')), findsOneWidget);
  }

  for (final changed in [false, true]) {
    testWidgets('compare and confirm one safer route, changed=$changed', (
      tester,
    ) async {
      final movement = _ReplacementMovement(changed: changed);
      final h = await movement.open(tester);
      final player = h.ready.recipient;
      expect(movement.requests, 0);
      await compare(tester);
      expect(find.byKey(const ValueKey('turn-route-inset')), findsOneWidget);
      for (final label in [
        'Current order',
        '5 turns',
        '28 movement points',
        'Berlin · planned stop on turn 9 · withdrawal due on turn 9',
      ]) {
        expect(
          find.descendant(of: current, matching: find.text(label)),
          findsOneWidget,
        );
      }
      for (final label in [
        'Proposed route',
        '3 turns',
        '10.5 movement points',
        'No known risks at planned stops',
      ]) {
        expect(
          find.descendant(of: proposed, matching: find.text(label)),
          findsOneWidget,
        );
      }
      expect(
        find.text(
          changed
              ? 'The destination will change. The unit will stop at the new destination.'
              : 'The route will change, but the destination stays the same.',
        ),
        findsOneWidget,
      );
      expect(h.ready.recipient, same(player));
      expect(h.ready.interaction.selectedUnitId, isNull);
      expect(movement.moves, isEmpty);
      final button = tester.widget<AonwButton>(confirm);
      expect(button.label, changed ? 'Change destination' : 'Change order');
      await tester.tap(confirm);
      button.onPressed!();
      await tester.pumpAndSettle();
      expect(movement.moves, [(_commander, (col: 9, row: changed ? 3 : 2))]);
      expect(confirm, findsNothing);
      expect(h.session.unitActionCalls, 0);
      expect(h.session.logisticsCommandCalls, 0);
      expect(h.session.endTurnCalls, 0);
    });
  }

  testWidgets('back discards a pending safer route even if it arrives later', (
    tester,
  ) async {
    final gate = Completer<void>();
    final movement = _ReplacementMovement(waitFor: gate.future);
    final h = await movement.open(tester);
    await tester.tap(search);
    await tester.pump();
    expect(find.text('Checking routes…'), findsOneWidget);
    expect(movement.requests, 1);
    await tester.tap(back);
    await tester.pump();
    gate.complete();
    await tester.pumpAndSettle();
    expect(search, findsOneWidget);
    expect(confirm, findsNothing);
    expect(movement.requests, 1);
    expect(movement.moves, isEmpty);
    expect(h.session.endTurnCalls, 0);
  });

  testWidgets('blocked paths leave the current order without a retry prompt', (
    tester,
  ) async {
    final movement = _ReplacementMovement(unavailable: true);
    final h = await movement.open(tester);
    final player = h.ready.recipient;
    await compare(tester);
    expect(find.textContaining('No safer route found'), findsOneWidget);
    expect(retry, findsNothing);
    expect(confirm, findsNothing);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(search, findsOneWidget);
    expect(h.ready.recipient, same(player));
    expect(movement.moves, isEmpty);
  });

  testWidgets('retry a failed route lookup without issuing an order', (
    tester,
  ) async {
    final movement = _ReplacementMovement()..offline = true;
    await movement.open(tester);
    await compare(tester);
    expect(find.text('Could not check routes. Try again.'), findsOneWidget);
    expect(confirm, findsNothing);
    movement.offline = false;
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(proposed, findsOneWidget);
    expect(retry, findsNothing);
    final stale = tester.widget<AonwButton>(confirm).onPressed!;
    await tester.tap(back);
    await tester.pumpAndSettle();
    stale();
    await tester.pumpAndSettle();
    expect(search, findsOneWidget);
    expect(movement.moves, isEmpty);
  });

  testWidgets(
    'a compact comparison fits both estimates above the map and scrolls with the gamepad',
    (tester) async {
      final movement = _ReplacementMovement(changed: true);
      final h = await movement.open(
        tester,
        display: const MediaQueryData(
          size: Size(568, 320),
          disableAnimations: true,
        ),
      );
      await compare(tester);
      expect(find.text('28 movement points').hitTestable(), findsOneWidget);
      expect(find.text('10.5 movement points').hitTestable(), findsOneWidget);
      final inset = find.byKey(const ValueKey('turn-route-inset'));
      final top = tester.getTopLeft(inset).dy;
      h.input.add(MapInputCommand.cursorDown);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(inset).dy, lessThan(top));
      h.input.add(MapInputCommand.cancel);
      await tester.pumpAndSettle();
      expect(search, findsOneWidget);
      expect(confirm, findsNothing);
      expect(movement.moves, isEmpty);
    },
  );

  for (final size in [const Size(320, 600), const Size(568, 320)]) {
    testWidgets('route comparison stays usable at 200% on $size', (
      tester,
    ) async {
      final movement = _ReplacementMovement(changed: true);
      await movement.open(
        tester,
        display: MediaQueryData(
          size: size,
          textScaler: const TextScaler.linear(2),
          disableAnimations: true,
        ),
      );
      await compare(tester);
      final safety = find.text('No known risks at planned stops');
      await tester.ensureVisible(safety);
      await tester.pumpAndSettle();
      expect(safety.hitTestable(), findsOneWidget);
      expect(confirm.hitTestable(), findsOneWidget);
      expect(back.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(movement.moves, isEmpty);
    });
  }
}

final class _ReplacementMovement extends _WithdrawalMovement {
  _ReplacementMovement({
    this.changed = false,
    this.unavailable = false,
    super.waitFor,
  });

  final bool changed;
  final bool unavailable;
  bool offline = false;

  Future<_Harness> open(WidgetTester tester, {MediaQueryData? display}) =>
      _Harness.mount(
        tester,
        session: _routeSession(),
        movement: this,
        display: display,
      );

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
    if (unavailable || target != (col: 9, row: changed ? 3 : 2)) {
      throw const MovementSessionException(
        code: 'move_path_not_found',
        message: 'Blocked',
      );
    }
    // Stop at (6,3) on the next turn instead of (4,2) near Berlin.
    final path = [
      (col: 2, row: 2),
      (col: 3, row: 2),
      for (var col = 4; col <= 8; col++) (col: col, row: 3),
      target,
    ];
    return RoutePlanView(
      stamp: testSessionStamp(revision: expectedRevision),
      unitId: unitId,
      target: target,
      destination: target,
      totalCostUnits: 21,
      availableMovementUnits: 0,
      remainingMovementUnits: 0,
      estimatedTurns: 3,
      stepTurns: const [1, 2, 2, 2, 2, 3, 3, 3],
      roadStepIndices: const [],
      steps: [
        for (var index = 0; index < path.length; index++)
          MovementStepView(
            coordinate: path[index],
            enterCostUnits: index == 0 ? 0 : 3,
            cumulativeCostUnits: index * 3,
          ),
      ],
    );
  }
}

part of 'map_turn_withdrawal_test.dart';

void _turnRoutePairChecks() {
  const safe = _PriorityMovement.safety;
  const fast = _PriorityMovement.speed;
  const cheap = _PriorityMovement.cost;
  final search = find.byKey(const ValueKey(('turn-route-find', _commander)));
  final show = find.byKey(const ValueKey('turn-route-show-map'));
  final confirm = find.byKey(const ValueKey('turn-route-confirm'));
  Finder control(String key) => find.byKey(ValueKey('turn-route-map-$key'));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await Scrollable.ensureVisible(tester.element(finder), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> pair(WidgetTester tester) async {
    await tap(tester, search);
    await tap(tester, show);
    await tap(tester, control('add'));
  }

  void check(_Harness h, MapHexCoordinate primary, MapHexCoordinate? other) {
    final review = h.game.world.debugScene!.routeReview!;
    expect(review.target, primary);
    expect(review.secondary?.target, other);
    expect(review.focusedTurn, isNull);
    expect(review.secondaryFocused, isFalse);
  }

  testWidgets(
    'route pair compares shared segments and exposure by arrival turn',
    (tester) async {
      final movement = _PriorityMovement();
      final h = await movement.open(tester);
      await pair(tester);
      check(h, safe, fast);
      expect(h.game.world.debugScene!.routeReview!.hasSharedEdges, isFalse);
      expect(find.text('Shared segment'), findsNothing);
      expect(tester.widget<Text>(control('difference')).data, '−1 turn');
      expect(find.byTooltip('Next comparison route'), findsOneWidget);
      await tap(tester, control('next-route'));
      check(h, safe, cheap);
      expect(h.game.world.debugScene!.routeReview!.hasSharedEdges, isTrue);
      expect(find.text('Shared segment'), findsOneWidget);
      expect(tester.widget<Text>(control('difference')).data, 'Same time');

      // Both routes end a move on turn 9. Only the cheaper one stops
      // next to the withdrawal zone, so the two labels must stay distinct.
      for (final (step, turn, second, risk) in [
        ('next', 9, false, 'No known danger'),
        ('next', 9, true, 'Near danger'),
        ('next', 10, false, 'No known danger'),
        ('next', 10, true, 'No known danger'),
        ('previous', 10, false, 'No known danger'),
      ]) {
        await tap(tester, control(step));
        final review = h.game.world.debugScene!.routeReview!;
        expect(review.focusedTurn, turn);
        expect(review.secondaryFocused, second);
        for (final label in [risk, 'Route ${second ? 3 : 1}', 'Turn $turn']) {
          expect(
            find.descendant(of: control('all'), matching: find.text(label)),
            findsOneWidget,
          );
        }
      }
      await tap(tester, control('all'));
      check(h, safe, cheap);
      await tap(tester, control('previous-route'));
      check(h, safe, fast);
      expect(movement.moves, isEmpty);
      expect(h.session.endTurnCalls, 0);
    },
  );

  testWidgets(
    'route pair tapping the second destination never selects its order',
    (tester) async {
      final movement = _PriorityMovement();
      final h = await movement.open(tester);
      await tap(tester, search);
      await tap(tester, show);
      final stale = tester.widget<AonwButton>(confirm).onPressed!;
      await tap(tester, control('add'));
      final point = h.game.debugScreenForHex(fast)!;
      await tester.tapAt(Offset(point.x, point.y));
      await tester.pumpAndSettle();
      final review = h.game.world.debugScene!.routeReview!;
      expect(review.focusedTurn, 9);
      expect(review.secondaryFocused, isTrue);
      expect(h.ready.interaction.selectedUnitId, isNull);
      stale();
      await tester.pumpAndSettle();
      expect(movement.moves, isEmpty);
      await tap(tester, confirm);
      expect(movement.moves, [(_commander, safe)]);
      expect(h.session.logisticsCommandCalls, 0);
      expect(h.session.endTurnCalls, 0);
    },
  );

  testWidgets('route pair swapping only issues the new primary once', (
    tester,
  ) async {
    final movement = _PriorityMovement();
    final h = await movement.open(tester);
    await tap(tester, search);
    final probes = movement.requests;
    final options = h.session.logisticsOptionCalls;
    await tap(tester, show);
    await tap(tester, control('add'));
    final stale = tester.widget<AonwButton>(confirm).onPressed!;
    await tap(tester, control('swap'));
    check(h, fast, safe);
    expect(tester.widget<AonwButton>(confirm).label, 'Change destination');
    expect(tester.widget<Text>(control('difference')).data, '+1 turn');
    await tap(tester, control('next-route'));
    check(h, fast, cheap);
    stale();
    await tester.pumpAndSettle();
    expect(movement.moves, isEmpty);
    expect(movement.requests, probes);
    expect(h.session.logisticsOptionCalls, options);
    final repeat = tester.widget<AonwButton>(confirm).onPressed!;
    await tester.tap(confirm);
    repeat();
    await tester.pumpAndSettle();
    expect(movement.moves, [(_commander, fast)]);
    expect(h.game.world.debugScene!.routeReview, isNull);
  });

  testWidgets('route pair supports Escape and gamepad cancel after swapping', (
    tester,
  ) async {
    final movement = _PriorityMovement();
    final h = await movement.open(tester);
    await pair(tester);
    await tap(tester, control('swap'));
    await tap(tester, control('next'));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(h.game.world.debugScene!.routeReview, isNull);
    await tap(tester, show);
    check(h, fast, safe);
    h.input.add(MapInputCommand.cancel);
    await tester.pumpAndSettle();
    expect(show, findsOneWidget);
    expect(h.game.world.debugScene!.routeReview, isNull);
    expect(movement.moves, isEmpty);
    expect(h.session.endTurnCalls, 0);
  });

  testWidgets('route pair survives Back but respects a new priority or row', (
    tester,
  ) async {
    final movement = _PriorityMovement();
    final h = await movement.open(tester);
    await pair(tester);
    final probes = movement.requests;
    await tap(tester, control('next-route'));
    await tap(tester, control('compare'));
    await tap(tester, show);
    check(h, safe, cheap);
    await tap(tester, control('compare'));
    await tap(
      tester,
      find.byKey(const ValueKey(('turn-route-priority', 'cost'))),
    );
    await tap(tester, show);
    check(h, cheap, null);
    await tap(tester, control('add'));
    check(h, cheap, fast);
    await tap(tester, control('compare'));
    final row = find.byKey(const ValueKey(('turn-route-option', safe)));
    await tap(tester, find.ancestor(of: row, matching: find.byType(InkWell)));
    await tap(tester, show);
    check(h, safe, null);
    // The last option in cost order wraps to the first.
    await tap(tester, control('add'));
    check(h, safe, cheap);
    expect(movement.moves, isEmpty);
    expect(movement.requests, probes);
  });

  testWidgets('route pair cannot leak to a single offer at the same revision', (
    tester,
  ) async {
    final movement = _PriorityMovement();
    await movement.open(tester);
    await pair(tester);
    final stale = tester.widget<AonwButton>(confirm).onPressed!;
    final next = _ReplacementMovement();
    final h = await next.open(tester);
    await tap(tester, search);
    await tap(tester, show);
    stale();
    await tester.pumpAndSettle();
    expect(control('add'), findsNothing);
    expect(control('swap'), findsNothing);
    expect(h.game.world.debugScene!.routeReview!.secondary, isNull);
    expect(movement.moves, isEmpty);
    expect(next.moves, isEmpty);
  });

  testWidgets('a route pair with exactly two offers can swap but not cycle', (
    tester,
  ) async {
    final movement = _TwoRoutes();
    final h = await movement.open(tester);
    await pair(tester);
    check(h, safe, fast);
    expect(control('next-route'), findsNothing);
    expect(control('previous-route'), findsNothing);
    await tap(tester, control('swap'));
    check(h, fast, safe);
    await tap(tester, control('remove'));
    check(h, fast, null);
    await tap(tester, control('next-route'));
    check(h, safe, null);
    expect(movement.moves, isEmpty);
  });

  for (final size in [const Size(320, 600), const Size(568, 320)]) {
    testWidgets('route pair controls work at 200% on $size', (tester) async {
      final movement = _PriorityMovement();
      final h = await movement.open(
        tester,
        display: MediaQueryData(
          size: size,
          textScaler: const TextScaler.linear(2),
          disableAnimations: true,
        ),
      );
      await pair(tester);
      await tap(tester, control('next-route'));
      expect(control('swap').hitTestable(), findsOneWidget);
      await tap(tester, control('swap'));
      check(h, cheap, safe);
      await tap(tester, control('next'));
      expect(control('compare').hitTestable(), findsOneWidget);
      expect(confirm.hitTestable(), findsOneWidget);
      await tap(tester, control('remove'));
      check(h, cheap, null);
      expect(control('add'), findsOneWidget);
      expect(control('swap'), findsNothing);
      expect(movement.moves, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }
}

final class _TwoRoutes extends _PriorityMovement {
  @override
  Future<RoutePlanView> routePlan({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) async {
    if (target == _PriorityMovement.cost) {
      throw const MovementSessionException(
        code: 'move_path_not_found',
        message: 'Blocked',
      );
    }
    return super.routePlan(
      expectedRevision: expectedRevision,
      unitId: unitId,
      target: target,
    );
  }
}

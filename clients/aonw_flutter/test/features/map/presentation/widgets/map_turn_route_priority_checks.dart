part of 'map_turn_withdrawal_test.dart';

void _turnRoutePriorityChecks() {
  const safe = _PriorityMovement.safety;
  const fast = _PriorityMovement.speed;
  const cheap = _PriorityMovement.cost;
  final search = find.byKey(const ValueKey(('turn-route-find', _commander)));
  final confirm = find.byKey(const ValueKey('turn-route-confirm'));
  final back = find.byKey(const ValueKey('turn-route-back'));
  Finder priority(String name) =>
      find.byKey(ValueKey(('turn-route-priority', name)));
  Finder option(MapHexCoordinate target) =>
      find.byKey(ValueKey(('turn-route-option', target)));
  Finder optionButton(MapHexCoordinate target) =>
      find.ancestor(of: option(target), matching: find.byType(InkWell));

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await Scrollable.ensureVisible(tester.element(finder), alignment: .5);
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, Finder finder) async {
    await reveal(tester, finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> selected(WidgetTester tester, Finder finder) async {
    await reveal(tester, finder);
    expect(tester.getSemantics(finder), isSemantics(isSelected: true));
  }

  testWidgets(
    'priority reorders existing previews and selects the best match without issuing commands',
    (tester) async {
      final movement = _PriorityMovement();
      final h = await movement.open(tester);
      final original = h.ready.recipient;
      await choose(tester, search);
      final queries = movement.requests;
      expect(queries, inInclusiveRange(3, 8));

      for (final (index, (name, winner, second, last)) in [
        ('safety', safe, fast, cheap),
        ('speed', fast, safe, cheap),
        ('cost', cheap, fast, safe),
        ('safety', safe, fast, cheap),
      ].indexed) {
        if (index > 0) {
          await choose(tester, priority(name));
        }
        await selected(tester, priority(name));
        await selected(tester, option(winner));
        // A route keeps its number even as the order changes.
        final number = [safe, fast, cheap].indexOf(winner) + 1;
        expect(find.text('Selected route $number'), findsOneWidget);
        final firstY = tester.getTopLeft(option(winner)).dy;
        final secondY = tester.getTopLeft(option(second)).dy;
        expect(firstY, lessThan(secondY));
        expect(secondY, lessThan(tester.getTopLeft(option(last)).dy));
        expect(
          tester.widget<AonwButton>(confirm).label,
          winner == safe ? 'Change order' : 'Change destination',
        );
      }
      expect(movement.requests, queries);
      expect(h.session.logisticsOptionCalls, 1);
      expect(h.ready.recipient, same(original));
      expect(h.ready.interaction.selectedUnitId, isNull);
      expect(movement.moves, isEmpty);
      expect(h.session.logisticsCommandCalls, 0);
      expect(h.session.endTurnCalls, 0);
    },
  );

  testWidgets(
    'the gamepad chooses a priority before confirming its recommendation',
    (tester) async {
      final movement = _PriorityMovement();
      final h = await movement.open(tester);
      await choose(tester, search);

      // Start on Safety. Going right must focus Speed, never Confirm.
      h.input.add(MapInputCommand.cursorRight);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(priority('speed')),
        isSemantics(isFocused: true),
      );
      h.input.add(MapInputCommand.activate);
      await tester.pumpAndSettle();
      await selected(tester, priority('speed'));
      await selected(tester, option(fast));
      // Reordering must preserve the visual focus order, with the footer last.
      for (final next in [
        priority('cost'),
        option(fast),
        option(safe),
        option(cheap),
        back,
        find.byKey(const ValueKey('turn-route-show-map')),
        confirm,
      ]) {
        h.input.add(MapInputCommand.cursorDown);
        await tester.pumpAndSettle();
        expect(tester.getSemantics(next), isSemantics(isFocused: true));
      }
      expect(movement.moves, isEmpty);
      h.input.add(MapInputCommand.activate);
      await tester.pumpAndSettle();
      expect(movement.moves, [(_commander, fast)]);
    },
  );

  testWidgets('each alternative shows its own time, scaled cost and exposure', (
    tester,
  ) async {
    final movement = _PriorityMovement();
    await movement.open(tester);
    await choose(tester, search);
    for (final (target, turns, points, exposure) in [
      (safe, 3, 12, 0),
      (fast, 2, 10, 0),
      (cheap, 3, 9, 1),
    ]) {
      for (final label in [
        '$turns turns',
        '$points movement points',
        'Stops near danger · $exposure',
      ]) {
        expect(
          find.descendant(of: option(target), matching: find.text(label)),
          findsOneWidget,
        );
      }
    }
    expect(movement.moves, isEmpty);
  });

  testWidgets(
    'confirm dispatches only the manually selected row, even after reordering',
    (tester) async {
      final movement = _PriorityMovement();
      await movement.open(tester);
      await choose(tester, search);
      final original = tester.widget<AonwButton>(confirm).onPressed!;
      await choose(tester, priority('speed'));
      final quickest = tester.widget<AonwButton>(confirm).onPressed!;
      await choose(tester, optionButton(cheap));
      await selected(tester, option(cheap));
      expect(find.text('Selected route 3'), findsOneWidget);
      original();
      quickest();
      await tester.pumpAndSettle();
      expect(movement.moves, isEmpty);
      final submit = tester.widget<AonwButton>(confirm).onPressed!;
      await tester.tap(confirm);
      submit();
      await tester.pumpAndSettle();
      expect(movement.moves, [(_commander, cheap)]);
      expect(confirm, findsNothing);
    },
  );

  for (final size in [const Size(320, 600), const Size(568, 320)]) {
    testWidgets(
      'route priorities remain usable at 200% and gamepad Back keeps the order on $size',
      (tester) async {
        final movement = _PriorityMovement();
        final h = await movement.open(
          tester,
          display: MediaQueryData(
            size: size,
            textScaler: const TextScaler.linear(2),
            disableAnimations: true,
          ),
        );
        await choose(tester, search);
        await choose(tester, priority('cost'));
        await selected(tester, option(cheap));
        await choose(tester, optionButton(safe));
        await selected(tester, option(safe));
        expect(confirm.hitTestable(), findsOneWidget);
        expect(back.hitTestable(), findsOneWidget);
        final stale = tester.widget<AonwButton>(confirm).onPressed!;
        h.input.add(MapInputCommand.cancel);
        await tester.pumpAndSettle();
        stale();
        await tester.pumpAndSettle();
        expect(search, findsOneWidget);
        expect(confirm, findsNothing);
        expect(movement.moves, isEmpty);
        expect(h.session.endTurnCalls, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

final class _PriorityMovement extends _WithdrawalMovement {
  static const safety = (col: 9, row: 2);
  static const speed = (col: 9, row: 3);
  static const cost = (col: 8, row: 2);

  Future<_Harness> open(
    WidgetTester tester, {
    MediaQueryData? display,
    FakeGameSession? session,
  }) => _Harness.mount(
    tester,
    session: session ?? _routeSession(),
    movement: this,
    display: display,
  );

  // Column, row, entry cost and calendar turn. The spent commander has
  // 16 movement units next turn. Only the cheapest route stops just
  // outside Berlin's withdrawal zone, on (6,2).
  static final _paths = {
    safety: [
      (2, 2, 0, 1),
      (3, 2, 3, 2),
      (4, 2, 3, 2),
      (5, 2, 4, 2),
      (6, 3, 3, 2),
      (7, 3, 3, 2),
      (8, 3, 4, 3),
      (9, 2, 4, 3),
    ],
    speed: [
      (2, 2, 0, 1),
      (2, 3, 2, 2),
      (3, 3, 2, 2),
      (4, 4, 2, 2),
      (5, 4, 2, 2),
      (6, 4, 2, 2),
      (7, 4, 2, 2),
      (8, 4, 2, 2),
      (9, 3, 6, 2),
    ],
    cost: [
      (2, 2, 0, 1),
      (3, 2, 3, 2),
      (4, 2, 3, 2),
      (5, 2, 4, 2),
      (6, 2, 6, 2),
      (7, 2, 1, 3),
      (8, 2, 1, 3),
    ],
  };

  @override
  Future<RoutePlanView> routePlan({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) async {
    requests++;
    final path = _paths[target];
    if (path == null) {
      throw const MovementSessionException(
        code: 'move_path_not_found',
        message: 'Blocked',
      );
    }
    var total = 0;
    final steps = [
      for (final (col, row, entry, _) in path)
        MovementStepView(
          coordinate: (col: col, row: row),
          enterCostUnits: entry,
          cumulativeCostUnits: total += entry,
        ),
    ];
    return RoutePlanView(
      stamp: testSessionStamp(revision: expectedRevision),
      unitId: unitId,
      target: target,
      destination: target,
      totalCostUnits: total,
      availableMovementUnits: 0,
      remainingMovementUnits: 0,
      estimatedTurns: path.last.$4,
      stepTurns: [for (final step in path) step.$4],
      roadStepIndices: const [],
      steps: steps,
    );
  }
}

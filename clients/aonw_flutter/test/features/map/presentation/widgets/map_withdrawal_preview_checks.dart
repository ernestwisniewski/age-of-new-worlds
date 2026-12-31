part of 'map_turn_withdrawal_test.dart';

void _withdrawalPreviewChecks() {
  final hint = find.byKey(const ValueKey('withdrawal-tile-hint'));
  final cancel = find.byKey(const ValueKey('cancel-map-decision'));
  final confirm = find.byKey(const ValueKey('confirm-move'));
  final exit = withdrawalTiles.first.coordinate;
  const cheap = (col: 0, row: 2);
  const twoExits = [
    ...withdrawalTiles,
    ReachableTileView(coordinate: cheap, costUnits: 2, exhaustsMovement: false),
  ];

  void expectNoOtherOrders(FakeGameSession session) {
    expect(session.combatAttackCalls, 0);
    expect(session.unitActionCalls, 0);
    expect(session.diplomacyCommandCalls, 0);
    expect(session.endTurnCalls, 0);
  }

  testWidgets('withdrawal previews start at the cheapest exit and wrap', (
    tester,
  ) async {
    final movement = _WithdrawalMovement(tiles: twoExits);
    final h = await movement.selectCommander(tester);
    expect(find.text('Withdrawal tiles · 2'), findsOneWidget);
    for (final target in [cheap, exit, cheap]) {
      await tester.tap(hint);
      await tester.pumpAndSettle();
      expect(h.ready.interaction.selectedUnitId, _commander);
      expect(h.ready.interaction.route?.target, target);
      expect(
        find.text('Withdrawal tile · ${target == cheap ? 1 : 2}/2'),
        findsOneWidget,
      );
      final camera = h.game.mapCamera;
      expect(camera.hexAtScreen(camera.viewportCenter!), target);
      expect(confirm, findsOneWidget);
      expect(movement.moves, isEmpty);
    }
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    expect(h.ready.interaction.route, isNull);
    expect(h.ready.interaction.selectedUnitId, _commander);
    expect(h.ready.interaction.selected, _stack);
    expect(movement.moves, isEmpty);
    expectNoOtherOrders(h.session);
  });

  for (final size in [const Size(320, 600), const Size(568, 320)]) {
    testWidgets('large text keeps the counter and target visible at $size', (
      tester,
    ) async {
      final movement = _WithdrawalMovement(tiles: twoExits);
      final h = await _Harness.mount(
        tester,
        pending: true,
        movement: movement,
        display: MediaQueryData(
          size: size,
          textScaler: const TextScaler.linear(2),
          disableAnimations: true,
        ),
      );
      h.controller.selectUnit(_commander);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('map-selection-summary')));
      await tester.pumpAndSettle();
      for (final target in [cheap, exit]) {
        expect(hint.hitTestable(), findsOneWidget);
        await tester.tap(hint);
        await tester.pumpAndSettle();
        final point = h.game.mapCamera.screenForHex(target)!;
        final panel = find.byKey(const ValueKey('map-selection-panel'));
        expect(point.y, inExclusiveRange(62, tester.getTopLeft(panel).dy));
        expect(h.ready.interaction.route?.target, target);
        expect(confirm.hitTestable(), findsOneWidget);
        expect(cancel.hitTestable(), findsOneWidget);
        expect(movement.moves, isEmpty);
      }
    });
  }

  testWidgets('a stale counter cannot replace a manual preview', (
    tester,
  ) async {
    final movement = _WithdrawalMovement(tiles: twoExits);
    final h = await movement.selectCommander(tester);
    final tap = tester
        .widget<InkWell>(
          find.descendant(of: hint, matching: find.byType(InkWell)),
        )
        .onTap!;
    h.controller.select(exit);
    await tester.pumpAndSettle();
    tap();
    await tester.pumpAndSettle();
    expect(h.ready.interaction.route?.target, exit);
    expect(movement.requests, 1);
    expect(movement.moves, isEmpty);
    await tester.tap(hint);
    await tester.pumpAndSettle();
    expect(h.ready.interaction.route?.target, cheap);
    expect(movement.moves, isEmpty);
  });

  for (final pad in [true, false]) {
    testWidgets(
      'withdrawal keeps focus for repeated ${pad ? "gamepad" : "Enter"} previews',
      (tester) async {
        final gate = Completer<void>();
        final movement = _WithdrawalMovement(
          tiles: twoExits,
          waitFor: gate.future,
        );
        final h = await movement.selectCommander(tester);
        final action = find.descendant(
          of: hint,
          matching: find.byType(InkWell),
        );
        bool focused() => tester.widget<InkWell>(action).focusNode!.hasFocus;
        if (pad) {
          h.input.addContinuous(const MapGamepadInput(hudFocusNext: true));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 40));
          h.input.addContinuous(MapGamepadInput.idle);
          await tester.pumpAndSettle();
        }
        for (var step = 0; step < 32 && !focused(); step++) {
          if (pad) {
            h.input.add(MapInputCommand.cursorRight);
          } else {
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          }
          await tester.pumpAndSettle();
        }
        expect(focused(), isTrue);
        for (final target in [cheap, exit, cheap]) {
          if (pad) {
            h.input.add(MapInputCommand.activate);
          } else {
            await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          }
          if (!gate.isCompleted) {
            await tester.pump();
            expect(h.ready.interaction.movementPending, isTrue);
            gate.complete();
          }
          await tester.pumpAndSettle();
          expect(movement.moves, isEmpty);
          expect(h.ready.interaction.route?.target, target);
          expect(focused(), isTrue);
        }
        expectNoOtherOrders(h.session);
      },
    );
  }

  testWidgets('revisiting the sole withdrawal exit never confirms the move', (
    tester,
  ) async {
    final movement = _WithdrawalMovement();
    final h = await movement.selectCommander(tester);
    await tester.tap(hint);
    await tester.pumpAndSettle();
    expect(h.ready.interaction.route?.target, exit);
    final camera = h.game.mapCamera;
    camera.centerOnHex(_stack);
    await tester.tap(hint);
    await tester.pumpAndSettle();
    expect(h.ready.interaction.route?.target, exit);
    expect(movement.moves, isEmpty);
    expect(movement.requests, 1);
    expect(camera.hexAtScreen(camera.viewportCenter!), exit);
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(movement.moves, [(_commander, exit)]);
    expectNoOtherOrders(h.session);
  });

  testWidgets('a late preview leaves the open Empire panel in control', (
    tester,
  ) async {
    final gate = Completer<void>();
    final movement = _WithdrawalMovement(waitFor: gate.future);
    final h = await movement.selectCommander(tester);
    await tester.tap(hint);
    await tester.pump();
    expect(h.ready.interaction.movementPending, isTrue);
    await tester.tap(find.byKey(const ValueKey('open-empire')));
    await tester.pumpAndSettle();
    expect(h.ready.empireOverview, isNotNull);
    final camera = h.game.mapCamera;
    final original = camera.debugTransform!.worldCenter;
    gate.complete();
    await tester.pumpAndSettle();
    expect(h.ready.interaction.route?.target, exit);
    expect(h.ready.empireOverview, isNotNull);
    expect(camera.debugTransform!.worldCenter, original);
    expect(movement.moves, isEmpty);
  });

  testWidgets('a cancelled withdrawal preview ignores late route results', (
    tester,
  ) async {
    final gate = Completer<void>();
    final movement = _WithdrawalMovement(waitFor: gate.future);
    final h = await movement.selectCommander(tester);
    await tester.tap(hint);
    await tester.tap(hint);
    await tester.pump();
    expect(movement.requests, 1);
    expect(h.ready.interaction.movementPending, isTrue);
    await tester.tap(cancel);
    await tester.pump();
    gate.complete();
    await tester.pumpAndSettle();
    expect(h.ready.interaction.movementPending, isFalse);
    expect(h.ready.interaction.route, isNull);
    expect(h.ready.interaction.selected, _stack);
    expect(confirm, findsNothing);
    expect(movement.moves, isEmpty);
    expectNoOtherOrders(h.session);
  });
}

final class _WithdrawalMovement implements MovementSessionPort {
  _WithdrawalMovement({this.tiles = withdrawalTiles, this.waitFor});

  final List<ReachableTileView> tiles;
  final Future<void>? waitFor;
  final moves = <(String, MapHexCoordinate)>[];
  int requests = 0;

  Future<_Harness> selectCommander(WidgetTester tester) async {
    final h = await _Harness.mount(tester, pending: true, movement: this);
    h.controller.selectUnit(_commander);
    await tester.pumpAndSettle();
    return h;
  }

  @override
  Future<ReachableView> reachable({
    required int expectedRevision,
    required String unitId,
  }) async => testReachableView(unitId: unitId, tiles: tiles);

  @override
  Future<RoutePlanView> routePlan({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) async {
    requests++;
    await waitFor;
    return testRoutePlanView(unitId: unitId, origin: _stack, target: target);
  }

  @override
  Future<MoveUnitResultView> moveUnit({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
    bool returnToSupply = false,
  }) async {
    moves.add((unitId, target));
    return const MoveUnitResultView.rejected(
      code: CommandRejectionCodeView.unitUnavailable,
    );
  }
}

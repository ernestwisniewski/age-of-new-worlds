part of 'map_turn_withdrawal_test.dart';

void _turnRouteOverlayChecks() {
  const safe = _PriorityMovement.safety;
  const fast = _PriorityMovement.speed;
  const cheap = _PriorityMovement.cost;
  final search = find.byKey(const ValueKey(('turn-route-find', _commander)));
  final show = find.byKey(const ValueKey('turn-route-show-map'));
  final overlay = find.byKey(const ValueKey('turn-route-map'));
  final confirm = find.byKey(const ValueKey('turn-route-confirm'));
  Finder control(String key) => find.byKey(ValueKey('turn-route-map-$key'));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await Scrollable.ensureVisible(tester.element(finder), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapTile(
    WidgetTester tester,
    _Harness h,
    MapHexCoordinate hex,
  ) async {
    final point = h.game.debugScreenForHex(hex)!;
    await tester.tapAt(Offset(point.x, point.y));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'route map shows stops on the main viewport without selecting a tile',
    (tester) async {
      final movement = _PriorityMovement();
      final h = await movement.open(tester);
      final player = h.ready.recipient;
      final camera = h.game.mapCamera;
      camera.centerOnHex((col: 15, row: 9));
      final prior = camera.debugTransform!;
      await tap(tester, search);
      final requests = h.session.selectionRequestOrder.toList();
      await tap(tester, show);
      expect(overlay, findsOneWidget);
      expect(_end, findsNothing);
      expect(show, findsNothing);
      expect(h.game.debugDisposed, isFalse);
      final review = h.game.world.debugScene!.routeReview!;
      const stop = (col: 7, row: 3);
      expect(review.origin, (col: 2, row: 2));
      expect(review.route!.target, safe);
      expect(review.stops, [
        (coordinate: stop, turn: 9),
        (coordinate: safe, turn: 10),
      ]);
      expect(review.withdrawal, contains((col: 4, row: 2)));
      expect(review.focusedTurn, isNull);
      expect(find.text('Withdrawal zone'), findsOneWidget);
      expect(find.text('Enemy range'), findsNothing);

      await tapTile(tester, h, review.origin);
      expect(h.ready.interaction.selected, isNull);
      await tapTile(tester, h, stop);
      expect(h.game.world.debugScene!.routeReview!.focusedTurn, 9);
      expect(find.text('Turn 9'), findsOneWidget);
      await tap(tester, control('next'));
      expect(h.game.world.debugScene!.routeReview!.focusedTurn, 10);
      expect(find.text('Destination'), findsOneWidget);
      await tap(tester, control('previous'));
      expect(h.game.world.debugScene!.routeReview!.focusedTurn, 9);
      await tap(tester, control('all'));
      expect(h.game.world.debugScene!.routeReview!.focusedTurn, isNull);
      final framed = camera.debugTransform!.worldCenter;
      await tester.dragFrom(const Offset(500, 400), const Offset(80, 40));
      await tester.pumpAndSettle();
      expect(camera.debugTransform!.worldCenter, isNot(framed));
      final zoom = camera.debugTransform!.zoom;
      await tester.sendEventToBinding(
        const PointerScrollEvent(
          position: Offset(500, 400),
          scrollDelta: Offset(0, -100),
        ),
      );
      await tester.pumpAndSettle();
      expect(camera.debugTransform!.zoom, greaterThan(zoom));

      await tap(tester, control('compare'));
      expect(h.game.debugDisposed, isFalse);
      expect(h.game.world.debugScene!.routeReview, isNull);
      expect(camera.debugTransform!.worldCenter, prior.worldCenter);
      expect(camera.debugTransform!.zoom, prior.zoom);
      expect(show, findsOneWidget);
      expect(_end, findsOneWidget);
      expect(h.ready.recipient, same(player));
      expect(h.ready.interaction.selectedUnitId, isNull);
      expect(h.session.selectionRequestOrder, requests);
      expect(movement.moves, isEmpty);
      expect(h.session.logisticsCommandCalls, 0);
      expect(h.session.endTurnCalls, 0);
    },
  );

  testWidgets(
    'route map cycles through offers and only confirms the current option once',
    (tester) async {
      final movement = _PriorityMovement();
      final h = await movement.open(tester);
      await tap(tester, search);
      final queries = movement.requests;
      final fromDialog = tester.widget<AonwButton>(confirm).onPressed!;
      await tap(tester, show);
      expect(find.byTooltip('Next route'), findsOneWidget);
      expect(find.byTooltip('Previous route'), findsOneWidget);
      fromDialog();
      final stale = tester.widget<AonwButton>(confirm).onPressed!;
      await tap(tester, control('next'));
      await tap(tester, control('next-route'));
      expect(h.game.world.debugScene!.routeReview!.target, fast);
      expect(h.game.world.debugScene!.routeReview!.focusedTurn, isNull);
      await tap(tester, control('previous-route'));
      expect(h.game.world.debugScene!.routeReview!.target, safe);
      await tap(tester, control('previous-route'));
      expect(h.game.world.debugScene!.routeReview!.target, cheap);
      expect(find.text('Selected route 3'), findsOneWidget);
      expect(find.text('9 movement points'), findsOneWidget);
      expect(find.text('Stops near danger · 1'), findsOneWidget);
      expect(find.text('Change destination'), findsOneWidget);
      stale();
      await tester.pumpAndSettle();
      expect(movement.moves, isEmpty);
      expect(movement.requests, queries);
      final repeat = tester.widget<AonwButton>(confirm).onPressed!;
      await tester.tap(confirm);
      repeat();
      await tester.pumpAndSettle();
      expect(movement.moves, [(_commander, cheap)]);
      expect(overlay, findsNothing);
      expect(h.game.world.debugScene!.routeReview, isNull);
      expect(h.session.endTurnCalls, 0);
    },
  );

  testWidgets(
    'route map cannot confirm a discarded session at the same revision',
    (tester) async {
      final movement = _ReplacementMovement();
      await movement.open(tester);
      await tap(tester, search);
      await tap(tester, show);
      expect(control('next-route'), findsNothing);
      final stale = tester.widget<AonwButton>(confirm).onPressed!;
      final current = _PriorityMovement();
      final h = await current.open(tester);
      expect(overlay, findsNothing);
      await tap(tester, search);
      await tap(tester, show);
      stale();
      await tester.pumpAndSettle();
      expect(overlay, findsOneWidget);
      expect(h.game.world.debugScene!.routeReview!.target, safe);
      expect(movement.moves, isEmpty);
      expect(current.moves, isEmpty);
    },
  );

  for (final size in [const Size(320, 600), const Size(568, 320)]) {
    testWidgets('route map Back keeps priority and choice at 200% on $size', (
      tester,
    ) async {
      final movement = _PriorityMovement();
      final h = await movement.open(
        tester,
        display: MediaQueryData(
          size: size,
          textScaler: const TextScaler.linear(2),
          disableAnimations: true,
        ),
      );
      await tap(tester, search);
      final priority = find.byKey(
        const ValueKey(('turn-route-priority', 'speed')),
      );
      await tap(tester, priority);
      await tap(tester, show);
      expect(h.game.world.debugScene!.routeReview!.target, fast);
      await tapTile(tester, h, fast);
      expect(h.game.world.debugScene!.routeReview!.focusedTurn, 9);
      await tap(tester, control('next-route'));
      expect(h.game.world.debugScene!.routeReview!.target, safe);
      await tap(tester, control('next'));
      expect(h.game.world.debugScene!.routeReview!.focusedTurn, 9);
      expect(confirm.hitTestable(), findsOneWidget);
      expect(control('compare').hitTestable(), findsOneWidget);
      final stale = tester.widget<AonwButton>(confirm).onPressed!;
      if (size.width < size.height) {
        h.input.add(MapInputCommand.cancel);
      } else {
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      }
      await tester.pumpAndSettle();
      stale();
      await tester.pumpAndSettle();
      expect(overlay, findsNothing);
      expect(h.game.world.debugScene!.routeReview, isNull);
      for (final selected in [
        priority,
        find.byKey(const ValueKey(('turn-route-option', safe))),
      ]) {
        await Scrollable.ensureVisible(tester.element(selected), alignment: .5);
        await tester.pumpAndSettle();
        expect(tester.getSemantics(selected), isSemantics(isSelected: true));
      }
      expect(movement.moves, isEmpty);
      expect(h.session.endTurnCalls, 0);
      expect(tester.takeException(), isNull);
    });
  }
}

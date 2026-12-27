part of 'map_turn_withdrawal_test.dart';

void _turnRouteTimelineChecks() {
  Finder key(String value) => find.byKey(ValueKey(value));
  Finder control(String value) => key('route-timeline-$value');
  Finder event(int turn) =>
      find.byKey(ValueKey(('route-timeline-event', turn)));
  final timeline = key('turn-route-map-timeline');
  final confirm = key('turn-route-confirm');

  Future<void> tap(WidgetTester tester, Finder finder) async {
    expect(finder.hitTestable(), findsOneWidget);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<_Harness> open(
    WidgetTester tester,
    _PriorityMovement movement, {
    MediaQueryData? display,
    FakeGameSession? session,
  }) async {
    final h = await movement.open(tester, display: display, session: session);
    final search = find.byKey(const ValueKey(('turn-route-find', _commander)));
    await tester.ensureVisible(search);
    await tester.pumpAndSettle();
    await tap(tester, search);
    await tap(tester, key('turn-route-show-map'));
    expect(timeline, findsNothing);
    await tap(tester, key('turn-route-map-add'));
    return h;
  }

  testWidgets('timeline groups simultaneous events and jumps both routes', (
    tester,
  ) async {
    final movement = _PriorityMovement();
    final h = await open(tester, movement);
    final queries = movement.requests;
    await tap(tester, timeline);
    await tap(tester, control('events'));
    expect(control('slider'), findsNothing);
    expect(confirm, findsNothing);
    Finder inTurn(int turn, String label) => find.descendant(
      of: event(turn),
      matching: find.textContaining(label, findRichText: true),
    );
    expect(inTurn(8, 'First danger'), findsNWidgets(2));
    expect(event(9), findsOneWidget);
    expect(inTurn(9, 'Route 1'), findsOneWidget);
    expect(inTurn(9, 'Route 2'), findsOneWidget);
    expect(inTurn(9, 'Clear of danger'), findsNWidgets(2));
    expect(inTurn(9, 'Withdrawal deadline · Berlin'), findsNWidgets(2));
    expect(inTurn(9, 'Arrival'), findsOneWidget);
    expect(inTurn(10, 'Arrival'), findsOneWidget);
    expect(inTurn(10, 'Route 1'), findsOneWidget);
    expect(inTurn(10, 'Route 2'), findsNothing);
    await tap(tester, event(9));
    expect(event(9), findsNothing);
    expect(find.text('Tile (7, 3)'), findsOneWidget);
    expect(find.text('Tile (9, 3)'), findsOneWidget);
    await tap(tester, control('events'));
    await tap(tester, event(8));
    expect(find.text('Tile (2, 2)'), findsNWidgets(2));
    expect(h.session.endTurnCalls, 0);
    expect(movement.requests, queries);
    expect(movement.moves, isEmpty);
  });

  testWidgets('timeline displays a past deadline without allowing a rewind', (
    tester,
  ) async {
    final movement = _PriorityMovement();
    final h = await open(tester, movement, session: _routeSession(due: 7));
    await tap(tester, timeline);
    await tap(tester, control('events'));
    expect(find.textContaining('Past turn'), findsOneWidget);
    expect(tester.widget<TextButton>(event(7)).onPressed, isNull);
    await tap(tester, control('events-close'));
    expect(find.text('End of turn 8'), findsOneWidget);
    expect(h.session.endTurnCalls, 0);
    expect(movement.moves, isEmpty);
  });

  testWidgets('timeline stays paused when closing events by Escape or pad', (
    tester,
  ) async {
    final movement = _PriorityMovement();
    final h = await open(tester, movement);
    await tap(tester, timeline);
    await tap(tester, control('next'));
    for (final gamepad in [false, true]) {
      await tap(tester, control('play'));
      await tap(tester, control('events'));
      await tester.pump(const Duration(seconds: 3));
      expect(control('events-close').hitTestable(), findsOneWidget);
      if (gamepad) {
        h.input.add(MapInputCommand.cancel);
      } else {
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      }
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));
      expect(find.byTooltip('Play simulation'), findsOneWidget);
      expect(find.text('End of turn 9'), findsOneWidget);
      expect(h.game.world.debugScene!.routeReview!.simulationTurn, 9);
    }
    expect(h.session.endTurnCalls, 0);
    expect(movement.moves, isEmpty);
  });

  testWidgets('timeline stops at arrival but can jump to a later deadline', (
    tester,
  ) async {
    final movement = _PriorityMovement();
    // The old order takes one step per turn and would miss the deadline.
    final h = await open(
      tester,
      movement,
      session: _routeSession(due: 11, turns: const [1, 2, 3, 4, 5, 6, 7, 8]),
    );
    await tap(tester, timeline);
    await tap(tester, control('play'));
    for (final turn in [9, 10]) {
      await tester.pump(const Duration(milliseconds: 1250));
      await tester.pumpAndSettle();
      expect(h.game.world.debugScene!.routeReview!.simulationTurn, turn);
    }
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('End of turn 10'), findsOneWidget);
    expect(find.byTooltip('Replay simulation'), findsOneWidget);
    await tap(tester, control('events'));
    await tap(tester, event(11));
    expect(find.text('End of turn 11'), findsOneWidget);
    expect(find.text('Tile (9, 2)'), findsOneWidget);
    expect(find.text('Tile (9, 3)'), findsOneWidget);
    expect(tester.widget<IconButton>(control('next')).onPressed, isNull);
    expect(h.session.endTurnCalls, 0);
    expect(movement.moves, isEmpty);
  });

  testWidgets(
    'timeline shows both positions, the final exit and deadline without orders',
    (tester) async {
      final movement = _PriorityMovement();
      final h = await open(tester, movement);
      final stale = tester.widget<AonwButton>(confirm).onPressed!;
      final queries = movement.requests;
      final player = h.ready.recipient;
      await tap(tester, timeline);
      stale();
      await tester.pumpAndSettle();
      expect(confirm, findsNothing);
      expect(find.text('End of turn 8'), findsOneWidget);
      expect(find.text('Tile (2, 2)'), findsNWidgets(2));
      expect(find.text('Clear of danger on turn 9'), findsNWidgets(2));
      expect(find.text('Berlin · due on turn 9'), findsNWidgets(2));
      expect(find.text('No time to spare'), findsNWidgets(2));
      expect(tester.widget<IconButton>(control('previous')).onPressed, isNull);
      await tap(tester, control('next'));
      expect(h.game.world.debugScene!.routeReview!.simulationTurn, 9);
      expect(find.text('Tile (7, 3)'), findsOneWidget);
      expect(find.text('Tile (9, 3)'), findsOneWidget);
      await tap(tester, control('next'));
      expect(find.text('End of turn 10'), findsOneWidget);
      expect(find.text('Tile (9, 2)'), findsOneWidget);
      expect(find.text('Tile (9, 3)'), findsOneWidget);
      expect(tester.widget<IconButton>(control('next')).onPressed, isNull);
      await tap(tester, control('previous'));
      expect(find.text('End of turn 9'), findsOneWidget);
      await tap(tester, control('back'));
      expect(h.game.world.debugScene!.routeReview!.simulationTurn, isNull);
      expect(confirm, findsOneWidget);
      expect(h.ready.recipient, same(player));
      expect(h.session.endTurnCalls, 0);
      expect(movement.requests, queries);
      expect(movement.moves, isEmpty);
      await tap(tester, confirm);
      expect(movement.moves, [(_commander, _PriorityMovement.safety)]);
    },
  );

  testWidgets(
    'timeline plays in sync, pauses on seek, stops at arrival and can replay',
    (tester) async {
      final movement = _PriorityMovement();
      final h = await open(tester, movement);
      await tap(tester, timeline);
      await tap(tester, control('play'));
      expect(find.byTooltip('Pause simulation'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1250));
      await tester.pumpAndSettle();
      expect(find.text('End of turn 9'), findsOneWidget);
      await tap(tester, control('play'));
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('End of turn 9'), findsOneWidget);
      await tap(tester, control('play'));
      final slider = tester.widget<Slider>(control('slider'));
      expect(slider.divisions, 2);
      slider.onChanged!(8);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('End of turn 8'), findsOneWidget);
      await tap(tester, control('play'));
      for (final turn in [9, 10]) {
        await tester.pump(const Duration(milliseconds: 1250));
        await tester.pumpAndSettle();
        expect(h.game.world.debugScene!.routeReview!.simulationTurn, turn);
      }
      expect(find.byTooltip('Replay simulation'), findsOneWidget);
      await tap(tester, control('play'));
      expect(find.text('End of turn 8'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));
      expect(timeline, findsOneWidget);
      expect(h.game.world.debugScene!.routeReview!.simulationTurn, isNull);
      expect(movement.moves, isEmpty);
      expect(h.session.endTurnCalls, 0);
    },
  );

  testWidgets(
    'timeline keeps manual framing and pauses when the app loses focus',
    (tester) async {
      final movement = _PriorityMovement();
      final h = await open(tester, movement);
      await tap(tester, timeline);
      final camera = h.game.mapCamera;
      final framed = camera.debugTransform!.worldCenter;
      await tester.dragFrom(const Offset(500, 400), const Offset(80, 40));
      await tester.pumpAndSettle();
      final manual = camera.debugTransform!.worldCenter;
      expect(manual, isNot(framed));
      await tap(tester, control('play'));
      await tester.pump(const Duration(milliseconds: 1250));
      await tester.pumpAndSettle();
      expect(camera.debugTransform!.worldCenter, manual);
      expect(find.text('End of turn 9'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump(const Duration(seconds: 4));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('End of turn 9'), findsOneWidget);
      expect(find.byTooltip('Play simulation'), findsOneWidget);
      expect(movement.moves, isEmpty);
      expect(h.session.endTurnCalls, 0);
    },
  );

  testWidgets(
    'timeline discards playback on a session replacement at the same revision',
    (tester) async {
      final movement = _PriorityMovement();
      await open(tester, movement);
      await tap(tester, timeline);
      await tap(tester, control('play'));
      final stale = tester.widget<Slider>(control('slider')).onChanged!;
      final events = tester.widget<IconButton>(control('events')).onPressed!;
      final next = _PriorityMovement();
      final h = await next.open(tester);
      await tester.pump(const Duration(seconds: 4));
      expect(h.game.world.debugScene!.routeReview, isNull);
      expect(control('slider'), findsNothing);
      expect(movement.moves, isEmpty);
      expect(next.moves, isEmpty);
      stale(10);
      events();
      await tester.pumpAndSettle();
      expect(control('events-close'), findsNothing);
      expect(h.session.endTurnCalls, 0);
    },
  );

  for (final size in [const Size(320, 600), const Size(568, 320)]) {
    testWidgets('timeline is accessible from a focused stop at 200% on $size', (
      tester,
    ) async {
      final movement = _PriorityMovement();
      final h = await open(
        tester,
        movement,
        display: MediaQueryData(
          size: size,
          textScaler: const TextScaler.linear(2),
          disableAnimations: true,
        ),
      );
      await tap(tester, key('turn-route-map-next'));
      await tap(tester, timeline);
      expect(find.text('End of turn 9'), findsOneWidget);
      await tap(tester, control('previous'));
      await tap(tester, control('next'));
      expect(control('play').hitTestable(), findsOneWidget);
      expect(control('slider').hitTestable(), findsOneWidget);
      expect(control('back').hitTestable(), findsOneWidget);
      await tap(tester, control('events'));
      await tap(tester, control('events-close'));
      expect(find.text('End of turn 9'), findsOneWidget);
      h.input.add(MapInputCommand.cancel);
      await tester.pumpAndSettle();
      expect(timeline, findsOneWidget);
      expect(h.game.world.debugScene!.routeReview!.secondary, isNotNull);
      expect(movement.moves, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }
}

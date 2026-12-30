part of 'map_turn_withdrawal_test.dart';

void _turnSupplyChecks() {
  for (final mode in MatchTurnModeView.values) {
    test(
      '$mode warnings include only the recipient’s visible wounded units',
      () {
        final player = PlayerMapView.preview(
          actorPlayerId: 'preview-player',
          stamp: testSessionStamp(),
          turn: 8,
          turnMode: mode,
          pendingAction: null,
          units: [
            _guard('first'),
            _guard('second'),
            _guard('other', owner: 'other'),
          ],
        );
        final risks = endTurnRisks(player);
        expect(risks.map((risk) => risk.unit.id), ['first', 'second']);
        final hidden = targetFeedbackPlayer(
          player,
          fog: MapFogView(
            enabled: true,
            visibleHexes: const [],
            discoveredHexes: const [_stack],
          ),
        );
        expect(endTurnRisks(hidden), isEmpty);
      },
    );
  }

  testWidgets(
    'a wounded army pauses automatic submission without querying every unit',
    (tester) async {
      final h = await _Harness.mount(
        tester,
        session: _supplySession(),
        automatic: true,
      );
      expect(_review, findsOneWidget);
      expect(find.text('Wounded units out of supply'), findsOneWidget);
      expect(_unit('guard'), findsOneWidget);
      for (final id in ['fit', 'supplied', 'unknown', 'foreign', 'worker']) {
        expect(_unit(id), findsNothing);
      }
      expect(h.session.unitActionOptionsCalls, 0);
      expect(h.session.endTurnCalls, 0);
      await tester.tap(_unit('guard'));
      await tester.pumpAndSettle();
      expect(h.ready.interaction.selectedUnitId, 'guard');
      expect(h.ready.interaction.selected, _stack);
      expect(_review, findsNothing);
      expect(h.session.unitActionCalls, 0);
      expect(h.session.endTurnCalls, 0);
      await h.open(tester);
      await tester.tap(_cancel);
      await tester.pumpAndSettle();
      expect(h.session.endTurnCalls, 0);
      await h.open(tester);
      await tester.tap(_confirm);
      await tester.pumpAndSettle();
      expect(h.session.endTurnCalls, 1);
    },
  );

  testWidgets(
    'one review combines a withdrawal deadline with a supply warning for the same unit',
    (tester) async {
      final h = await _Harness.mount(
        tester,
        session: _supplySession(promise: true),
      );
      await h.open(tester);
      expect(find.text('Before ending the turn'), findsOneWidget);
      final row = _unit('guard');
      expect(row, findsOneWidget);
      expect(
        find.descendant(of: row, matching: find.textContaining('Berlin')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('Out of supply · HP 3/8')),
        findsOneWidget,
      );
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(h.ready.interaction.selectedUnitId, 'guard');
      expect(h.session.endTurnCalls, 0);
      expect(h.session.unitActionCalls, 0);
    },
  );

  testWidgets('healthy or supplied units do not interrupt a turn', (
    tester,
  ) async {
    final h = await _Harness.mount(
      tester,
      session: _supplySession(wounded: false),
    );
    await tester.tap(_end);
    await tester.pumpAndSettle();
    expect(_review, findsNothing);
    expect(h.session.endTurnCalls, 1);
  });
}

FakeGameSession _supplySession({bool promise = false, bool wounded = true}) {
  final original = testMapScene(
    cols: 10,
    rows: 6,
    units: [
      if (wounded) _guard('guard'),
      _guard('fit', health: 8),
      _guard('supplied', supplied: true),
      _guard('unknown', health: null),
      _guard('foreign', owner: 'other'),
      testVisibleUnit(
        id: 'worker',
        kind: VisibleUnitKind.worker,
        movementUnits: 0,
        hitPoints: 1,
        maximumHitPoints: 5,
      ),
    ],
  );
  final scene = promise
      ? original.withPlayer(promisedWithdrawal(original.player))
      : original;
  return FakeGameSession.success(
    scene,
    reachableResult: testReachableView(
      unitId: 'guard',
      availableMovementUnits: 0,
      tiles: const [],
    ),
    turnFailure: const TurnSessionException(
      code: 'offline',
      message: 'Unavailable',
    ),
  );
}

VisibleUnitView _guard(
  String id, {
  int? health = 3,
  bool supplied = false,
  String owner = 'preview-player',
}) => VisibleUnitView(
  id: id,
  name: id,
  kind: VisibleUnitKind.warrior,
  ownerPlayerId: owner,
  coordinate: _stack,
  movementUnits: 0,
  posture: VisibleUnitPosture.fortified,
  hitPoints: health,
  maximumHitPoints: 8,
  hasArmySupply: supplied,
  needsArmySupply: !supplied,
);

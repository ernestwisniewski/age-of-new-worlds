part of 'turn_route_alternative_test.dart';

void _priorityChecks() {
  final player = promisedWithdrawal(storedRouteScene().player);
  final risk = turnRouteRisks(player).single;
  final options = testEmptyUnitLogisticsOptions(unitId: _unit);

  test('each priority can lead to a distinct reviewed plan', () {
    const midway = (col: 7, row: 2);
    final safe = _plan(_near, stop: midway);
    final fast = _plan(_far);
    final cheap = _plan(midway, stop: _far, stepCost: 1);
    final sameTarget = _plan(_target, stop: _far);
    final choices = saferRoutes(player, risk, [
      fast,
      cheap,
      sameTarget,
      safe,
      fast,
    ], options);
    expect(choices.map((c) => c.route), [safe, sameTarget, cheap, fast]);
    expect(choices.map((c) => c.nearDangerStops), [0, 1, 1, 1]);
    expect(choices.map((c) => c.targetDistance), [1, 0, 2, 3]);
    expect(choices.first.changedTarget, isTrue);
    final bySpeed = rankTurnRoutes(choices, TurnRoutePriority.speed);
    final byCost = rankTurnRoutes(bySpeed, TurnRoutePriority.cost);
    expect(bySpeed.first, same(choices.last));
    expect(byCost.first, same(choices[2]));
    expect(bySpeed.first.route, same(fast));
    expect(byCost.first.route, same(cheap));
    expect(rankTurnRoutes(byCost, TurnRoutePriority.safety), choices);
    expect(choices.first.route, same(safe));
    expect(choices.clear, throwsUnsupportedError);
    expect(bySpeed.clear, throwsUnsupportedError);
  });

  test('equal scores resolve by odd-q distance, column and row', () {
    const southWest = (col: 8, row: 3);
    const north = (col: 9, row: 1);
    // All four cost 42 movement units and take two turns.
    final plans = [
      _plan(north, stepCost: 6),
      _plan(southWest, stepCost: 7),
      _plan(_near, stepCost: 7),
      _plan(_target, stepCost: 6),
    ];
    for (final order in [plans, plans.reversed.toList()]) {
      final choices = saferRoutes(player, risk, order, options);
      expect(choices.map((c) => c.targetDistance), [0, 1, 1, 1]);
      for (final priority in TurnRoutePriority.values) {
        final sorted = rankTurnRoutes(choices, priority);
        expect(sorted.map((c) => c.target), [_target, _near, southWest, north]);
      }
    }
  });

  test(
    'an early stop within a zone counts once, pass-through tiles never do',
    () {
      final early = promisedWithdrawal(
        storedRouteScene().player,
        center: (col: 6, row: 1),
        due: 11,
      );
      const exit = (col: 10, row: 2);
      final choices = saferRoutes(early, turnRouteRisks(early).single, [
        _plan(exit, stop: _far),
        _plan(_target, stop: _far),
      ], options);
      expect(choices.map((c) => c.nearDangerStops), [1, 2]);
      final direct = saferRoutes(early, turnRouteRisks(early).single, [
        _plan(exit),
      ], options);
      expect(direct.single.nearDangerStops, 0);
    },
  );

  test('past stops and the current position do not affect safety', () {
    final itinerary = storedRouteScene(
      merchant: true,
      current: 4,
    ).player.units.single.merchantRoute!;
    final hazards = TurnRouteHazards(player);
    // Previous tiles lie inside the zone and the current tile is beside it.
    expect(hazards.nearDanger(_far), isTrue);
    expect(hazards.nearDangerStops(itinerary.steps, itinerary.stepTurns, 4), 0);
  });

  test('an undisclosed enemy cannot change the safety score', () {
    final hostile = _hostilePlayer();
    final hidden = _hide(hostile, (col: 9, row: 1));
    int score(PlayerMapView view) => saferRoutes(
      view,
      turnRouteRisks(view).single,
      [_plan(_target)],
      options,
    ).single.nearDangerStops;
    expect(score(hostile), 1);
    expect(score(hidden), 0);
  });

  for (final cyclic in [false, true]) {
    test(
      'direct merchant options retain their selected city, cyclic=$cyclic',
      () {
        final merchant = _merchant(cyclic: cyclic);
        final choices = saferRoutes(
          merchant,
          turnRouteRisks(merchant).single,
          const [],
          _options(cyclic: cyclic, includePort: true),
        );
        expect(choices.map((c) => c.cityId), ['harbor', 'port']);
        expect(choices.map((c) => c.nearDangerStops), [0, 1]);
        final cheap = rankTurnRoutes(choices, TurnRoutePriority.cost).first;
        expect(cheap.cityId, 'port');
        expect(cheap.route, isNull);
        expect(cheap.currentCostUnits, 48);
        expect(cheap.proposedCostUnits, 8);
      },
    );
  }
}

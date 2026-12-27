part of 'map_route_review_test.dart';

void _timelineChecks() {
  final scene = storedRouteScene();
  final player = promisedWithdrawal(scene.player);
  final risk = turnRouteRisks(player).single;
  final long = _choice(player, risk, _march());
  final short = _choice(player, risk, _branch());
  final pair = projectRouteReview(
    scene.withPlayer(player),
    risk,
    long,
    secondary: short,
  )!;

  test(
    'paired timeline compares both end positions including waiting turns',
    () {
      final other = pair.secondary!;
      expect(pair.firstTurn, 8);
      expect(pair.lastTurn, 11);
      expect(pair.timelineEndTurn, 11);
      expect(pair.positionAt(8), _origin);
      expect(other.positionAt(8), _origin);
      expect(pair.firstDangerTurn, 8);
      expect(other.firstDangerTurn, 8);
      expect(pair.positionAt(9), (col: 6, row: 2));
      expect(other.positionAt(9), (col: 7, row: 3));
      expect(pair.positionAt(10), (col: 8, row: 2));
      expect(other.positionAt(10), other.target);
      expect(pair.positionAt(11), pair.target);
      expect(other.positionAt(11), other.target);
      final swapped = projectRouteReview(
        scene.withPlayer(player),
        risk,
        short,
        secondary: long,
      )!;
      expect(swapped.lastTurn, 11);
      expect(swapped.positionAt(11), other.target);
    },
  );

  test('simulation does not rebuild geometry or keep a stale stop focus', () {
    final other = pair.secondary!;
    final selected = pair.focus(9, secondary: true);
    final frame = selected.simulate(8);
    expect(selected.simulationTurn, isNull);
    expect(frame.simulationTurn, 8);
    expect(frame.focusedTurn, isNull);
    expect(frame.secondaryFocused, isFalse);
    expect(frame.secondary, same(other));
    expect(frame.stops, same(pair.stops));
    expect(frame.route, same(pair.route));
    expect(frame.threats, same(pair.threats));
    expect(frame.withdrawal, same(pair.withdrawal));
    expect(frame.firstDangerTurn, 8);
    expect(frame.withdrawalWindow, pair.withdrawalWindow);
    expect(frame.hasSharedEdges, isTrue);
    expect(frame.simulate(7), same(frame));
    expect(frame.simulate(8), same(frame));
    expect(frame.simulate(12), same(frame));
    expect(frame.simulate(11).simulationTurn, 11);
    expect(frame.simulate(null).simulationTurn, isNull);
    expect(frame.focus(null).simulationTurn, isNull);
    expect(frame.focus(9).simulationTurn, isNull);
    expect(other.simulate(9), same(other));
  });

  test('leaving on the due turn is tight even when arrival is much later', () {
    expect(pair.exitTurn, 9);
    expect(pair.withdrawalWindow, (
      city: 'Berlin',
      due: 9,
      exitTurn: 9,
      margin: 0,
    ));
    expect(pair.avoidsPromise, isFalse);
    final ready = _sceneWithMovement();
    final warning = turnRouteRisks(ready.player).single;
    final plan = _choice(ready.player, warning, _march(ready: true));
    final now = projectRouteReview(ready, warning, plan)!;
    expect(now.positionAt(8), now.target);
    expect(now.firstDangerTurn, 8);
    expect(now.exitTurn, 8);
    expect(now.withdrawalWindow?.margin, 1);
  });

  _timelineSafetyChecks(scene, player);
}

void _timelineSafetyChecks(MapScene scene, PlayerMapView player) {
  test('a later deadline can be inspected after either route arrives', () {
    final original = storedRouteScene(length: 5);
    final later = promisedWithdrawal(
      original.player,
      center: (col: 6, row: 0),
      due: 14,
    );
    final warning = turnRouteRisks(later).single;
    final long = _choice(later, warning, _march());
    final short = _choice(later, warning, _branch());
    for (final (first, second) in [(long, short), (short, long)]) {
      final pair = projectRouteReview(
        original.withPlayer(later),
        warning,
        first,
        secondary: second,
      )!;
      expect(pair.lastTurn, 11);
      expect(pair.timelineEndTurn, 14);
      final frame = pair.simulate(14);
      expect(frame.simulationTurn, 14);
      expect(frame.positionAt(14), first.target);
      expect(frame.secondary!.positionAt(14), second.target);
      expect(frame.simulate(15), same(frame));
    }
  });

  test('overlapping promises use the smallest signed time margin', () {
    final overlap = promisedWithdrawal(
      player,
      partner: 'austria',
      center: (col: 3, row: 2),
      due: 8,
    );
    final warning = turnRouteRisks(overlap).single;
    final plan = _choice(overlap, warning, _march());
    final forecast = projectRouteReview(
      scene.withPlayer(overlap),
      warning,
      plan,
    )!;
    expect(forecast.withdrawalWindow, (
      city: 'Vienna',
      due: 8,
      exitTurn: 9,
      margin: -1,
    ));
  });

  test('an overnight stop inside a zone uses its departure turn', () {
    final extra = promisedWithdrawal(
      scene.player,
      center: (col: 6, row: 0),
      due: 11,
    );
    final warning = turnRouteRisks(extra).single;
    final plan = _choice(extra, warning, _march());
    final forecast = projectRouteReview(
      scene.withPlayer(extra),
      warning,
      plan,
    )!;
    expect(forecast.positionAt(9), (col: 6, row: 2));
    expect(forecast.firstDangerTurn, 9);
    expect(forecast.exitTurn, 10);
    expect(forecast.withdrawalWindow, (
      city: 'Berlin',
      due: 11,
      exitTurn: 10,
      margin: 1,
    ));
  });

  test('a later threat crossing changes the exit but not the promise', () {
    const danger = (col: 7, row: 2);
    final visible = _withEnemies(danger: danger);
    expect(visible.firstDangerTurn, 8);
    expect(visible.exitTurn, 10);
    expect(visible.withdrawalWindow?.exitTurn, 9);
    expect(_withEnemies(danger: danger, hideEnemy: true).exitTurn, 9);
    expect(_withEnemies(danger: danger, atWar: false).exitTurn, 9);
  });

  test('only visible direct threats can advance the first danger turn', () {
    const far = (col: 4, row: 0);
    final visible = _withEnemies(promiseCenter: far, danger: _origin);
    final hidden = _withEnemies(
      promiseCenter: far,
      danger: _origin,
      hideEnemy: true,
    );
    final nearby = _withEnemies(promiseCenter: far, danger: (col: 2, row: 3));
    expect(visible.firstDangerTurn, 8);
    expect(visible.exitTurn, 9);
    expect(hidden.firstDangerTurn, 9);
    expect(nearby.firstDangerTurn, 9);
  });

  test('transit and a full detour do not invent a withdrawal deadline', () {
    final far = promisedWithdrawal(scene.player, center: (col: 4, row: 0));
    final warning = turnRouteRisks(far).single;
    final detour = _branch(const [
      _origin,
      (col: 2, row: 3),
      (col: 3, row: 3),
      (col: 4, row: 4),
      (col: 5, row: 4),
      (col: 6, row: 4),
      (col: 7, row: 4),
    ]);
    final crossed = projectRouteReview(
      scene.withPlayer(far),
      warning,
      _choice(far, warning, _march()),
      secondary: _choice(far, warning, detour),
    )!;
    expect(crossed.firstDangerTurn, 9);
    expect(crossed.exitTurn, 9);
    expect(crossed.withdrawalWindow, isNull);
    expect(crossed.avoidsPromise, isFalse);
    expect(crossed.secondary!.firstDangerTurn, isNull);
    expect(crossed.secondary!.exitTurn, isNull);
    expect(crossed.secondary!.withdrawalWindow, isNull);
    expect(crossed.secondary!.avoidsPromise, isTrue);
  });
}

import 'package:aonw_flutter/features/map/presentation/withdrawal_route_ranking.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  const berlin = (name: 'Berlin', due: 9);
  const vienna = (name: 'Vienna', due: 8);
  const near = (col: 1, row: 0);
  const edge = (col: 2, row: 0);
  const exposed = (col: 1, row: 1);
  const safe = (col: 2, row: 1);
  const ranking = WithdrawalRouteRanking(
    turn: 8,
    originCity: berlin,
    zones: {
      near: [berlin],
      edge: [vienna, berlin],
    },
    threats: {exposed, edge},
  );

  test('exit before the deadline counts even when arrival is later', () {
    final route = _route([near, edge, safe, (col: 3, row: 1)], [1, 1, 1, 2, 3]);
    final result = ranking.assess(route);
    expect(result.city, berlin);
    expect(result.exitTurn, 8);
    expect(result.risk, WithdrawalDeadlineRisk.low);
    expect(result.firstThreatTurn, isNull);
    expect(result.exposedStops, 0);
  });

  test('a stop in an overlapping zone can become the limiting promise', () {
    final result = ranking.assess(_route([near, edge], [1, 2, 3]));
    expect(result.city, vienna);
    expect(result.exitTurn, 10);
    expect(result.margin, -2);
    expect(result.risk, WithdrawalDeadlineRisk.high);
    expect(result.exposedStops, 1);
    expect(result.firstThreatTurn, 9);
  });

  test('a stop on the eve of the deadline leaves no buffer', () {
    final tight = _route([near, exposed], [1, 2, 3]);
    final late = _route([edge], [1, 2]);
    final result = ranking.assess(tight);
    expect(result.risk, WithdrawalDeadlineRisk.tight);
    expect(result.exitTurn, berlin.due);
    expect(result.firstThreatTurn, 9);
    expect(ranking.compare(tight, late), lessThan(0));
  });

  test('among late routes prefer the shortest delay, then fewer threats', () {
    final earlier = _route([edge, exposed], [1, 2, 3]);
    final later = _route([near, edge], [1, 2, 3]);
    expect(ranking.assess(earlier).exposedStops, 2);
    expect(ranking.assess(earlier).firstThreatTurn, 8);
    expect(ranking.compare(earlier, later), lessThan(0));
    expect(ranking.compare(_route([edge], [1, 2]), earlier), lessThan(0));
  });

  test('safer stops outrank a cheaper, shorter route with the same risk', () {
    final sheltered = _route([near, safe, (col: 3, row: 1)], [1, 1, 2, 3]);
    final threatened = _route([exposed], [1, 2]);
    expect(ranking.compare(sheltered, threatened), lessThan(0));
  });

  test('break ties by duration, movement cost and stable coordinates', () {
    final slower = _route([safe, (col: 3, row: 1)], [1, 2, 3]);
    final dearer = _route([near, safe, (col: 3, row: 1)], [1, 1, 1, 2]);
    final first = _route([safe], [1, 2], target: (col: 3, row: 0));
    final next = _route([safe], [1, 2], target: (col: 3, row: 1));
    expect(ranking.compare(dearer, slower), lessThan(0));
    expect(ranking.compare(first, dearer), lessThan(0));
    expect(ranking.compare(first, next), lessThan(0));
    expect(ranking.compare(next, first), greaterThan(0));
    expect(ranking.compare(first, first), 0);
  });
}

RoutePlanView _route(
  List<MapHexCoordinate> via,
  List<int> turns, {
  MapHexCoordinate target = (col: 4, row: 1),
}) {
  final path = [const (col: 0, row: 0), ...via, target];
  return RoutePlanView(
    stamp: testSessionStamp(),
    unitId: 'commander',
    target: target,
    destination: target,
    totalCostUnits: path.length - 1,
    availableMovementUnits: turns.lastIndexOf(1) + 1,
    remainingMovementUnits: 0,
    estimatedTurns: turns.last,
    stepTurns: [1, ...turns],
    steps: [
      for (var i = 0; i < path.length; i++)
        MovementStepView(
          coordinate: path[i],
          enterCostUnits: i == 0 ? 0 : 1,
          cumulativeCostUnits: i,
        ),
    ],
    roadStepIndices: const [],
  );
}

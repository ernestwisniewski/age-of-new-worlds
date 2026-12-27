import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_action_palette_view.dart';
import 'package:aonw_flutter/features/map/presentation/route_withdrawal_risk.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/l10n/generated/aonw_localizations_pl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import 'widgets/map_withdrawal_fixture.dart';

void main() {
  final base = testMapScene(cols: 7, units: [testVisibleUnit()]).player;
  final player = promisedWithdrawal(base);
  final move = _plan([1, 1]);

  test(
    'the marker and panel use the stopping tile, not the occupied target',
    () {
      // At (1, 0) the unit is just inside the two rings around Berlin.
      final approach = _plan([1, 1], target: (col: 0, row: 1));
      expect(routeWithdrawalRisk(approach, player), (
        city: 'Berlin',
        due: 9,
        stopTurn: null,
      ));
      final marker = _marker(approach, player);
      expect(marker.coordinate, (col: 1, row: 0));
      expect(marker.label, '1 tura');
      expect(marker.warning, isTrue);
      expect(marker.promiseAtRisk, isTrue);
      final safe = _plan(
        [1, 1],
        target: (col: 1, row: 0),
        end: (col: 0, row: 1),
      );
      expect(routeWithdrawalRisk(safe, player), isNull);
      expect(_marker(safe, player).promiseAtRisk, isFalse);
    },
  );

  test('crossing the area without stopping does not raise an alert', () {
    final through = _plan([1, 1, 1, 1, 1, 1, 1]);
    expect(routeWithdrawalRisk(through, player), isNull);
    expect(_marker(through, player).warning, isFalse);
  });

  test(
    'check turn boundaries and ignore the origin when movement is spent',
    () {
      final pause = _plan([1, 1, 1, 2, 2, 2, 2]);
      expect(routeWithdrawalRisk(pause, player), (
        city: 'Berlin',
        due: 9,
        stopTurn: 8,
      ));
      expect(_marker(pause, player).promiseAtRisk, isTrue);
      final later = _plan([1, 2, 2, 3, 3, 3, 3]);
      expect(routeWithdrawalRisk(later, player)?.stopTurn, 9);
      final future = promisedWithdrawal(base, due: 10);
      expect(routeWithdrawalRisk(pause, future), isNull);
      expect(_marker(pause, future).warning, isTrue);
      expect(_marker(pause, future).promiseAtRisk, isFalse);
      expect(routeWithdrawalRisk(later, future)?.stopTurn, 9);
      // At the final destination the unit may remain until the promise is due.
      expect(routeWithdrawalRisk(move, future)?.due, 10);
    },
  );

  test('only a current preview for this player can carry a warning', () {
    expect(routeWithdrawalRisk(move, base), isNull);
    expect(routeWithdrawalRisk(move, promisedWithdrawal(base, due: 7))?.due, 7);
    for (final stale in [
      move.copyWith(movementPending: true),
      move.copyWith(selected: (col: 0, row: 1)),
      move.copyWith(selectedUnitId: 'other'),
      move.copyWith(moveTargeting: false),
      move.copyWith(
        route: testRoutePlanView(stamp: testSessionStamp(revision: 1)),
      ),
      move.copyWith(
        movementError: const MapMovementFailure(
          MapMovementFailureViewCode.requestFailed,
        ),
      ),
    ]) {
      expect(routeWithdrawalRisk(stale, player), isNull);
    }
    expect(
      _marker(move.copyWith(movementPending: true), player).promiseAtRisk,
      isFalse,
    );
  });
}

MapMovePreviewPillView _marker(
  MapInteractionState move,
  PlayerMapView player,
) =>
    buildMapActionPaletteView(
          interaction: move,
          player: player,
          l10n: AonwLocalizationsPl(),
        )!
        as MapMovePreviewPillView;

MapInteractionState _plan(
  List<int> turns, {
  MapHexCoordinate? target,
  MapHexCoordinate? end,
}) {
  final last = turns.length - 1;
  final destination = end ?? (col: last, row: 0);
  final route = RoutePlanView(
    stamp: testSessionStamp(),
    unitId: 'preview-commander',
    target: target ?? destination,
    destination: destination,
    totalCostUnits: last,
    availableMovementUnits: turns.where((turn) => turn == 1).length - 1,
    remainingMovementUnits: 0,
    estimatedTurns: turns.last,
    stepTurns: turns,
    steps: [
      for (var i = 0; i <= last; i++)
        MovementStepView(
          coordinate: i == last ? destination : (col: i, row: 0),
          enterCostUnits: i == 0 ? 0 : 1,
          cumulativeCostUnits: i,
        ),
    ],
    roadStepIndices: const [],
  );
  return MapInteractionState(
    selectedUnitId: route.unitId,
    selected: route.target,
    moveTargeting: true,
    route: route,
  );
}

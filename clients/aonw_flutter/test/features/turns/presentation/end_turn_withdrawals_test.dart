import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/map/read_model/stored_unit_route_view.dart';
import 'package:aonw_flutter/features/turns/presentation/end_turn_withdrawals.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';
import '../../../support/stored_route_test_fixture.dart';
import '../../map/presentation/widgets/map_withdrawal_fixture.dart';

const _city = (col: 3, row: 1);
const _edge = (col: 1, row: 0);

void main() {
  test(
    'review active and next-turn promises after the reply window closes',
    () {
      final player = testMapScene(
        units: [testVisibleUnit(coordinate: _edge)],
      ).player;
      expect(endTurnWithdrawals(player), isEmpty);
      // The projected turn is eight, and the reply window closed on turn seven.
      for (final due in [7, 8, 9]) {
        final risk = endTurnWithdrawals(
          promisedWithdrawal(player, due: due),
        ).single;
        expect(risk.due, due);
        expect(risk.cities, ['Berlin']);
        expect(risk.planned, isFalse);
      }
      expect(endTurnWithdrawals(promisedWithdrawal(player, due: 10)), isEmpty);
    },
  );

  test(
    'each owned unit in a stack appears once, including spent civilians',
    () {
      final source = testMapScene(
        cols: 5,
        rows: 4,
        cities: [
          testCityView(
            id: 'second',
            name: 'Hamburg',
            ownerPlayerId: 'other',
            center: (col: 1, row: 2),
            owned: false,
          ),
        ],
        units: [
          testVisibleUnit(
            id: 'guard',
            coordinate: _edge,
            kind: VisibleUnitKind.warrior,
          ),
          testVisibleUnit(
            id: 'builder',
            coordinate: _edge,
            kind: VisibleUnitKind.worker,
            movementUnits: 0,
          ),
          testVisibleUnit(
            id: 'foreign',
            coordinate: (col: 2, row: 0),
            ownerPlayerId: 'other',
          ),
          testVisibleUnit(id: 'distant', coordinate: (col: 0, row: 0)),
        ],
      );
      final risks = endTurnWithdrawals(promisedWithdrawal(source.player));
      expect(
        risks.map((risk) => risk.unit.id),
        unorderedEquals(['guard', 'builder']),
      );
      for (final risk in risks) {
        expect(risk.cities, unorderedEquals(['Berlin', 'Hamburg']));
        expect(risk.planned, isFalse);
      }
    },
  );

  test('discovered positions alone reveal neither the city nor the unit', () {
    final player = promisedWithdrawal(
      testMapScene(units: [testVisibleUnit(coordinate: _edge)]).player,
    );
    for (final visible in [_city, _edge]) {
      final obscured = targetFeedbackPlayer(
        player,
        fog: MapFogView(
          enabled: true,
          discoveredHexes: const [_edge, _city],
          visibleHexes: [visible],
        ),
      );
      expect(endTurnWithdrawals(obscured), isEmpty);
    }
  });

  for (final kind in StoredUnitRouteKind.values) {
    test('a fresh ${kind.name} order checks the merchant’s first stop', () {
      for (final turns in [
        [1, 1, 1],
        [1, 1, 1, 2, 2, 2, 2],
      ]) {
        final player = _traveler(kind, turns, freshMerchant: true);
        final risk = endTurnWithdrawals(player).single;
        expect(risk.planned, isTrue);
        expect(risk.cities, ['Berlin']);
      }
    });

    test('$kind warns on a next-turn stop but not a same-turn crossing', () {
      final stop = _traveler(kind, [1, 2, 2, 3, 3, 3, 3]);
      final risk = endTurnWithdrawals(stop).single;
      expect(risk.unit.id, 'traveler');
      expect(risk.planned, isTrue);
      expect(risk.cities, ['Berlin']);
      expect(risk.due, 9);
      final crossing = _traveler(kind, [1, 2, 2, 2, 2, 2, 2]);
      expect(endTurnWithdrawals(crossing), isEmpty);
    });
  }

  test('merchant history and later stops do not trigger this review', () {
    final past = storedRouteScene(merchant: true, current: 4);
    expect(endTurnWithdrawals(promisedWithdrawal(past.player)), isEmpty);
    final future = _traveler(StoredUnitRouteKind.merchant, [1, 2, 3], row: 3);
    expect(endTurnWithdrawals(future), isEmpty);
  });

  test(
    'current proximity takes precedence over a planned stop for the same unit',
    () {
      final player = promisedWithdrawal(storedRouteScene().player);
      final risk = endTurnWithdrawals(player).single;
      expect(risk.planned, isFalse);
      expect(risk.cities, ['Berlin']);
    },
  );
}

PlayerMapView _traveler(
  StoredUnitRouteKind kind,
  List<int> turns, {
  int row = 0,
  bool freshMerchant = false,
}) {
  final merchant = kind == StoredUnitRouteKind.merchant;
  final steps = [
    for (var i = 0; i < turns.length; i++)
      MovementStepView(
        coordinate: (col: i, row: row),
        enterCostUnits: i == 0 ? 0 : 1,
        cumulativeCostUnits: i,
      ),
  ];
  final route = StoredUnitRouteView(
    kind: kind,
    target: steps.last.coordinate,
    steps: steps,
    stepTurns: turns,
    roadStepIndices: const [],
    originCityId: merchant ? 'origin' : null,
    destinationCityId: merchant ? 'destination' : null,
  );
  final unit = VisibleUnitView(
    id: 'traveler',
    name: 'Traveler',
    ownerPlayerId: 'preview-player',
    kind: merchant || freshMerchant
        ? VisibleUnitKind.merchant
        : VisibleUnitKind.warrior,
    coordinate: steps.first.coordinate,
    movementUnits: freshMerchant ? 2 : 0,
    posture: VisibleUnitPosture.active,
    queuedRoute: merchant ? null : route,
    merchantRoute: merchant ? route : null,
  );
  return promisedWithdrawal(
    testMapScene(cols: 7, rows: 4, units: [unit]).player,
  );
}

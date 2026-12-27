import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_target_feedback.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';
import 'widgets/map_withdrawal_fixture.dart';

const _origin = (col: 1, row: 1);
const _exit = (col: 0, row: 1);
const _otherExit = (col: 0, row: 0);
const _city = (col: 3, row: 1);
const _attacker = (col: 0, row: 2);

void main() {
  final scene = testMapScene(
    cols: 7,
    rows: 6,
    units: [
      testVisibleUnit(coordinate: _origin),
      testVisibleUnit(
        id: 'archer',
        ownerPlayerId: 'other',
        coordinate: _attacker,
        threatenedHexes: const [_exit],
      ),
    ],
  );
  final player = promisedWithdrawal(scene.player);
  final moving = MapInteractionState(
    selected: _origin,
    selectedUnitId: 'preview-commander',
    moveTargeting: true,
    reachable: testReachableView(tiles: withdrawalTiles),
  );

  MoveTargets targets(PlayerMapView view, [MapInteractionState? state]) =>
      projectMoveTargets(
        map: scene.map,
        player: view,
        interaction: state ?? moving,
      );

  test('only live promises at the unit position suggest a withdrawal', () {
    expect(targets(scene.player).withdrawal, isNull);
    expect(
      targets(promisedWithdrawal(scene.player, broken: true)).withdrawal,
      isNull,
    );
    expect(
      targets(
        promisedWithdrawal(scene.player, center: (col: 5, row: 1)),
      ).withdrawal,
      isNull,
    );
    for (final due in [7, 8, 9, 12]) {
      final result = targets(promisedWithdrawal(scene.player, due: due));
      expect(result.withdrawal, {_exit});
      expect(() => result.withdrawal!.clear(), throwsUnsupportedError);
    }
  });

  test('a second partner rules out an otherwise valid withdrawal', () {
    final both = promisedWithdrawal(
      player,
      partner: 'second',
      center: (col: 0, row: 3),
      due: 12,
    );
    final exits = targets(both);
    expect(exits.coordinates, contains(_exit));
    expect(exits.withdrawal, isEmpty);
    final one = _visible(both, [_origin, _city, _exit]);
    expect(targets(one).withdrawal, {_exit});
  });

  test(
    'excludes visible hostile ranges without changing movement legality',
    () {
      for (final status in [
        DiplomaticRelationStatusView.war,
        DiplomaticRelationStatusView.hostile,
      ]) {
        final hostile = promisedWithdrawal(scene.player, status: status);
        final exits = targets(hostile);
        expect(exits.coordinates, contains(_exit));
        expect(exits.withdrawal, isEmpty);
        expect(targets(_visible(hostile, [_origin, _city, _exit])).withdrawal, {
          _exit,
        });
      }
      expect(targets(player).withdrawal, {_exit});
    },
  );

  test('requires visibility of the city, unit and destination', () {
    expect(targets(_visible(player, [_origin, _exit])).withdrawal, isNull);
    expect(targets(_visible(player, [_city, _exit])).withdrawal, isNull);
    expect(targets(_visible(player, [_origin, _city])).withdrawal, isEmpty);
  });

  test('uses the engine allowance even on a final exhausting step', () {
    final fortified = testMapScene(
      units: [
        testVisibleUnit(
          coordinate: _origin,
          posture: VisibleUnitPosture.fortified,
          movementUnits: 0,
        ),
      ],
    ).player;
    final state = moving.copyWith(
      reachable: testReachableView(
        availableMovementUnits: 2,
        tiles: const [
          ReachableTileView(
            coordinate: _exit,
            costUnits: 4,
            exhaustsMovement: true,
          ),
        ],
      ),
    );
    expect(targets(promisedWithdrawal(fortified), state).withdrawal, {_exit});
  });

  test('ignores stale, spent, queued and interrupted movement', () {
    for (final query in [
      testReachableView(revision: 1, tiles: withdrawalTiles),
      testReachableView(unitId: 'archer', tiles: withdrawalTiles),
      testReachableView(availableMovementUnits: 0, tiles: withdrawalTiles),
      testReachableView(hasQueuedPath: true, tiles: withdrawalTiles),
    ]) {
      expect(
        targets(player, moving.copyWith(reachable: query)).withdrawal,
        isNull,
      );
    }
    for (final state in [
      moving.copyWith(moveTargeting: false),
      moving.copyWith(movementPending: true),
      moving.copyWith(researchFocused: true),
    ]) {
      expect(targets(player, state).withdrawal, isNull);
    }
  });

  test('a preview owns its tile and leaves other safe choices visible', () {
    final state = moving.copyWith(
      selected: _exit,
      route: testRoutePlanView(origin: _origin, target: _exit),
      reachable: testReachableView(
        tiles: const [
          ...withdrawalTiles,
          ReachableTileView(
            coordinate: _otherExit,
            costUnits: 6,
            exhaustsMovement: false,
          ),
        ],
      ),
    );
    expect(targets(player, state).withdrawal, {_otherExit});
  });
}

PlayerMapView _visible(PlayerMapView player, List<MapHexCoordinate> visible) =>
    targetFeedbackPlayer(
      player,
      fog: MapFogView(
        enabled: true,
        visibleHexes: visible,
        discoveredHexes: const [
          _origin,
          _city,
          _exit,
          _attacker,
          (col: 0, row: 3),
        ],
      ),
    );

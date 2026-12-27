import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/map/application/attack_selection_intent.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_target_feedback.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/application/action_deck_state.dart';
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

  WithdrawalPreviewCycle? cycle(
    MapInteractionState state, [
    PlayerMapView? view,
  ]) => projectWithdrawalPreviewCycle(
    map: scene.map,
    player: view ?? player,
    interaction: state,
  );

  test('only live promises at the unit position suggest a withdrawal', () {
    expect(targets(scene.player).withdrawal, isNull);
    expect(cycle(moving, scene.player), isNull);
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
      final state = moving.copyWith(reachable: query);
      expect(targets(player, state).withdrawal, isNull);
      expect(cycle(state), isNull);
    }
    for (final state in [
      moving.copyWith(moveTargeting: false),
      moving.copyWith(movementPending: true),
      moving.copyWith(researchFocused: true),
      moving.copyWith(
        attackTargeting: AttackSelectionIntent(
          unitId: moving.selectedUnitId!,
          stamp: player.stamp,
        ),
      ),
    ]) {
      expect(targets(player, state).withdrawal, isNull);
      expect(cycle(state), isNull);
    }
  });

  final multiple = moving.copyWith(
    reachable: testReachableView(
      tiles: const [
        ReachableTileView(
          coordinate: (col: 1, row: 5),
          costUnits: 4,
          exhaustsMovement: false,
        ),
        ...withdrawalTiles,
        ReachableTileView(
          coordinate: _otherExit,
          costUnits: 4,
          exhaustsMovement: false,
        ),
        ReachableTileView(
          coordinate: (col: 2, row: 5),
          costUnits: 2,
          exhaustsMovement: false,
        ),
      ],
    ),
  );

  test('cycles by cost, column and row while hiding the current marker', () {
    const order = [(col: 2, row: 5), _otherExit, _exit, (col: 1, row: 5)];
    expect(cycle(multiple), (count: 4, current: null, next: order.first));
    for (final (index, hex) in order.indexed) {
      final state = _preview(multiple, hex);
      expect(cycle(state), (
        count: 4,
        current: index + 1,
        next: order[(index + 1) % order.length],
      ));
      expect(targets(player, state).withdrawal, order.toSet()..remove(hex));
    }
  });

  test(
    'one safe choice can be previewed only once, even after manual input',
    () {
      final unsafe = _preview(moving, (col: 1, row: 0));
      for (final state in [moving, unsafe]) {
        expect(cycle(state), (count: 1, current: null, next: _exit));
      }
      final preview = _preview(moving, _exit);
      expect(cycle(preview), (count: 1, current: 1, next: null));
      expect(targets(player, preview).withdrawal, isEmpty);
    },
  );

  test('an active preview cannot restore a hidden or threatened exit', () {
    final preview = _preview(moving, _exit);
    for (final view in [
      _visible(player, [_origin, _city]),
      promisedWithdrawal(
        scene.player,
        status: DiplomaticRelationStatusView.war,
      ),
    ]) {
      expect(cycle(preview, view), (count: 0, current: null, next: null));
    }
  });

  test('a failed preview or command leaves only other exits available', () {
    final failed = _preview(multiple, (col: 2, row: 5)).copyWith(
      movementError: const MapMovementFailure.rejected(
        CommandRejectionCodeView.moveTargetOccupied,
      ),
    );
    for (final state in [failed, failed.copyWith(clearRoute: true)]) {
      expect(cycle(state), (count: 3, current: null, next: _otherExit));
    }
  });

  test('a stale, mismatched or busy preview cannot start another one', () {
    final preview = _preview(multiple, _exit);
    for (final state in [
      preview.copyWith(selected: _otherExit),
      preview.copyWith(
        route: testRoutePlanView(
          origin: _origin,
          target: _exit,
          stamp: testSessionStamp(revision: 1),
        ),
      ),
      preview.copyWith(
        actionDeck: ActionDeckViewState(
          unitId: moving.selectedUnitId!,
          loading: true,
        ),
      ),
    ]) {
      expect(cycle(state), isNull);
    }
  });
}

MapInteractionState _preview(MapInteractionState state, MapHexCoordinate hex) =>
    state.copyWith(
      selected: hex,
      route: testRoutePlanView(origin: _origin, target: hex),
    );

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

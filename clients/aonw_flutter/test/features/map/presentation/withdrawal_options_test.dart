import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/withdrawal_options.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';
import 'widgets/map_withdrawal_fixture.dart';

const _origin = (col: 1, row: 1);
const _city = (col: 3, row: 1);
const _stop = (col: 1, row: 0);
const _outside = (col: 0, row: 1);
const _corner = (col: 0, row: 0);
const _attacker = (col: 2, row: 1);

void main() {
  final scene = testMapScene(
    cols: 10,
    rows: 6,
    units: [
      testVisibleUnit(coordinate: _origin),
      testVisibleUnit(
        id: 'enemy',
        ownerPlayerId: 'other',
        coordinate: _attacker,
        threatenedHexes: const [_outside],
      ),
    ],
  );
  final player = promisedWithdrawal(scene.player);
  final hostile = promisedWithdrawal(
    scene.player,
    status: DiplomaticRelationStatusView.war,
  );
  final moving = MapInteractionState(
    selected: _origin,
    selectedUnitId: 'preview-commander',
    moveTargeting: true,
    reachable: testReachableView(tiles: [withdrawalTiles.last]),
  );

  WithdrawalOptions? options(
    PlayerMapView view, [
    MapInteractionState? state,
  ]) => WithdrawalOptions.forSelection(
    map: scene.map,
    player: view,
    interaction: state ?? moving,
  );

  test('unrelated, stale, spent and safe selections have no fallback', () {
    expect(options(scene.player), isNull);
    for (final query in [
      testReachableView(revision: 1),
      testReachableView(availableMovementUnits: 0),
      testReachableView(tiles: withdrawalTiles),
    ]) {
      expect(options(player, moving.copyWith(reachable: query)), isNull);
    }
    expect(options(player, moving.copyWith(movementPending: true)), isNull);
  });

  test('distinguishes a promise, a hostile range and both together', () {
    expect(options(player)!.block, WithdrawalBlock.promise);
    final exposed = options(
      hostile,
      moving.copyWith(
        reachable: testReachableView(tiles: [withdrawalTiles.first]),
      ),
    )!;
    expect(exposed.block, WithdrawalBlock.threat);
    expect(exposed.targets, isNot(contains(_outside)));
    final mixed = options(
      hostile,
      moving.copyWith(reachable: testReachableView(tiles: withdrawalTiles)),
    )!;
    expect(mixed.block, WithdrawalBlock.mixed);
    expect(mixed.threats, {_outside});
  });

  test('uses the earliest deadline and avoids every promise zone', () {
    final both = promisedWithdrawal(
      player,
      partner: 'second',
      center: (col: 3, row: 0),
      due: 8,
    );
    final result = options(both)!;
    expect(result.city, (name: 'Vienna', due: 8));
    expect(result.zones[_origin], hasLength(2));
    expect(result.targets, isNotEmpty);
    expect(result.targets.any(result.zones.containsKey), isFalse);
  });

  test('no legal visible first step means no speculative route requests', () {
    final hidden = _visible(player, [_origin, _city]);
    final empty = moving.copyWith(
      reachable: testReachableView(tiles: const []),
    );
    for (final result in [options(hidden)!, options(player, empty)!]) {
      expect(result.block, WithdrawalBlock.noVisibleMove);
      expect(result.targets, isEmpty);
    }
  });

  test(
    'probes nearby alternatives without duplicating this turn or the origin',
    () {
      final result = options(player)!;
      expect(result.targets.take(2), [_outside, _corner]);
      expect(result.targets, hasLength(8));
      expect(result.targets.toSet(), hasLength(8));
      expect(result.targets, isNot(contains(_origin)));
      expect(result.targets, isNot(contains(_stop)));
      expect(result.targets, options(player)!.targets);
      expect(() => result.targets.clear(), throwsUnsupportedError);
    },
  );

  test('excludes fog, threatened destinations and the failed target', () {
    final view = _visible(hostile, [
      _origin,
      _city,
      _stop,
      _outside,
      _corner,
      _attacker,
    ]);
    expect(options(view)!.targets, [_corner]);
    final failed = moving.copyWith(
      selected: _corner,
      movementError: const MapMovementFailure.rejected(
        CommandRejectionCodeView.movePathNotFound,
      ),
    );
    expect(options(view, failed)!.targets, isEmpty);
  });

  test(
    'another unit and a foreign city each block an otherwise clear tile',
    () {
      final occupied = testMapScene(
        cols: 10,
        rows: 6,
        units: [
          testVisibleUnit(coordinate: _origin),
          testVisibleUnit(id: 'ally', coordinate: _corner),
        ],
        cities: [
          testCityView(
            id: 'neutral',
            ownerPlayerId: 'third',
            owned: false,
            center: _outside,
          ),
        ],
      );
      final view = _visible(promisedWithdrawal(occupied.player), [
        _origin,
        _city,
        _stop,
        _outside,
        _corner,
      ]);
      expect(options(view)!.block, WithdrawalBlock.promise);
      expect(options(view)!.targets, isEmpty);
    },
  );
}

PlayerMapView _visible(PlayerMapView player, List<MapHexCoordinate> visible) =>
    targetFeedbackPlayer(
      player,
      fog: MapFogView(
        enabled: true,
        visibleHexes: visible,
        discoveredHexes: [...visible, (col: 0, row: 2)],
      ),
    );

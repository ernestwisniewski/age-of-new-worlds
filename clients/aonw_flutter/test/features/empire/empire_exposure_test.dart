import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_exposure.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/map_target_feedback_test_fixture.dart';
import '../../support/map_test_fixture.dart';

const _city = (col: 1, row: 1);
const _other = (col: 2, row: 1);
const _origin = (col: 1, row: 0);
const _border = (col: 0, row: 1);

void main() {
  for (final status in [
    DiplomaticRelationStatusView.war,
    DiplomaticRelationStatusView.hostile,
  ]) {
    test('counts each exposed asset once in overview order for $status', () {
      final player = _player(status: status, overlapping: true);
      final exposure = EmpireExposure.forPlayer(
        player,
        testEmpireOverview(player),
      );
      expect(exposure.cityIds, orderedEquals(['second', 'first']));
      expect(exposure.unitIds, orderedEquals(['scout', 'guard', 'archer']));
      expect(() => exposure.cityIds.clear(), throwsUnsupportedError);
      expect(() => exposure.unitIds.add('new'), throwsUnsupportedError);
    });
  }

  for (final status in [
    null,
    DiplomaticRelationStatusView.neutral,
    DiplomaticRelationStatusView.friendly,
    DiplomaticRelationStatusView.truce,
  ]) {
    test('ignores a foreign range without known hostility for $status', () {
      _expectSafe(_player(status: status));
    });
  }

  test('uses the projected hexes, never proximity or territory alone', () {
    final player = _player(range: const [_border, _other]);
    final exposure = EmpireExposure.forPlayer(
      player,
      testEmpireOverview(player),
    );
    expect(exposure.cityIds, orderedEquals(['second']));
    expect(exposure.unitIds, orderedEquals(['scout']));
  });

  test('requires visibility of both source and targets', () {
    final player = _player();
    _expectSafe(_visible(player, const [_city, _other]));
    _expectSafe(_visible(player, const [_origin]));
    final partial = _visible(player, const [_origin, _city]);
    final exposure = EmpireExposure.forPlayer(
      partial,
      testEmpireOverview(partial),
    );
    expect(exposure.cityIds, orderedEquals(['first']));
    expect(exposure.unitIds, orderedEquals(['guard', 'archer']));
  });

  test(
    'a different snapshot or new owner cannot expose the former targets',
    () {
      final player = _player();
      final view = testEmpireOverview(player);
      final refreshed = targetFeedbackPlayer(
        player,
        stamp: testSessionStamp(revision: 1),
      );
      final stale = EmpireExposure.forPlayer(refreshed, view);
      expect(stale.cityIds, isEmpty);
      expect(stale.unitIds, isEmpty);
      final changed = EmpireExposure.forPlayer(_player(owner: 'third'), view);
      expect(changed.cityIds, isEmpty);
      expect(changed.unitIds, isEmpty);
    },
  );
}

void _expectSafe(PlayerMapView player) {
  final exposure = EmpireExposure.forPlayer(player, testEmpireOverview(player));
  expect(exposure.cityIds, isEmpty);
  expect(exposure.unitIds, isEmpty);
}

PlayerMapView _visible(PlayerMapView player, List<MapHexCoordinate> visible) =>
    targetFeedbackPlayer(
      player,
      fog: MapFogView(
        enabled: true,
        discoveredHexes: [_origin, _city, if (visible.contains(_other)) _other],
        visibleHexes: visible,
      ),
    );

PlayerMapView _player({
  DiplomaticRelationStatusView? status = DiplomaticRelationStatusView.war,
  bool overlapping = false,
  String owner = 'preview-player',
  List<MapHexCoordinate> range = const [_city, _other],
}) => testMapScene(
  diplomacy: DiplomacyView(
    relations: [
      if (status != null)
        DiplomaticRelationView(
          counterpartPlayerId: 'other',
          status: status,
          relationScore: 0,
          statusExpiresOnTurn: null,
          lastChangedTurn: null,
          lastChangeReason: null,
        ),
    ],
    proposals: const [],
    messages: const [],
    resourceTradeAgreements: const [],
  ),
  cities: [
    testCityView(id: 'second', ownerPlayerId: owner, center: _other),
    testCityView(
      id: 'first',
      ownerPlayerId: owner,
      center: _city,
      visibleControlledHexes: const [_city, _border],
    ),
  ],
  units: [
    testVisibleUnit(id: 'scout', ownerPlayerId: owner, coordinate: _other),
    testVisibleUnit(id: 'guard', ownerPlayerId: owner, coordinate: _city),
    testVisibleUnit(id: 'archer', ownerPlayerId: owner, coordinate: _city),
    testVisibleUnit(
      id: 'attacker',
      ownerPlayerId: 'other',
      coordinate: _origin,
      threatenedHexes: range,
    ),
    if (overlapping)
      testVisibleUnit(
        id: 'attacker2',
        ownerPlayerId: 'other',
        coordinate: (col: 2, row: 0),
        threatenedHexes: range,
      ),
  ],
).player;

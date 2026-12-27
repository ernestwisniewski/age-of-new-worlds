part of 'recipient_projection_cache_test.dart';

void _registerRoadNetworkTests() {
  test(
    'a city patch clears and restores road income without reopening the game',
    () {
      AonwPlayerCityView city(bool connected) => AonwPlayerCityView(
        id: 'west',
        ownerPlayerId: 'player-1',
        name: 'West',
        center: const AonwCoordinate(col: 0, row: 1),
        visibleControlledHexes: const [],
        ownedDetails: AonwOwnedCityDetails(
          population: 2,
          workedHexes: const [],
          preferredExpansionHex: null,
          roadConnection: connected ? (gold: 1, supply: 1) : null,
        ),
      );
      final cache = _cache(_snapshot(units: const [], cities: [city(true)]));
      for (final (revision, connected) in [(1, false), (2, true)]) {
        final result = cache.apply(
          _command(
            stamp: _stamp(revision: revision, stateDigest: 'd' * 64),
            patch: _patch(
              fromRevision: revision - 1,
              toRevision: revision,
              turn: 1,
              upsertedCities: [city(connected)],
            ),
          ),
        );
        final view = const PlayerMapViewMapper().fromWire(
          result,
          map: testMapScene().map,
          actorPlayerId: 'player-1',
        );
        expect(
          view.cities.single.ownedDetails!.roadConnection,
          connected ? (gold: 1, supply: 1) : null,
        );
      }
    },
  );

  test('road-only updates replace or clear the previous network status', () {
    final cache = _cache(_snapshot(units: const []));
    final map = testMapScene().map;
    for (final (revision, expected) in [
      (1, RoadNetworkStatusView.isolated),
      (2, RoadNetworkStatusView.connected),
      (3, RoadNetworkStatusView.blockaded),
      (4, null),
    ]) {
      final road = AonwRoadView.fromJson({
        'coordinate': {'col': 1, 'row': 1},
        'condition': 'operational',
        if (expected != null) 'network': expected.name,
      });
      final before = cache.snapshot;
      final after = cache.apply(
        _command(
          stamp: _stamp(revision: revision, stateDigest: 'd' * 64),
          patch: _patch(
            fromRevision: revision - 1,
            toRevision: revision,
            turn: 1,
            upsertedRoads: [road],
          ),
        ),
      );
      expect(after.roads.single, same(road));
      final view = const PlayerMapViewMapper().fromWire(
        after,
        map: map,
        actorPlayerId: 'player-1',
      );
      expect(view.roadAt((col: 1, row: 1))?.network, expected);
      expect(view.roads.single.condition, TransportConditionView.operational);
      expect(before.stamp.revision, revision - 1);
    }
  });
}

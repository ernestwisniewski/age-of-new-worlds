part of 'recipient_projection_cache_test.dart';

void _registerRoadNetworkTests() {
  test(
    'private bypass alerts survive resync and invalid patches cannot replace them',
    () {
      final cache = _cache(_snapshot(units: const []));
      AonwCommandResult patch(int revision, int? endpoint) => _command(
        stamp: _stamp(revision: revision, stateDigest: 'd' * 64),
        patch: _patch(
          fromRevision: revision - 1,
          toRevision: revision,
          turn: 1,
          upsertedUnits: [_worker(endpoint)],
        ),
      );
      final reported = cache.apply(patch(1, 2));
      expect(reported.units.single.ownedDetails!.bypassStop!.endpoint.col, 2);
      expect(() => cache.apply(patch(2, 3)), throwsFormatException);
      expect(cache.snapshot, same(reported));
      cache.replaceAfterResync(_snapshot(revision: 2, units: [_worker(2)]));
      final player = const PlayerMapViewMapper().fromWire(
        cache.snapshot,
        map: testMapScene().map,
        actorPlayerId: 'player-1',
      );
      expect(player.units.single.bypassStop?.reason.name, 'blockade');
      expect(
        cache.apply(patch(3, null)).units.single.ownedDetails!.bypassStop,
        isNull,
      );
    },
  );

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

  test(
    'road patches replace network and private damage status independently',
    () {
      final cache = _cache(_snapshot(units: const []));
      final map = testMapScene().map;
      for (final (revision, expected, damage) in [
        (1, RoadNetworkStatusView.isolated, null),
        (2, RoadNetworkStatusView.connected, null),
        (3, RoadNetworkStatusView.blockaded, null),
        (4, null, null),
        (5, null, true),
        (6, null, false),
        (7, null, true),
        (8, RoadNetworkStatusView.connected, null),
      ]) {
        final road = AonwRoadView.fromJson({
          'coordinate': {'col': 1, 'row': 1},
          'condition': damage == null ? 'operational' : 'pillaged',
          if (damage == true) 'ownedDamage': true,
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
        expect(view.roads.single.ownedDamage, damage == true);
        expect(view.damagedRoads.contains((col: 1, row: 1)), damage == true);
        expect(
          view.roads.single.condition,
          damage == null
              ? TransportConditionView.operational
              : TransportConditionView.pillaged,
        );
        expect(before.stamp.revision, revision - 1);
      }
    },
  );
}

AonwPlayerUnitView _worker(int? endpoint) => AonwPlayerUnitView(
  id: 'crew',
  ownerPlayerId: 'player-1',
  kind: AonwUnitKind.worker,
  name: 'Worker',
  coordinate: const AonwCoordinate(col: 0, row: 0),
  movementUnits: 8,
  posture: AonwUnitPosture.active,
  workerBuildCharges: 2,
  workerJob: null,
  workerAssignment: null,
  ownedDetails: AonwOwnedUnitDetails(
    canOfferCityFounding: false,
    canExcavateArtifact: false,
    canStoreArtifact: false,
    army: const [],
    queuedPath: null,
    merchantTradeRoute: null,
    workerJob: null,
    cityFoundingJob: null,
    workerAssignment: null,
    excavatingArtifactId: null,
    workerBuildCharges: 2,
    experiencePoints: 0,
    bypassStop: endpoint == null
        ? null
        : AonwBypassStop(
            reason: AonwBypassStopReason.blockade,
            endpoint: AonwCoordinate(col: endpoint, row: 1),
          ),
  ),
);

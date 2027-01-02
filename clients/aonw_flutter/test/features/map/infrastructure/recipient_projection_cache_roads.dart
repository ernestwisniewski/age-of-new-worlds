part of 'recipient_projection_cache_test.dart';

void _registerRoadNetworkTests() {
  test(
    'private field repair patches preserve ownership, validate bounds and clear stops',
    () {
      const origin = AonwCoordinate(col: 0, row: 0);
      const middle = AonwCoordinate(col: 1, row: 0);
      const end = AonwCoordinate(col: 2, row: 0);
      const outside = AonwCoordinate(col: 3, row: 0);
      const site = (col: 2, row: 0);
      const field = AonwFieldImprovementView(
        coordinate: end,
        improvement: AonwFieldImprovementKind.mine,
        ownedByRecipient: true,
        pillaged: true,
      );
      final cache = _cache(
        _snapshot(units: const [], fieldImprovements: const [field]),
      );
      PlayerMapView patch(AonwPlayerUnitView worker, {AonwPlayerFogView? fog}) {
        final revision = cache.snapshot.stamp.revision;
        final snapshot = cache.apply(
          _command(
            stamp: _stamp(revision: revision + 1, stateDigest: 'd' * 64),
            patch: _patch(
              fromRevision: revision,
              toRevision: revision + 1,
              turn: 1,
              fog: fog,
              upsertedUnits: [worker],
            ),
          ),
        );
        return const PlayerMapViewMapper().fromWire(
          snapshot,
          map: testMapScene().map,
          actorPlayerId: 'player-1',
        );
      }

      AonwPlayerUnitView active(List<AonwCoordinate> path) => _worker(
        null,
        job: AonwRoadConstructionJobView(
          repairedImprovement: AonwFieldImprovementKind.mine,
          target: origin,
          path: path,
          remainingTurns: path.length,
          totalTurns: path.length,
        ),
      );
      AonwPlayerUnitView stopped(AonwCoordinate hex) => _worker(
        null,
        improvementRepairStop: AonwBypassStop(
          reason: AonwBypassStopReason.lostSight,
          endpoint: hex,
        ),
      );
      final busy = patch(active(const [origin, middle, end]));
      expect(busy.assignedToLayer(site, field: true), isTrue);
      expect(busy.assignedToLayer(site, field: false), isFalse);
      final assigned = cache.snapshot;
      expect(
        () => patch(active(const [origin, middle, end, outside])),
        throwsFormatException,
      );
      expect(() => patch(stopped(outside)), throwsFormatException);
      expect(cache.snapshot, same(assigned));
      final alert = patch(
        stopped(end),
        fog: const AonwPlayerFogView(
          enabled: true,
          discoveredHexes: [origin, middle, end],
          visibleHexes: [origin],
        ),
      );
      expect(alert.repairWorkers, isEmpty);
      expect(alert.repairStops, isEmpty);
      expect(
        alert.improvementRepairStops[site]?.reason,
        BypassStopReasonView.lostSight,
      );
      expect(alert.repairSites, {site});
      final cleared = patch(_worker(null));
      expect(cleared.improvementRepairStops, isEmpty);
      expect(cleared.units.single.improvementRepairStop, isNull);
    },
  );

  test(
    'repair patches replace assignments and reject out-of-map suffixes atomically',
    () {
      const site = (col: 2, row: 0);
      const origin = AonwCoordinate(col: 0, row: 0);
      const middle = AonwCoordinate(col: 1, row: 0);
      const end = AonwCoordinate(col: 2, row: 0);
      const damage = AonwRoadView(
        coordinate: end,
        condition: AonwTransportCondition.pillaged,
        ownedDamage: true,
      );
      final cache = _cache(_snapshot(units: const []));
      AonwCommandResult patch(int revision, AonwPlayerUnitView worker) =>
          _command(
            stamp: _stamp(revision: revision, stateDigest: 'd' * 64),
            patch: _patch(
              fromRevision: revision - 1,
              toRevision: revision,
              turn: 1,
              upsertedUnits: [worker],
              upsertedRoads: const [damage],
            ),
          );
      AonwPlayerUnitView active(List<AonwCoordinate> path) => _worker(
        null,
        job: AonwRoadConstructionJobView(
          repair: true,
          target: origin,
          path: path,
          remainingTurns: path.length,
          totalTurns: path.length,
        ),
      );
      final map = testMapScene().map;
      final mapper = const PlayerMapViewMapper();
      final initial = cache.apply(
        patch(1, active(const [origin, middle, end])),
      );
      final assigned = mapper.fromWire(
        initial,
        map: map,
        actorPlayerId: 'player-1',
      );
      expect(assigned.repairWorkers[site]?.id, 'crew');
      expect(assigned.repairStops, isEmpty);
      final invalid = active(const [
        origin,
        middle,
        end,
        AonwCoordinate(col: 3, row: 0),
      ]);
      expect(() => cache.apply(patch(2, invalid)), throwsFormatException);
      expect(cache.snapshot, same(initial));
      const stop = AonwBypassStop(
        reason: AonwBypassStopReason.enemyRange,
        endpoint: end,
      );
      final stopped = cache.apply(patch(2, _worker(null, repairStop: stop)));
      final player = mapper.fromWire(
        stopped,
        map: map,
        actorPlayerId: 'player-1',
      );
      expect(player.repairWorkers, isEmpty);
      expect(player.repairStops[site]?.reason.name, 'enemyRange');
      expect(player.units.single.bypassStop, isNull);
    },
  );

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

AonwPlayerUnitView _worker(
  int? endpoint, {
  AonwWorkerJobView? job,
  AonwBypassStop? repairStop,
  AonwBypassStop? improvementRepairStop,
}) => AonwPlayerUnitView(
  id: 'crew',
  ownerPlayerId: 'player-1',
  kind: AonwUnitKind.worker,
  name: 'Worker',
  coordinate: const AonwCoordinate(col: 0, row: 0),
  movementUnits: job == null ? 8 : 0,
  posture: AonwUnitPosture.active,
  workerBuildCharges: 2,
  workerJob: job,
  workerAssignment: null,
  ownedDetails: AonwOwnedUnitDetails(
    canOfferCityFounding: false,
    canExcavateArtifact: false,
    canStoreArtifact: false,
    army: const [],
    queuedPath: null,
    merchantTradeRoute: null,
    workerJob: job,
    cityFoundingJob: null,
    workerAssignment: null,
    excavatingArtifactId: null,
    workerBuildCharges: 2,
    experiencePoints: 0,
    repairStop: repairStop,
    improvementRepairStop: improvementRepairStop,
    bypassStop: endpoint == null
        ? null
        : AonwBypassStop(
            reason: AonwBypassStopReason.blockade,
            endpoint: AonwCoordinate(col: endpoint, row: 1),
          ),
  ),
);

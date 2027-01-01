part of 'player_map_view_mapper_test.dart';

const _storedRouteSteps = [
  AonwPersistedMovementStep(
    coordinate: AonwCoordinate(col: 0, row: 0),
    enterCostUnits: 0,
    cumulativeCostUnits: 0,
  ),
  AonwPersistedMovementStep(
    coordinate: AonwCoordinate(col: 1, row: 0),
    enterCostUnits: 2,
    cumulativeCostUnits: 2,
  ),
];

void registerStoredUnitRouteCases(PlayerMapViewMapper mapper) {
  PlayerMapView read(
    AonwOwnedUnitDetails details, {
    String owner = 'player-1',
  }) => mapper.fromWire(
    _snapshot([_unit('unit-a', ownerPlayerId: owner, ownedDetails: details)]),
    map: testMapScene().map,
    actorPlayerId: 'player-1',
  );

  test(
    'private bypass stops preserve the approved endpoint within the map',
    () {
      PlayerMapView interrupted(
        AonwBypassStopReason reason, {
        String owner = 'player-1',
        int col = 2,
        AonwUnitKind kind = AonwUnitKind.worker,
      }) {
        final details = AonwOwnedUnitDetails(
          canOfferCityFounding: false,
          canExcavateArtifact: false,
          canStoreArtifact: false,
          bypassStop: AonwBypassStop(
            reason: reason,
            endpoint: AonwCoordinate(col: col, row: 1),
          ),
          army: const [],
          queuedPath: null,
          merchantTradeRoute: null,
          workerJob: null,
          cityFoundingJob: null,
          workerAssignment: null,
          excavatingArtifactId: null,
          workerBuildCharges: 2,
          experiencePoints: 0,
        );
        return mapper.fromWire(
          _snapshot([
            _unit(
              'worker',
              col: 1,
              ownerPlayerId: owner,
              kind: kind,
              ownedDetails: details,
            ),
          ]),
          map: testMapScene().map,
          actorPlayerId: 'player-1',
        );
      }

      for (final reason in AonwBypassStopReason.values) {
        final player = interrupted(reason);
        final report = player.visibleBypassStop(player.units.single)!;
        expect(report.reason, BypassStopReasonView.values.byName(reason.name));
        expect(report.endpoint, (col: 2, row: 1));
      }
      const reason = AonwBypassStopReason.enemyRange;
      expect(
        () => interrupted(reason, owner: 'player-2'),
        throwsFormatException,
      );
      expect(() => interrupted(reason, col: 3), throwsFormatException);
      expect(
        () => interrupted(reason, kind: AonwUnitKind.warrior),
        throwsFormatException,
      );
    },
  );

  test('only the owner can inspect a halted supply return', () {
    for (final reason in AonwSupplyReturnStop.values) {
      final details = AonwOwnedUnitDetails(
        canOfferCityFounding: false,
        canExcavateArtifact: false,
        canStoreArtifact: false,
        needsArmySupply: true,
        supplyReturnStop: reason,
        army: const [],
        queuedPath: null,
        merchantTradeRoute: null,
        workerJob: null,
        cityFoundingJob: null,
        workerAssignment: null,
        excavatingArtifactId: null,
        workerBuildCharges: 0,
        experiencePoints: 0,
      );
      final unit = read(details).units.single;
      expect(
        unit.supplyReturnStop,
        SupplyReturnStopView.values.byName(reason.name),
      );
      expect(unit.queuedRoute, isNull);
      expect(() => read(details, owner: 'player-2'), throwsFormatException);
    }
  });

  test('retains exact immutable steps and rejects foreign private routes', () {
    final details = _routeDetails(_storedRouteSteps);
    final route = read(details).units.single.queuedRoute!;
    expect(route.steps.map((step) => step.coordinate), [
      (col: 0, row: 0),
      (col: 1, row: 0),
    ]);
    expect(route.supplyRecovery, isFalse);
    final monitored = read(_routeDetails(_storedRouteSteps, guarded: true));
    expect(monitored.units.single.queuedRoute!.supplyRecovery, isTrue);
    expect(route.steps.last.enterCostUnits, 2);
    expect(route.steps.last.cumulativeCostUnits, 2);
    expect(() => route.steps.clear(), throwsUnsupportedError);
    expect(() => read(details, owner: 'player-2'), throwsFormatException);
  });

  test('rejects inconsistent stored turns and road indices', () {
    for (final turns in [
      [1],
      [0, 1],
      [1, 0],
      [1, 3],
    ]) {
      expect(
        () => read(_routeDetails(_storedRouteSteps, turns: turns)),
        throwsFormatException,
      );
    }
    for (final roads in [
      [0],
      [2],
      [1, 1],
    ]) {
      expect(
        () => read(_routeDetails(_storedRouteSteps, roads: roads)),
        throwsFormatException,
      );
    }
    final route = read(
      _routeDetails(_storedRouteSteps, roads: [1]),
    ).units.single.queuedRoute!;
    expect(route.roadStepIndices, {1});
    expect(route.stepTurns, [1, 1]);
    expect(() => route.stepTurns.clear(), throwsUnsupportedError);
  });

  test(
    'rejects missing, displaced, out-of-map and inconsistent route steps',
    () {
      for (final steps in <List<AonwPersistedMovementStep>>[
        [],
        [_storedRouteSteps.first],
        [_storedRouteSteps.last, _storedRouteSteps.first],
        [
          _storedRouteSteps.first,
          const AonwPersistedMovementStep(
            coordinate: AonwCoordinate(col: 10000, row: 0),
            enterCostUnits: 2,
            cumulativeCostUnits: 2,
          ),
        ],
        [
          _storedRouteSteps.first,
          const AonwPersistedMovementStep(
            coordinate: AonwCoordinate(col: 1, row: 0),
            enterCostUnits: 2,
            cumulativeCostUnits: 3,
          ),
        ],
      ]) {
        expect(() => read(_routeDetails(steps)), throwsFormatException);
      }
      expect(
        () => read(
          _routeDetails(
            _storedRouteSteps,
            target: const AonwCoordinate(col: 2, row: 0),
          ),
        ),
        throwsFormatException,
      );
    },
  );
}

AonwOwnedUnitDetails _routeDetails(
  List<AonwPersistedMovementStep> steps, {
  List<int> turns = const [1, 1],
  List<int> roads = const [],
  bool guarded = false,
  AonwCoordinate target = const AonwCoordinate(col: 1, row: 0),
}) => AonwOwnedUnitDetails(
  canOfferCityFounding: false,
  canExcavateArtifact: false,
  canStoreArtifact: false,
  army: const [],
  queuedPath: AonwQueuedMovePath(
    stepTurns: turns,
    roadStepIndices: roads,
    target: target,
    supplyRecovery: guarded,
    steps: steps,
  ),
  merchantTradeRoute: null,
  workerJob: null,
  cityFoundingJob: null,
  workerAssignment: null,
  excavatingArtifactId: null,
  workerBuildCharges: 0,
  experiencePoints: 0,
);

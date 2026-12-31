part of 'unit_action_options_view_mapper_test.dart';

const _center = AonwCoordinate(col: 2, row: 0);
const _road = AonwCoordinate(col: 1, row: 0);
const _origin = AonwCoordinate(col: 0, row: 0);
const _enemy = AonwCoordinate(col: 1, row: 1);
const _path = [_center, _road, _origin];

void _armySupplyMapMapperCases() {
  test('preserves the path and disclosed threats on discovered roads', () {
    final projection = _mapSupply(
      blockades: const [_enemy],
      threatened: const [_road],
      discovered: const [(col: 1, row: 0)],
    );
    expect(projection.city, {(col: 2, row: 0), (col: 0, row: 0)});
    expect(projection.road, isEmpty);
    expect(projection.blockades, {(col: 1, row: 1)});
    expect(projection.threatened, {(col: 1, row: 0)});
    expect(projection.path, [
      (col: 2, row: 0),
      (col: 1, row: 0),
      (col: 0, row: 0),
    ]);
    expect(() => projection.city.clear(), throwsUnsupportedError);
    expect(() => projection.path.clear(), throwsUnsupportedError);
  });

  test('disruptions only expose known owned roads and cut friendly units', () {
    ArmySupplyMapView cut({
      List<String> ids = const ['preview-commander'],
      bool ownRoad = true,
      bool visibleRoad = true,
    }) => _mapSupply(
      supply: _unavailableSupply(AonwArmySupplyStatus.cut),
      city: const [],
      visibleRoad: visibleRoad,
      ownRoad: ownRoad,
      blockades: const [_enemy],
      disconnectedRoads: const [_road],
      cutUnitIds: ids,
    );
    final view = cut();
    expect(view.cutUnitIds, {'preview-commander'});
    expect(view.disconnectedRoads, {(col: 1, row: 0)});
    expect(() => view.cutUnitIds.clear(), throwsUnsupportedError);
    expect(() => view.disconnectedRoads.clear(), throwsUnsupportedError);
    for (final id in ['enemy', 'missing']) {
      expect(() => cut(ids: ['preview-commander', id]), throwsFormatException);
    }
    expect(() => cut(ownRoad: false), throwsFormatException);
    expect(() => cut(visibleRoad: false), throwsFormatException);
  });

  test('off-path blockers must be on an owned dispatch road', () {
    ArmySupplyMapView gate(bool ownRoad) => _mapSupply(
      supply: _unavailableSupply(AonwArmySupplyStatus.cut),
      city: const [],
      center: (col: 0, row: 0),
      path: const [_origin],
      blockades: const [_road],
      pathBlockades: const [_road],
      disconnectedRoads: const [],
      cutUnitIds: const ['preview-commander'],
      enemyTile: (col: 1, row: 0),
      ownRoad: ownRoad,
    );
    final view = gate(true);
    expect(view.pathBlockades, [(col: 1, row: 0)]);
    expect(() => view.pathBlockades.clear(), throwsUnsupportedError);
    expect(() => gate(false), throwsFormatException);
  });

  test('verified endpoints remain known even with incomplete sight', () {
    final path = _mapSupply(city: const [], visibleEndpoints: false).path;
    expect(path.first, (col: 2, row: 0));
    expect(path.last, (col: 0, row: 0));
    final garrison = _mapSupply(
      city: const [],
      center: (col: 0, row: 0),
      path: const [_origin],
      visibleEndpoints: false,
      supply: _citySupply(source: _origin, distance: 0),
    );
    expect(garrison.path.single, (col: 0, row: 0));
  });

  test('only an owned road permits a hidden intermediate path hex', () {
    expect(_mapSupply().path, hasLength(3));
    expect(() => _mapSupply(ownRoad: false), throwsFormatException);
    expect(() => _mapSupply(city: const [_road]), throwsFormatException);
    expect(() => _mapSupply(road: const [_road]), throwsFormatException);
    expect(() => _mapSupply(threatened: const [_road]), throwsFormatException);
    expect(
      () => _mapSupply(
        threatened: const [_road],
        discovered: const [(col: 1, row: 0)],
        visibleEnemy: false,
      ),
      throwsFormatException,
    );
    expect(
      () => _mapSupply(threatened: const [_origin]),
      throwsFormatException,
    );
  });

  test('blockades require an actual foreign unit in current sight', () {
    expect(() => _mapSupply(blockades: const [_origin]), throwsFormatException);
    expect(
      () => _mapSupply(
        blockades: const [_enemy],
        visibleEnemy: false,
        discovered: const [(col: 1, row: 1)],
      ),
      throwsFormatException,
    );
    expect(
      () => _mapSupply(blockades: const [_enemy], includeEnemy: false),
      throwsFormatException,
    );
  });

  test('rejects off-map layers and paths for another city or unit', () {
    expect(
      () => _mapSupply(road: const [AonwCoordinate(col: 3, row: 0)]),
      throwsFormatException,
    );
    expect(() => _mapSupply(ownCity: false), throwsFormatException);
    expect(
      () => _mapSupply(path: const [_center, _road, _enemy]),
      throwsFormatException,
    );
  });

  _recoveryMapperCases();

  test('allows a counterfactual path or no path when supply is cut', () {
    final cut = _unavailableSupply(AonwArmySupplyStatus.cut);
    expect(_mapSupply(supply: cut, city: const []).path, hasLength(3));
    expect(_mapSupply(supply: cut, path: const []).path, isEmpty);
  });
}

void _recoveryMapperCases() {
  ArmySupplyRecoveryView resolve({
    List<AonwCoordinate> path = const [_origin, _road, _center],
    bool visibleRoad = true,
    bool ownCity = true,
    bool friendlyOccupant = false,
  }) => _mapSupply(
    supply: _unavailableSupply(AonwArmySupplyStatus.outOfRange),
    city: [path.last],
    path: const [],
    visibleRoad: visibleRoad,
    discovered: const [(col: 1, row: 0)],
    ownCity: ownCity,
    friendlyOccupant: friendlyOccupant,
    recovery: AonwArmySupplyRecovery(
      path: path,
      estimatedTurns: 1,
      totalCostUnits: 8,
      recoveryPerTurn: 2,
    ),
  ).recovery!;

  test('returns an immutable route into a vacant owned city', () {
    final route = resolve();
    expect(route.path, [(col: 0, row: 0), (col: 1, row: 0), (col: 2, row: 0)]);
    expect(route.target, (col: 2, row: 0));
    expect(route.estimatedTurns, 1);
    expect(route.totalCostUnits, 8);
    expect(route.recoveryPerTurn, 2);
    expect(() => route.path.clear(), throwsUnsupportedError);
  });

  test(
    'rejects wrong origins, terrain outside current sight and occupancy',
    () {
      expect(
        () => resolve(path: const [_road, _center]),
        throwsFormatException,
      );
      expect(() => resolve(visibleRoad: false), throwsFormatException);
      expect(() => resolve(ownCity: false), throwsFormatException);
      expect(() => resolve(friendlyOccupant: true), throwsFormatException);
      expect(
        () => resolve(path: const [_origin, _road, _enemy]),
        throwsFormatException,
      );
    },
  );
}

ArmySupplyMapView _mapSupply({
  List<AonwCoordinate> city = const [_center, _origin],
  List<AonwCoordinate> road = const [],
  List<AonwCoordinate> path = _path,
  List<AonwCoordinate> blockades = const [],
  List<AonwCoordinate> threatened = const [],
  List<AonwCoordinate> disconnectedRoads = const [],
  List<AonwCoordinate> pathBlockades = const [],
  List<String> cutUnitIds = const [],
  List<MapHexCoordinate> discovered = const [],
  MapHexCoordinate center = (col: 2, row: 0),
  bool visibleEndpoints = true,
  bool visibleRoad = false,
  bool friendlyOccupant = false,
  bool visibleEnemy = true,
  MapHexCoordinate enemyTile = (col: 1, row: 1),
  bool includeEnemy = true,
  bool ownRoad = true,
  bool ownCity = true,
  AonwArmySupply? supply,
  AonwArmySupplyRecovery? recovery,
}) {
  final scene = testMapScene();
  final player = scene.player;
  final visible = [
    if (visibleEndpoints) center,
    if (visibleEndpoints) (col: 0, row: 0),
    if (visibleEnemy) enemyTile,
    if (visibleRoad) (col: 1, row: 0),
  ];
  final recipient = PlayerMapView(
    actorPlayerId: player.actorPlayerId,
    stamp: player.stamp,
    turnMode: player.turnMode,
    participants: player.participants,
    fog: MapFogView(
      enabled: true,
      discoveredHexes: [...visible, ...discovered],
      visibleHexes: visible,
    ),
    economy: player.economy,
    research: player.research,
    victory: player.victory,
    turnView: player.turnView,
    diplomacy: player.diplomacy,
    units: [
      testVisibleUnit(
        needsArmySupply: supply?.status == AonwArmySupplyStatus.cut,
      ),
      if (friendlyOccupant)
        testVisibleUnit(id: 'friendly', coordinate: (col: 1, row: 0)),
      if (includeEnemy)
        testVisibleUnit(
          id: 'enemy',
          ownerPlayerId: 'other',
          coordinate: enemyTile,
        ),
    ],
    cities: [
      testCityView(
        center: center,
        ownerPlayerId: ownCity ? player.actorPlayerId : 'other',
        owned: ownCity,
      ),
    ],
    roads: [
      RoadView(
        coordinate: (col: 1, row: 0),
        condition: TransportConditionView.operational,
        network: ownRoad ? RoadNetworkStatusView.isolated : null,
      ),
    ],
  );
  final wire = _wire(
    supply: supply ?? _citySupply(source: _center),
    supplyMap: AonwArmySupplyMap(
      city: city,
      road: road,
      path: path,
      blockades: blockades,
      threatened: threatened,
      disconnectedRoads: disconnectedRoads,
      pathBlockades: pathBlockades,
      cutUnitIds: cutUnitIds,
      recovery: recovery,
    ),
  );
  return const UnitActionOptionsViewMapper()
      .options(
        wire,
        unitId: 'preview-commander',
        expectedPlayer: recipient,
        map: scene.map,
      )
      .supplyMap!;
}

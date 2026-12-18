part of 'player_map_view_mapper_test.dart';

void registerCityProjectionCases(PlayerMapViewMapper mapper) {
  test('city base health follows the session ruleset for either owner', () {
    final foreign = AonwPlayerCityView(
      id: 'foreign',
      ownerPlayerId: 'player-2',
      name: 'Port',
      center: const AonwCoordinate(col: 1, row: 0),
      visibleControlledHexes: const [AonwCoordinate(col: 1, row: 0)],
      hitPoints: 12,
      ownedDetails: null,
    );
    for (final (hash, base) in [(_standardRulesetHash, 16), ('d' * 64, null)]) {
      final player = mapper.fromWire(
        _snapshot(const [], rulesetHash: hash, cities: [_city(), foreign]),
        map: testMapScene().map,
        actorPlayerId: 'player-1',
      );
      expect(player.cities.map((city) => city.baseHitPoints), [base, base]);
      expect(player.cities.map((city) => city.hitPoints), [10, 12]);
      expect(player.cities.last.ownedDetails, isNull);
    }
  });

  AonwPlayerCityView city(
    String id,
    int col,
    int? order, {
    String? founder,
    String owner = 'player-1',
  }) => AonwPlayerCityView(
    id: id,
    name: id,
    center: AonwCoordinate(col: col, row: 0),
    visibleControlledHexes: [AonwCoordinate(col: col, row: 0)],
    ownerPlayerId: owner,
    hitPoints: 8,
    ownedDetails: null,
    origin: order == null
        ? null
        : AonwCityOrigin(foundingOwnerPlayerId: founder, knownOrder: order),
  );
  List<CityView> mapCities(List<AonwPlayerCityView> cities) => mapper
      .fromWire(
        _snapshot(const [], rulesetHash: _standardRulesetHash, cities: cities),
        map: testMapScene().map,
        actorPlayerId: 'player-1',
      )
      .cities;

  test(
    'the original capital survives capture and sorts after its successor by ID',
    () {
      final cities = mapCities([
        city('a', 0, 2, founder: 'player-1'),
        city('b', 1, 1, founder: 'player-2', owner: 'player-2'),
        city('z', 2, 0, founder: 'player-1', owner: 'player-2'),
      ]);
      expect(cities.map((c) => c.id), ['a', 'b', 'z']);
      expect(cities.map((c) => c.isCapital), [false, true, true]);
      expect(cities.last.ownerPlayerId, 'player-2');
      expect(cities.last.ownedDetails, isNull);
      expect(cities.last.hitPoints, 8);
      expect(cities.last.baseHitPoints, 16);
    },
  );

  test(
    'the earliest known survivor takes the star, with owner fallback only when ordered',
    () {
      expect(
        mapCities([city('a', 0, 1), city('b', 1, 0)]).map((c) => c.isCapital),
        [false, true],
      );
      expect(mapCities([city('a', 0, 0)]).single.isCapital, isTrue);
      expect(mapCities([city('a', 0, null)]).single.isCapital, isFalse);
    },
  );

  test(
    'rejects partial, duplicate, non-contiguous and unknown origin evidence',
    () {
      for (final invalid in [
        city('b', 1, null),
        city('b', 1, 0),
        city('b', 1, 2),
        city('b', 1, 1, founder: 'other'),
      ]) {
        expect(
          () => mapCities([city('a', 0, 0), invalid]),
          throwsFormatException,
        );
      }
    },
  );
}

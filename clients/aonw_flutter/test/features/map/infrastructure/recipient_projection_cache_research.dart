part of 'recipient_projection_cache_test.dart';

void _registerResearchAppearanceTests() {
  const participants = [
    AonwPlayerParticipantView(
      id: 'player-1',
      name: 'Player One',
      colorValue: 0xff000000,
      country: AonwPlayerCountry.poland,
      kind: AonwPlayerKind.human,
    ),
    AonwPlayerParticipantView(
      id: 'player-2',
      name: 'Player Two',
      colorValue: 0xffffffff,
      country: AonwPlayerCountry.germany,
      kind: AonwPlayerKind.human,
    ),
  ];

  AonwPlayerViewSnapshot snapshot({
    int revision = 0,
    bool owner = true,
    AonwPlayerResearchView? research,
  }) => _snapshot(
    revision: revision,
    participants: participants,
    research: research,
    units: const [],
    cities: [
      AonwPlayerCityView(
        id: 'capital',
        ownerPlayerId: 'player-1',
        name: 'Capital',
        center: const AonwCoordinate(col: 0, row: 0),
        visibleControlledHexes: const [AonwCoordinate(col: 1, row: 0)],
        ownedDetails: owner
            ? const AonwOwnedCityDetails(
                population: 2,
                workedHexes: [],
                preferredExpansionHex: null,
              )
            : null,
      ),
    ],
    fieldImprovements: [
      AonwFieldImprovementView(
        coordinate: const AonwCoordinate(col: 1, row: 0),
        improvement: AonwFieldImprovementKind.mine,
        ownedByRecipient: owner,
      ),
    ],
  );

  (CityArchitectureView?, int) appearance(
    AonwPlayerViewSnapshot wire, {
    String actor = 'player-1',
  }) {
    final player = const PlayerMapViewMapper().fromWire(
      wire,
      map: testMapScene().map,
      actorPlayerId: actor,
    );
    return (
      player.cities.single.ownedDetails?.architecture,
      player.fieldImprovements.single.eraColumn,
    );
  }

  test(
    'a research-only patch refreshes art like a full recipient snapshot',
    () {
      final initial = snapshot();
      final cache = _cache(initial);
      final research = _research();
      final full = snapshot(revision: 1, research: research);
      final after = cache.apply(
        _command(
          stamp: full.stamp,
          patch: _patch(
            fromRevision: 0,
            toRevision: 1,
            turn: 1,
            research: research,
          ),
        ),
      );

      expect(appearance(initial), (CityArchitectureView.growthCivic, 0));
      expect(appearance(after), (CityArchitectureView.industryModern, 1));
      expect(appearance(after), appearance(full));
      expect(after.cities.single, same(initial.cities.single));
      expect(
        after.fieldImprovements.single,
        same(initial.fieldImprovements.single),
      );
    },
  );

  test('a second recipient sees neutral foreign art at the same revision', () {
    final owned = snapshot(research: _research());
    final public = snapshot(owner: false, research: _research());
    expect(appearance(owned), (CityArchitectureView.industryModern, 1));
    expect(appearance(public, actor: 'player-2'), (null, 0));
    expect(() => appearance(owned, actor: 'player-2'), throwsFormatException);
    expect(appearance(owned), (CityArchitectureView.industryModern, 1));
  });
}

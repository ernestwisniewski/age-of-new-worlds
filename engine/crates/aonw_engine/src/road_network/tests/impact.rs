use super::*;
use crate::RoadImpact;

const WAR: DiplomaticRelationStatus = DiplomaticRelationStatus::War;
const FRONT: HexCoord = HexCoord::new(3, 1);
const REMOTE: HexCoord = HexCoord::new(4, 1);

fn garrison(id: &str, position: HexCoord, kind: UnitKind) -> Unit {
    Unit::builder(
        UnitId::new(id).unwrap(),
        owner(),
        kind,
        id,
        position,
        MovementUnits::ZERO,
    )
    .build()
    .unwrap()
}

fn preview(builder: GameStateBuilder) -> RoadImpact {
    let state = builder.try_build().unwrap();
    let digest = GameEngine::state_digest(&state);
    let map = terrain(&[]);
    let id = actor();
    let owner = state.unit(&id).unwrap().owner_player_id();
    let context = EngineContext::canonical(owner, &map, RulesetDefinition::standard());
    let query = UnitActionOptionsQuery::new(state.revision().get(), &id);
    let options = GameEngine::unit_action_options(&state, context, query).unwrap();
    assert_eq!(
        GameEngine::unit_action_options(&state, context, query.without_supply_map())
            .unwrap()
            .road_impact,
        options.road_impact
    );
    assert_eq!(GameEngine::state_digest(&state), digest);
    options.road_impact.unwrap()
}

fn sight(visible: &[HexCoord], home_sight: &[HexCoord]) -> FogOfWarState {
    FogOfWarState::try_new([
        PlayerFogState::new(owner(), [], home_sight.iter().copied()),
        PlayerFogState::new(visitor(), [BYPASS, EAST], visible.iter().copied()),
    ])
    .unwrap()
}

#[test]
fn potential_pillage_assumes_the_raider_leaves_and_preserves_visible_alternatives() {
    let front = || {
        diplomatic_world(
            [
                soldier(),
                garrison("east", EAST, UnitKind::Warrior),
                garrison("west", WEST, UnitKind::Tank),
                garrison("civilian", BYPASS, UnitKind::Worker),
                garrison("ship", FRONT, UnitKind::Warship),
            ],
            WAR,
        )
    };
    assert_eq!(
        preview(front()),
        RoadImpact {
            cities: 2,
            units: 2
        }
    );
    assert_eq!(
        preview(front().with_transport_network(roads(&[LINK, BYPASS]))),
        RoadImpact::default()
    );
    // A second friendly combat unit keeps blocking the alternative.
    let blocker = Unit::builder(
        UnitId::new("other").unwrap(),
        visitor(),
        UnitKind::Warrior,
        "Other",
        BYPASS,
        MovementUnits::ZERO,
    )
    .build()
    .unwrap();
    let front =
        diplomatic_world([soldier(), blocker], WAR).with_transport_network(roads(&[LINK, BYPASS]));
    assert_eq!(
        preview(front),
        RoadImpact {
            cities: 2,
            units: 0
        }
    );
}

#[test]
fn potential_connections_separate_opponents_and_ignore_private_road_builders() {
    let third = PlayerId::new("third").unwrap();
    let front = || world_with_opponents([soldier()], &[owner(), third.clone()], WAR);
    let other = City::builder(CityId::new("other").unwrap(), third.clone(), "Other", EAST)
        .build()
        .unwrap();
    assert_eq!(
        preview(front().with_cities([city("west", WEST), other])),
        RoadImpact::default()
    );
    for (builder, cities) in [(owner(), 0), (third.clone(), 0), (visitor(), 2)] {
        let link = TransportSegment::road(LINK, TransportCondition::Operational, owner(), None);
        let bypass = TransportSegment::road(BYPASS, TransportCondition::Operational, builder, None);
        let roads = TransportNetwork::try_new([link, bypass]).unwrap();
        assert_eq!(
            preview(front().with_transport_network(roads)),
            RoadImpact { cities, units: 0 }
        );
    }
}

#[test]
fn enemy_fog_hidden_bypass_and_hidden_forces_never_change_the_estimate() {
    let visible = [WEST, LINK];
    let guard = || garrison("guard", WEST, UnitKind::Warrior);
    let expected = RoadImpact {
        cities: 0,
        units: 1,
    };
    for home_sight in [&[][..], &[WEST, LINK, EAST, BYPASS][..]] {
        let state = diplomatic_world([soldier(), guard()], WAR)
            .with_cities([city("west", WEST)])
            .with_fog_of_war(sight(&visible, home_sight));
        assert_eq!(preview(state), expected);
        let hidden = garrison("second", EAST, UnitKind::Warrior);
        let state = diplomatic_world([soldier(), guard(), hidden], WAR)
            .with_transport_network(roads(&[LINK, BYPASS]))
            .with_fog_of_war(sight(&visible, home_sight));
        assert_eq!(preview(state), expected);
    }
    let blind =
        diplomatic_world([soldier(), guard()], WAR).with_fog_of_war(sight(&[LINK], &visible));
    assert_eq!(preview(blind), RoadImpact::default());
}

#[test]
fn supply_estimate_requires_a_visible_city_anchor_and_accounts_for_direct_delivery() {
    let front = |hexes: &[HexCoord]| {
        diplomatic_world(
            [
                soldier(),
                garrison("reserve", EAST, UnitKind::Warrior),
                garrison("outpost", REMOTE, UnitKind::Warrior),
            ],
            WAR,
        )
        .with_cities([city("west", WEST)])
        .with_transport_network(roads(hexes))
    };
    let supply_line = [LINK, EAST, FRONT];
    assert_eq!(
        preview(front(&supply_line)),
        RoadImpact {
            cities: 0,
            units: 2
        }
    );
    // The reserve remains within direct delivery range via another gate.
    let with_gate = [LINK, EAST, FRONT, HexCoord::new(0, 0)];
    assert_eq!(
        preview(front(&with_gate)),
        RoadImpact {
            cities: 0,
            units: 1
        }
    );
    let obscured = front(&supply_line).with_fog_of_war(sight(&[LINK, EAST, FRONT, REMOTE], &[]));
    assert_eq!(preview(obscured), RoadImpact::default());
}

#[test]
fn repair_counts_only_new_deliveries_and_respects_remaining_blockades_and_territory() {
    let guard = || garrison("guard", WEST, UnitKind::Warrior);
    let site = TransportSegment::road(LINK, TransportCondition::Pillaged, owner(), None);
    let detour = TransportSegment::road(BYPASS, TransportCondition::Operational, owner(), None);
    let roads = TransportNetwork::try_new([site, detour]).unwrap();
    let free = diplomatic_world([worker(), guard()], WAR).with_transport_network(roads.clone());
    assert_eq!(preview(free), RoadImpact::default());
    let blocker = Unit::builder(
        UnitId::new("enemy").unwrap(),
        visitor(),
        UnitKind::Warrior,
        "Enemy",
        BYPASS,
        MovementUnits::ZERO,
    )
    .build()
    .unwrap();
    let cut = diplomatic_world([worker(), guard(), blocker], WAR).with_transport_network(roads);
    assert_eq!(
        preview(cut),
        RoadImpact {
            cities: 2,
            units: 1
        }
    );
    let [west, east] = home_cities();
    let occupied = City::builder(
        CityId::new("other").unwrap(),
        visitor(),
        "Other",
        HexCoord::new(1, 2),
    )
    .with_controlled_hexes([LINK])
    .build()
    .unwrap();
    let captured = diplomatic_world([worker(), guard()], WAR)
        .with_cities([west, east, occupied])
        .with_infrastructure(infrastructure(TransportCondition::Pillaged));
    assert_eq!(preview(captured), RoadImpact::default());
}

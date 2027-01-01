use std::collections::BTreeMap;

use aonw_content::RulesetDefinition;
use aonw_domain::{
    City, CityId, DiplomacyState, DiplomaticRelation, DiplomaticRelationStatus, FogOfWarState,
    GameMode, GameState, GameStateBuilder, HexCoord, HexGridBounds, MatchIdentity, MatchLifecycle,
    MatchRules, MovementUnits, Participant, PlayerCountry, PlayerFogState, PlayerId, PlayerKind,
    PlayerPair, PlayerTurnState, StateRevision, TransportCondition, TransportNetwork,
    TransportSegment, TurnLifecycle, Unit, UnitId, UnitKind, UnitOccupancyPolicy,
};

use super::{RoadNetwork, RoadStatus};

const WEST: HexCoord = HexCoord::new(0, 1);
const LINK: HexCoord = HexCoord::new(1, 1);
const EAST: HexCoord = HexCoord::new(2, 1);
const BYPASS: HexCoord = HexCoord::new(1, 0);

fn owner() -> PlayerId {
    PlayerId::new("owner").unwrap()
}

fn visitor() -> PlayerId {
    PlayerId::new("visitor").unwrap()
}

fn city(name: &str, center: HexCoord) -> City {
    City::builder(CityId::new(name).unwrap(), owner(), name, center)
        .build()
        .unwrap()
}

fn home_cities() -> [City; 2] {
    [city("west", WEST), city("east", EAST)]
}

fn roads(hexes: &[HexCoord]) -> TransportNetwork {
    TransportNetwork::try_new(
        hexes.iter().map(|&hex| {
            TransportSegment::road(hex, TransportCondition::Operational, owner(), None)
        }),
    )
    .unwrap()
}

fn world(units: impl IntoIterator<Item = Unit>) -> GameStateBuilder {
    GameState::builder(
        StateRevision::INITIAL,
        1,
        HexGridBounds::new(7, 5).unwrap(),
        UnitOccupancyPolicy::Exclusive,
        units,
    )
    .with_cities(home_cities())
    .with_transport_network(roads(&[LINK]))
}

fn network(builder: GameStateBuilder) -> RoadNetwork {
    let state = builder.try_build().unwrap();
    RoadNetwork::for_player(&state, &owner(), RulesetDefinition::standard())
}

#[test]
fn branches_cycles_and_city_junctions_pay_only_once_per_connected_city() {
    let to_third = HexCoord::new(3, 1);
    let branch = HexCoord::new(3, 2);
    let remote = HexCoord::new(6, 3);
    let [west, east] = home_cities();
    let cities = [
        west,
        east,
        city("third", HexCoord::new(4, 1)),
        city("remote", HexCoord::new(6, 4)),
    ];
    let connected = [BYPASS, LINK, to_third, branch];
    let actual = network(
        world([])
            .with_cities(cities.clone())
            .with_transport_network(roads(&[remote, branch, to_third, LINK, BYPASS])),
    );
    assert_eq!(actual.connected_count(), 3);
    for c in &cities[..3] {
        assert!(actual.connected(c.id()));
    }
    for hex in connected {
        assert_eq!(actual.status(hex), Some(RoadStatus::Connected));
    }
    assert!(!actual.connected(cities[3].id()));
    assert_eq!(actual.status(remote), Some(RoadStatus::Isolated));
}

#[test]
fn no_free_city_edge_or_foreign_or_pillaged_connection() {
    let adjacent = [city("west", WEST), city("neighbor", HexCoord::new(0, 0))];
    let short = network(world([]).with_cities(adjacent));
    assert_eq!(short.connected_count(), 0);
    assert_eq!(short.status(LINK), Some(RoadStatus::Isolated));
    for (builder, condition) in [
        (visitor(), TransportCondition::Operational),
        (owner(), TransportCondition::Pillaged),
    ] {
        let road = TransportSegment::road(LINK, condition, builder, None);
        let invalid =
            network(world([]).with_transport_network(TransportNetwork::try_new([road]).unwrap()));
        assert_eq!(invalid, RoadNetwork::default());
    }
}

fn fog(visible: &[HexCoord]) -> FogOfWarState {
    FogOfWarState::try_new([
        PlayerFogState::new(owner(), [LINK], visible.iter().copied()),
        PlayerFogState::new(visitor(), [], []),
    ])
    .unwrap()
}

#[test]
fn foreign_control_must_be_disclosed_before_it_can_interrupt_a_link() {
    let center = HexCoord::new(1, 2);
    let other = City::builder(CityId::new("foreign").unwrap(), visitor(), "Other", center)
        .with_controlled_hexes([LINK])
        .build()
        .unwrap();
    let [west, east] = home_cities();
    let state = || world([]).with_cities([west.clone(), east.clone(), other.clone()]);
    let hidden_center = network(state().with_fog_of_war(fog(&[LINK])));
    let hidden_hex = network(state().with_fog_of_war(fog(&[center])));
    let neutral = network(world([]));
    assert_eq!(neutral, hidden_center);
    assert_eq!(neutral, hidden_hex);
    let disclosed = network(state().with_fog_of_war(fog(&[LINK, center])));
    assert_eq!(disclosed.connected_count(), 0);
    assert_eq!(disclosed.status(LINK), Some(RoadStatus::Isolated));
}

fn occupation(kind: UnitKind, status: DiplomaticRelationStatus) -> GameStateBuilder {
    let unit = Unit::builder(
        UnitId::new("visitor-unit").unwrap(),
        visitor(),
        kind,
        "Visitor",
        LINK,
        MovementUnits::new(0),
    )
    .build()
    .unwrap();
    diplomatic_world([unit], status)
}

fn diplomatic_world(
    units: impl IntoIterator<Item = Unit>,
    status: DiplomaticRelationStatus,
) -> GameStateBuilder {
    world_with_opponents(units, &[owner()], status)
}

fn world_with_opponents(
    units: impl IntoIterator<Item = Unit>,
    opponents: &[PlayerId],
    status: DiplomaticRelationStatus,
) -> GameStateBuilder {
    let players: Vec<_> = opponents.iter().cloned().chain([visitor()]).collect();
    let participants = players.iter().cloned().map(|id| {
        Participant::try_new(
            id,
            "Player",
            0xff00_0000,
            PlayerCountry::Poland,
            PlayerKind::Human,
            None,
        )
        .unwrap()
    });
    let identity =
        MatchIdentity::try_new(MatchRules::default(), participants, GameMode::Multiplayer).unwrap();
    let turn = TurnLifecycle::try_new(
        &identity,
        players
            .iter()
            .cloned()
            .map(|id| (id, PlayerTurnState::Active))
            .collect(),
        players,
        [],
        BTreeMap::new(),
        [],
        [],
        None,
    )
    .unwrap();
    let pairs = opponents
        .iter()
        .map(|id| PlayerPair::new(id.clone(), visitor()).unwrap());
    let relations = pairs
        .clone()
        .map(|pair| DiplomaticRelation::try_new(pair, status, 0, None, None, None).unwrap());
    let diplomacy = DiplomacyState::try_new(&identity, pairs, relations, [], [], [], []).unwrap();
    world(units)
        .with_match_lifecycle(MatchLifecycle::new(identity, turn))
        .with_diplomacy(diplomacy)
}

#[test]
fn blockade_requires_current_sight_war_and_a_land_combat_unit() {
    let unaffected = network(world([]));
    for (kind, status) in [
        (UnitKind::Warrior, DiplomaticRelationStatus::Hostile),
        (UnitKind::Settler, DiplomaticRelationStatus::War),
        (UnitKind::Worker, DiplomaticRelationStatus::War),
        (UnitKind::Warship, DiplomaticRelationStatus::War),
        (UnitKind::ReconPlane, DiplomaticRelationStatus::War),
    ] {
        assert_eq!(network(occupation(kind, status)), unaffected);
    }
    let enemy = || occupation(UnitKind::Warrior, DiplomaticRelationStatus::War);
    assert_eq!(network(enemy().with_fog_of_war(fog(&[]))), unaffected);
    let cut = network(enemy());
    assert_eq!(cut.status(LINK), Some(RoadStatus::Blockaded));
    assert_eq!(cut.connected_count(), 0);
    let detour = network(enemy().with_transport_network(roads(&[BYPASS, LINK])));
    assert_eq!(detour.status(LINK), Some(RoadStatus::Blockaded));
    assert_eq!(detour.status(BYPASS), Some(RoadStatus::Connected));
    assert_eq!(detour.connected_count(), 2);
}

mod army_supply;
mod warfare;

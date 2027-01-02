use std::collections::BTreeMap;

use aonw_content::{GridLayout, MapDefinition, RulesetDefinition, TerrainType, TileDefinition};
use aonw_domain::{
    City, CityId, DiplomacyState, DiplomaticRelation, DiplomaticRelationStatus, FogOfWarState,
    GameMode, GameState, GameStateBuilder, HexCoord, MatchIdentity, MatchLifecycle, MatchRules,
    MovementUnits, Participant, PlayerCountry, PlayerFogState, PlayerId, PlayerKind, PlayerPair,
    PlayerTurnState, StateRevision, TransportCondition, TransportNetwork, TransportSegment,
    TurnLifecycle, Unit, UnitId, UnitKind, UnitOccupancyPolicy,
};

use super::{RoadPlan, road_plans, threatened, threatened_after_move};
use crate::{EngineContext, road_network::RoadNetwork};

const WEST: HexCoord = HexCoord::new(0, 1);
const LINK: HexCoord = HexCoord::new(1, 1);
const GAP: HexCoord = HexCoord::new(2, 1);
const END: HexCoord = HexCoord::new(3, 1);
const EAST: HexCoord = HexCoord::new(4, 1);

fn owner() -> PlayerId {
    PlayerId::new("owner").unwrap()
}
fn other() -> PlayerId {
    PlayerId::new("other").unwrap()
}

fn map(blocked: &[HexCoord]) -> MapDefinition {
    let tiles = (0..5)
        .flat_map(|x| (0..3).map(move |y| HexCoord::new(x, y)))
        .map(|hex| {
            let terrain = if blocked.contains(&hex) {
                TerrainType::Mountain
            } else {
                TerrainType::Plains
            };
            TileDefinition::try_new_for_simulation(hex, vec![terrain], vec![], 0).unwrap()
        })
        .collect();
    MapDefinition::try_new("road_plan", GridLayout::OddQFlatTop, 5, 3, tiles, vec![]).unwrap()
}

fn city(name: &str, center: HexCoord) -> City {
    City::builder(CityId::new(name).unwrap(), owner(), name, center)
        .build()
        .unwrap()
}

fn roads(hexes: &[HexCoord]) -> TransportNetwork {
    TransportNetwork::try_new(
        hexes.iter().map(|&hex| {
            TransportSegment::road(hex, TransportCondition::Operational, owner(), None)
        }),
    )
    .unwrap()
}

fn worker(position: HexCoord, movements: u32) -> Unit {
    Unit::builder(
        UnitId::new("worker").unwrap(),
        owner(),
        UnitKind::Worker,
        "Worker",
        position,
        MovementUnits::new(movements),
    )
    .build()
    .unwrap()
}

fn world(map: &MapDefinition, units: impl IntoIterator<Item = Unit>) -> GameStateBuilder {
    GameState::builder(
        StateRevision::INITIAL,
        1,
        map.bounds(),
        UnitOccupancyPolicy::Exclusive,
        units,
    )
    .with_cities([city("a", WEST), city("b", EAST)])
}

fn plans(state: &GameState, map: &MapDefinition) -> Vec<RoadPlan> {
    let unit = state.unit(&UnitId::new("worker").unwrap()).unwrap();
    let context =
        EngineContext::canonical(unit.owner_player_id(), map, RulesetDefinition::standard());
    road_plans(state, context, unit)
}

fn duration(state: &GameState) -> u32 {
    let rules = state.match_lifecycle().identity().match_rules();
    RulesetDefinition::standard()
        .worker()
        .road_build_turns(rules.game_length().pace_profile())
}

#[test]
fn single_gap_joins_three_components_and_existing_suffix_costs_no_extra_turn() {
    let map = map(&[]);
    let example = |hexes: &[HexCoord]| {
        world(&map, [worker(LINK, 6)])
            .with_cities([
                city("a", WEST),
                city("b", EAST),
                city("c", HexCoord::new(2, 0)),
            ])
            .with_transport_network(roads(hexes))
            .try_build()
            .unwrap()
    };
    let before = example(&[LINK, END]);
    let after = example(&[LINK, GAP, END]);
    let options = plans(&before, &map);
    let plan = options
        .iter()
        .find(|p| p.destination.as_str() == "b")
        .unwrap();
    assert_eq!(&*plan.path, [LINK, GAP, END]);
    assert_eq!(&*plan.build_hexes, [GAP]);
    assert_eq!(plan.turns, duration(&before));
    let network =
        |state: &GameState| RoadNetwork::for_player(state, &owner(), RulesetDefinition::standard());
    assert_eq!(network(&before).connected_count(), 0);
    assert_eq!(network(&after).connected_count(), 3);
    assert_eq!((plan.gold, plan.supply), (3, 3));
    assert!(plans(&after, &map).is_empty());
}

#[test]
fn already_linked_cities_do_not_collect_another_connection_bonus() {
    let map = map(&[]);
    let state = world(&map, [worker(LINK, 6)])
        .with_cities([
            city("a", WEST),
            city("b", EAST),
            city("c", HexCoord::new(1, 2)),
        ])
        .with_transport_network(roads(&[LINK, END]))
        .try_build()
        .unwrap();
    let options = plans(&state, &map);
    assert_eq!(options.len(), 1);
    assert_eq!((options[0].gold, options[0].supply), (1, 1));
}

#[test]
fn city_departure_charges_one_wait_for_exhausting_entry_and_respects_blockers() {
    let map = map(&[HexCoord::new(2, 0)]);
    let scenario = |movements| {
        world(&map, [worker(WEST, movements)])
            .with_cities([city("a", WEST), city("b", GAP)])
            .try_build()
            .unwrap()
    };
    let ready = scenario(6);
    let first = &plans(&ready, &map)[0];
    assert_eq!(first.turns, duration(&ready));
    assert_eq!(plans(&scenario(1), &map)[0].turns, first.turns + 1);
    assert!(plans(&scenario(0), &map).is_empty());
    assert_eq!(plans(&ready, &map), plans(&ready, &map));
    let blocked = world(&map, [worker(WEST, 6), visitor(LINK)])
        .try_build()
        .unwrap();
    let detour = plans(&blocked, &map);
    assert!(!detour[0].path.contains(&LINK));
    assert!(!detour[0].path.contains(&HexCoord::new(2, 0)));
    let unanchored = world(&map, [worker(GAP, 6)]).try_build().unwrap();
    assert!(plans(&unanchored, &map).is_empty());
}

fn visitor(hex: HexCoord) -> Unit {
    Unit::builder(
        UnitId::new("visitor").unwrap(),
        other(),
        UnitKind::Warrior,
        "Visitor",
        hex,
        MovementUnits::ZERO,
    )
    .build()
    .unwrap()
}

fn fog(visible: &[HexCoord], discovered: &[HexCoord]) -> FogOfWarState {
    FogOfWarState::try_new([
        PlayerFogState::new(owner(), discovered.iter().copied(), visible.iter().copied()),
        PlayerFogState::new(other(), [], []),
    ])
    .unwrap()
}

#[test]
fn no_hidden_shortcuts_or_disclosure_of_enemy_units_and_roads() {
    let map = map(&[]);
    let scenario = |reveal_gap: bool, occupied: bool| {
        let mut units = vec![worker(WEST, 6)];
        let mut roads = TransportNetwork::default();
        if occupied {
            units.push(visitor(GAP));
            roads = TransportNetwork::try_new([TransportSegment::road(
                GAP,
                TransportCondition::Operational,
                other(),
                None,
            )])
            .unwrap();
        }
        let known = if reveal_gap { vec![GAP] } else { Vec::new() };
        world(&map, units)
            .with_transport_network(roads)
            .with_fog_of_war(fog(&[WEST, LINK, END, EAST], &known))
            .try_build()
            .unwrap()
    };
    assert!(plans(&scenario(false, false), &map).is_empty());
    let known = plans(&scenario(true, false), &map);
    assert_eq!(&*known[0].build_hexes, [LINK, GAP, END]);
    assert_eq!(plans(&scenario(true, true), &map), known);
}

fn at_war(builder: GameStateBuilder) -> GameStateBuilder {
    let participants = [owner(), other()].map(|id| {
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
        BTreeMap::from([
            (owner(), PlayerTurnState::Active),
            (other(), PlayerTurnState::Active),
        ]),
        [owner(), other()],
        [],
        BTreeMap::new(),
        [],
        [],
        None,
    )
    .unwrap();
    let pair = PlayerPair::new(owner(), other()).unwrap();
    let war = DiplomaticRelation::try_new(
        pair.clone(),
        DiplomaticRelationStatus::War,
        0,
        None,
        None,
        None,
    )
    .unwrap();
    let diplomacy = DiplomacyState::try_new(&identity, [pair], [war], [], [], [], []).unwrap();
    builder
        .with_match_lifecycle(MatchLifecycle::new(identity, turn))
        .with_diplomacy(diplomacy)
}

#[test]
fn a_visible_warrior_at_war_threatens_the_worker_even_after_spending_movement() {
    let map = map(&[]);
    let origin = HexCoord::new(1, 0);
    let state = at_war(world(&map, [worker(WEST, 6), visitor(origin)]))
        .try_build()
        .unwrap();
    let actor = owner();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let unit = state.unit(&UnitId::new("worker").unwrap()).unwrap();
    assert!(threatened(&state, context, unit, &[EAST, WEST]));
    assert!(!threatened_after_move(
        &state,
        context,
        unit,
        &[EAST, WEST],
        &fog(&[EAST, WEST], &[origin]),
    ));
    assert!(!threatened(&state, context, unit, &[EAST]));
    assert!(plans(&state, &map).is_empty());
}

#[test]
fn the_current_tile_can_be_the_only_missing_segment() {
    let map = map(&[]);
    let state = world(&map, [worker(LINK, 1)])
        .with_cities([city("a", WEST), city("b", GAP)])
        .try_build()
        .unwrap();
    let options = plans(&state, &map);
    assert_eq!(options.len(), 1);
    assert_eq!(&*options[0].path, [LINK]);
    assert_eq!(&*options[0].build_hexes, [LINK]);
    assert_eq!(options[0].turns, duration(&state));
    assert_eq!(options[0].gold, 2);
}

#[test]
fn overlapping_unfinished_segments_are_reserved_until_cancellation() {
    let map = map(&[HexCoord::new(2, 0)]);
    let site = HexCoord::new(2, 2);
    let second = Unit::builder(
        UnitId::new("second").unwrap(),
        owner(),
        UnitKind::Worker,
        "Second",
        site,
        MovementUnits::ZERO,
    )
    .build()
    .unwrap();
    let constructing = second.after_worker_job_started(aonw_domain::WorkerJob::RoadPlan {
        report_stop: false,
        target: site,
        destination: CityId::new("b").unwrap(),
        bypass: None,
        path: Box::new([site, GAP, END]),
        remaining_turns: 1,
        total_turns: 1,
    });
    let reserved = world(&map, [worker(WEST, 6), constructing])
        .try_build()
        .unwrap();
    assert!(plans(&reserved, &map).is_empty());
    let free = world(&map, [worker(WEST, 6), second]).try_build().unwrap();
    assert!(plans(&free, &map)[0].build_hexes.contains(&GAP));
}

#[path = "bypass_tests.rs"]
mod bypass_tests;

#[path = "repair_tests.rs"]
mod repair_tests;

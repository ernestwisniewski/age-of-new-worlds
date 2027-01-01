use super::*;
use crate::worker::road_planning::{bypass_plans, options};
use crate::{ArmySupplyResolver, ArmySupplyStatus};

const BLOCK: HexCoord = HexCoord::new(2, 0);
const BACK: HexCoord = HexCoord::new(2, 2);
const SPUR: [HexCoord; 3] = [HexCoord::new(1, 0), BLOCK, HexCoord::new(3, 0)];

fn warrior(id: &str, position: HexCoord) -> Unit {
    Unit::builder(
        UnitId::new(id).unwrap(),
        owner(),
        UnitKind::Warrior,
        id,
        position,
        MovementUnits::ZERO,
    )
    .build()
    .unwrap()
}

fn spur(map: &MapDefinition, worker: Unit) -> GameStateBuilder {
    at_war(world(map, [worker, visitor(BLOCK), warrior("guard", EAST)]))
        .with_cities([city("a", WEST)])
        .with_transport_network(roads(&SPUR))
}

fn bypasses(state: &GameState, map: &MapDefinition) -> Vec<RoadPlan> {
    let unit = state.unit(&UnitId::new("worker").unwrap()).unwrap();
    let context =
        EngineContext::canonical(unit.owner_player_id(), map, RulesetDefinition::standard());
    bypass_plans(state, context, unit)
}

fn delivery(state: &GameState, map: &MapDefinition) -> ArmySupplyStatus {
    let mut resolver = ArmySupplyResolver::new(state, map, RulesetDefinition::standard());
    let guard = state.unit(&UnitId::new("guard").unwrap()).unwrap();
    resolver.for_unit(guard).unwrap().status
}

#[test]
fn bypass_reconnects_a_single_city_spur_around_visible_attack_range() {
    let map = map(&[]);
    let state = spur(&map, worker(WEST, 6)).try_build().unwrap();
    let before = state.clone();
    let bypass = bypasses(&state, &map);
    assert_eq!(bypass.len(), 1);
    let plan = &bypass[0];
    assert_eq!(&*plan.path, [WEST, LINK, BACK, END]);
    assert_eq!(&*plan.build_hexes, [LINK, BACK, END]);
    assert_eq!(plan.bypass, Some(END));
    assert_eq!(plan.destination.as_str(), "a");
    assert_eq!(plan.turns, duration(&state) * 3);
    assert_eq!((plan.gold, plan.supply, plan.restored_units), (0, 0, 1));
    assert!(plans(&state, &map).is_empty());
    assert_eq!(bypasses(&state, &map), bypass);
    assert_eq!(state, before);

    let completed = [SPUR.as_slice(), &plan.build_hexes].concat();
    let after = spur(&map, worker(END, 6))
        .with_transport_network(roads(&completed))
        .try_build()
        .unwrap();
    assert_eq!(delivery(&state, &map), ArmySupplyStatus::Cut);
    assert_eq!(delivery(&after, &map), ArmySupplyStatus::Road);
    assert!(bypasses(&after, &map).is_empty());
}

#[test]
fn bypass_can_be_built_from_the_cut_end_and_counts_exhausting_first_steps() {
    let map = map(&[]);
    let reverse = spur(&map, worker(END, 6)).try_build().unwrap();
    let back = &bypasses(&reverse, &map)[0];
    assert_eq!(&*back.path, [END, BACK, LINK]);
    assert_eq!(back.bypass, Some(LINK));
    assert_eq!(back.restored_units, 1);
    let slow = spur(&map, worker(WEST, 1)).try_build().unwrap();
    assert_eq!(bypasses(&slow, &map)[0].turns, duration(&slow) * 3 + 1);
}

#[test]
fn bypass_reopens_a_blocked_gate_for_city_delivery_without_a_second_city() {
    let map = map(&[]);
    let site = HexCoord::new(0, 0);
    let scenario = |hexes: &[HexCoord]| {
        at_war(world(
            &map,
            [worker(site, 6), visitor(LINK), warrior("guard", WEST)],
        ))
        .with_cities([city("a", WEST)])
        .with_transport_network(roads(hexes))
        .try_build()
        .unwrap()
    };
    let before = scenario(&[LINK]);
    let plan = &bypasses(&before, &map)[0];
    assert_eq!(&*plan.path, [site]);
    assert_eq!(plan.restored_units, 1);
    assert_eq!(delivery(&before, &map), ArmySupplyStatus::Cut);
    assert_eq!(
        delivery(&scenario(&[LINK, site]), &map),
        ArmySupplyStatus::City
    );
}

#[test]
fn bypass_requires_a_visible_road_blockade_and_a_safe_visible_route() {
    let plain = map(&[]);
    let peace = world(&plain, [worker(WEST, 6), visitor(BLOCK)])
        .with_transport_network(roads(&SPUR))
        .try_build()
        .unwrap();
    assert!(bypasses(&peace, &plain).is_empty());
    let unrelated = spur(&plain, worker(WEST, 6))
        .with_transport_network(roads(&[BLOCK, SPUR[2]]))
        .try_build()
        .unwrap();
    assert!(bypasses(&unrelated, &plain).is_empty());
    let scenario = |visible: &[HexCoord]| {
        spur(&plain, worker(WEST, 6))
            .with_fog_of_war(fog(visible, &[BLOCK, BACK]))
            .try_build()
            .unwrap()
    };
    assert!(bypasses(&scenario(&[WEST, LINK, BACK, END, EAST]), &plain).is_empty());
    assert!(bypasses(&scenario(&[WEST, LINK, BLOCK, END, EAST]), &plain).is_empty());
    let unsafe_map = map(&[BACK]);
    let denied = spur(&unsafe_map, worker(WEST, 6)).try_build().unwrap();
    assert!(bypasses(&denied, &unsafe_map).is_empty());
}

#[test]
fn bypass_and_ordinary_plans_remain_distinct_when_repairing_an_intercity_link() {
    let map = map(&[]);
    let state = at_war(world(&map, [worker(WEST, 6), visitor(BLOCK)]))
        .with_transport_network(roads(&SPUR))
        .try_build()
        .unwrap();
    let ordinary = plans(&state, &map);
    assert!(
        ordinary
            .iter()
            .all(|plan| plan.bypass.is_none() && plan.restored_units == 0)
    );
    let bypass = bypasses(&state, &map);
    let plan = &bypass[0];
    assert_eq!(plan.bypass, Some(END));
    assert_eq!((plan.gold, plan.supply, plan.restored_units), (2, 2, 0));
    let actor = owner();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let unit = state.unit(&UnitId::new("worker").unwrap()).unwrap();
    assert_eq!(
        options(&state, context, unit).plans,
        [ordinary, bypass].concat()
    );
}

#[test]
fn bypass_never_competes_with_an_active_order_or_a_reserved_road_site() {
    let map = map(&[]);
    for unit in [
        worker(WEST, 0),
        worker(WEST, 6).after_worker_automation_started(),
    ] {
        let state = spur(&map, unit).try_build().unwrap();
        assert!(bypasses(&state, &map).is_empty());
    }
    let site = HexCoord::new(1, 2);
    let other = Unit::builder(
        UnitId::new("second").unwrap(),
        owner(),
        UnitKind::Worker,
        "Second",
        site,
        MovementUnits::ZERO,
    )
    .build()
    .unwrap()
    .after_worker_job_started(aonw_domain::WorkerJob::RoadPlan {
        report_stop: false,
        target: site,
        destination: CityId::new("a").unwrap(),
        bypass: Some(BACK),
        path: Box::new([site, BACK]),
        remaining_turns: 1,
        total_turns: 1,
    });
    let reserved = at_war(world(&map, [worker(WEST, 6), visitor(BLOCK), other]))
        .with_cities([city("a", WEST)])
        .with_transport_network(roads(&SPUR))
        .try_build()
        .unwrap();
    assert!(bypasses(&reserved, &map).is_empty());
}

#[test]
fn bypass_prioritizes_more_restored_units_over_faster_dispatch_only() {
    let map = map(&[]);
    let start = HexCoord::new(0, 2);
    let gate = HexCoord::new(1, 0);
    let state = at_war(world(
        &map,
        [
            worker(start, 6),
            visitor(gate),
            warrior("garrison", WEST),
            warrior("guard", EAST),
            warrior("outside", HexCoord::new(4, 0)),
        ],
    ))
    .with_cities([city("a", WEST)])
    .with_transport_network(roads(&[gate, GAP, END]))
    .try_build()
    .unwrap();
    let choices = bypasses(&state, &map);
    assert_eq!(choices.len(), 2);
    assert_eq!(
        (choices[0].bypass, choices[0].restored_units),
        (Some(BACK), 2)
    );
    assert_eq!(
        (choices[1].bypass, choices[1].restored_units),
        (Some(start), 1)
    );
    assert!(choices[0].turns > choices[1].turns);
}

#[path = "monitor_tests.rs"]
mod monitor_tests;

#[path = "stop_tests.rs"]
mod stop_tests;

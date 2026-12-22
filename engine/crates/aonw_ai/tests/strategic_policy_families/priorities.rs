//! A defender can cover the city or spend its attack on an exposed worker.

use super::*;
use aonw_ai::{AiProfile, PlannedCommand};

const CENTER: HexCoord = HexCoord::new(2, 1);
const WORKER: HexCoord = HexCoord::new(4, 1);
const THREAT: HexCoord = HexCoord::new(2, 2);

#[derive(Clone, Copy, Debug)]
enum Case {
    Exposed,
    FourHitPoints,
    RecruitDue,
    AttackBeforeRecruit,
    ShipDue,
    Occupied,
    Stationed,
    Distant,
    Hidden,
    NoFog,
    DirectThreat,
}

#[test]
fn the_guard_returns_to_the_critical_center_instead_of_killing_a_worker() {
    for case in [Case::Exposed, Case::AttackBeforeRecruit, Case::ShipDue] {
        let command = order(case);
        let PlannedCommand::MoveUnit(request) = command else {
            panic!("expected the guard to take the empty center, got {command:?} for {case:?}");
        };
        assert_eq!(request.unit_id.as_str(), "guard");
        assert_eq!(request.target, CENTER);
    }
}

#[test]
fn keep_the_worker_attack_when_the_center_does_not_need_this_guard() {
    for case in [
        Case::FourHitPoints,
        Case::RecruitDue,
        Case::Occupied,
        Case::Stationed,
        Case::Distant,
        Case::Hidden,
        Case::NoFog,
    ] {
        let command = order(case);
        let PlannedCommand::AttackHex(request) = command else {
            panic!("expected a worker attack for {case:?}, got {command:?}");
        };
        assert_eq!(request.attacker_unit_id.as_str(), "guard");
        assert_eq!(request.defender, WORKER, "{case:?}");
    }
}

#[test]
fn a_strike_against_the_besieger_still_takes_priority() {
    let PlannedCommand::AttackHex(request) = order(Case::DirectThreat) else {
        panic!("expected an attack against the besieger");
    };
    assert_eq!(request.defender, THREAT);
}

fn order(case: Case) -> PlannedCommand {
    let at = HexCoord::new;
    let mut world = World::new("ai-policy-priorities", 6, 3);
    if matches!(case, Case::ShipDue) {
        let tiles = world
            .map
            .tiles()
            .iter()
            .map(|tile| {
                let at = tile.coordinate();
                let terrain = match (at.col(), at.row()) {
                    (2, 0) => TerrainType::Coast,
                    (1, 0) => TerrainType::Ocean,
                    _ => return tile.clone(),
                };
                TileDefinition::try_new_for_simulation(at, vec![terrain], vec![], 0).expect("coast")
            })
            .collect();
        world.map = MapDefinition::try_new(
            "ai-policy-priorities",
            GridLayout::OddQFlatTop,
            6,
            3,
            tiles,
            vec![],
        )
        .expect("coastal map");
    }
    let guard = at(3, 1);
    let patrol = match case {
        Case::DirectThreat => THREAT,
        Case::Distant => at(0, 1),
        _ => at(1, 1),
    };
    let enemy = unit("patrol", &world.foreign, UnitKind::Warrior, patrol);
    let mut units = vec![
        unit("guard", &world.actor, UnitKind::Warrior, guard),
        unit("worker", &world.foreign, UnitKind::Worker, WORKER),
        if matches!(case, Case::DirectThreat) {
            enemy.after_health_recovery(Some(1))
        } else if matches!(case, Case::AttackBeforeRecruit) {
            enemy
        } else {
            enemy.after_turn_movement_reset(MovementUnits::ZERO)
        },
    ];
    if matches!(case, Case::Occupied) {
        units.push(
            unit("other", &world.actor, UnitKind::Warrior, CENTER)
                .after_turn_movement_reset(MovementUnits::ZERO),
        );
    }
    let home = if matches!(case, Case::Stationed) {
        guard
    } else {
        at(5, 2)
    };
    let cities = [
        producing_city("home", &world.actor, home),
        outpost(&world, case),
    ];
    let mut state = world.state(units, cities);
    if !matches!(case, Case::NoFog) {
        let hexes = (0..6).flat_map(|x| (0..3).map(move |y| at(x, y)));
        state = state.with_fog_of_war(actor_fog(
            &world,
            hexes.clone(),
            hexes.filter(|&h| !matches!(case, Case::Hidden) || h != patrol),
        ));
    }
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map,
            world.rules,
            state.try_build().expect("state"),
            world.actor,
        ))
        .expect("open");
    let plan = profiles::profiled_plan(&mut runtime, AiProfile::default());
    let command = plan.command().clone();
    assert!(plan.execute(&mut runtime).expect("execute").is_accepted());
    command
}

fn outpost(world: &World, case: Case) -> City {
    let production = world.rules.production();
    let kind = if matches!(case, Case::ShipDue) {
        UnitKind::ScoutShip
    } else {
        UnitKind::Worker
    };
    let base = production.unit(kind).expect("worker").base_cost();
    let cost = production
        .unit_cost(
            base,
            world.identity.match_rules().game_length().pace_profile(),
        )
        .expect("cost");
    let queue = CityProductionQueue::try_new(
        CityProductionTarget::Unit(kind),
        if matches!(
            case,
            Case::RecruitDue | Case::AttackBeforeRecruit | Case::ShipDue
        ) {
            cost - 1
        } else {
            1
        },
        StrategicResourceStockpile::default(),
    )
    .expect("queue");
    let hp = if matches!(case, Case::FourHitPoints) {
        4
    } else {
        3
    };
    city("outpost", &world.actor, CENTER)
        .try_with_production(Some(queue), 0)
        .expect("production")
        .after_combat(world.actor.clone(), Some(hp))
}

//! Protect older cities while a third settlement gets established.

use super::*;
use aonw_ai::{AiProfile, PlannedCommand};

#[derive(Debug)]
enum Case {
    HiddenPatrol,
    NoFog,
    Developed,
    MissingOrder,
    Captured,
    Newest,
    ClosePatrol,
    Both,
    Center,
    Ring,
}

#[test]
fn older_city_keeps_a_guard_only_under_visible_pressure_during_consolidation() {
    for (case, expected_mover) in [
        (Case::HiddenPatrol, Some("guard")),
        (Case::NoFog, Some("guard")),
        (Case::Developed, Some("guard")),
        (Case::MissingOrder, Some("guard")),
        (Case::Captured, Some("guard")),
        (Case::Newest, Some("guard")),
        (Case::ClosePatrol, Some("backup")),
        (Case::Both, Some("backup")),
        (Case::Center, None),
        (Case::Ring, None),
    ] {
        let mut runtime = session(&case);
        let plan = profiles::profiled_plan(&mut runtime, AiProfile::default());
        let mover = match plan.command() {
            PlannedCommand::EndTurn(_) => None,
            PlannedCommand::MoveUnit(request) => Some(request.unit_id.as_str()),
            other => panic!("case={case:?} got {other:?}"),
        };
        assert_eq!(mover, expected_mover, "{case:?}");
        assert!(plan.execute(&mut runtime).expect("execute").is_accepted());
    }
}

fn session(case: &Case) -> LocalRuntime {
    let at = HexCoord::new;
    let world = World::new("ai-policy-consolidation", 13, 4);
    let center = at(6, 1);
    let second = at(9, 1);
    let guard = if matches!(case, Case::Ring) {
        at(5, 1)
    } else {
        center
    };
    let mut units = vec![
        unit("guard", &world.actor, UnitKind::Warrior, guard),
        unit("patrol", &world.foreign, UnitKind::Warrior, at(9, 0)),
        unit("second", &world.foreign, UnitKind::Warrior, second),
    ];
    if matches!(case, Case::Both | Case::ClosePatrol) {
        units.push(unit("backup", &world.actor, UnitKind::Warrior, at(5, 1)));
    }
    if matches!(case, Case::ClosePatrol) {
        units.push(unit("close", &world.foreign, UnitKind::Warrior, at(8, 1)));
    }
    let founder = if matches!(case, Case::Captured) {
        &world.foreign
    } else {
        &world.actor
    };
    // Founding order includes foreign cities and differs from ID order.
    let mut cities = [
        settlement("home", &world, &world.actor, at(0, 0), true),
        city("foreign", &world.foreign, at(12, 3)),
        settlement("outpost", &world, &world.actor, center, false),
        settlement(
            "annex",
            &world,
            founder,
            at(3, 3),
            matches!(case, Case::Developed),
        ),
    ];
    if matches!(case, Case::Newest) {
        cities.swap(2, 3);
    }
    let order = cities.iter().map(|c| c.id().clone()).collect();
    let mut state = world
        .state(units, cities)
        .with_city_founding_order((!matches!(case, Case::MissingOrder)).then_some(order));
    if !matches!(case, Case::NoFog) {
        let hexes = (0..13).flat_map(|x| (0..4).map(move |y| at(x, y)));
        state = state.with_fog_of_war(actor_fog(
            &world,
            hexes.clone(),
            hexes.filter(|&h| !matches!(case, Case::HiddenPatrol) || h != second),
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
    runtime
}

fn settlement(id: &str, world: &World, founder: &PlayerId, at: HexCoord, developed: bool) -> City {
    let queue = CityProductionQueue::try_new(
        CityProductionTarget::Unit(UnitKind::Worker),
        0,
        StrategicResourceStockpile::default(),
    )
    .expect("queue");
    City::builder(CityId::new(id).expect("id"), world.actor.clone(), id, at)
        .with_founding_owner(Some(founder.clone()))
        .with_production(Some(queue), 0)
        .with_buildings(developed.then_some(CityBuildingType::Granary))
        .build()
        .expect("city")
}

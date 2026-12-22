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

#[derive(Debug)]
enum Alert {
    Shared,
    SeparatePatrol,
    OlderDamaged,
    Collection,
    NewestIntact,
    Occupied,
    Covered,
    OutOfReach,
    NoFog,
    Developed,
    MissingOrder,
}

#[test]
fn reserve_covers_the_breached_city_when_one_patrol_alerts_two_centers() {
    let mut runtime = shared_patrol(&Alert::Shared);
    let plan = profiles::profiled_plan(&mut runtime, AiProfile::default());
    let PlannedCommand::MoveUnit(request) = plan.command() else {
        panic!("expected a reinforcement")
    };
    assert_eq!(request.unit_id.as_str(), "reserve");
    assert_eq!(request.target, HexCoord::new(0, 1));
    assert!(plan.execute(&mut runtime).expect("reinforce").is_accepted());
}

#[test]
fn reserve_keeps_the_older_post_when_a_diversion_is_unnecessary_or_unsafe() {
    for alert in [
        Alert::SeparatePatrol,
        Alert::OlderDamaged,
        Alert::Collection,
        Alert::NewestIntact,
        Alert::Occupied,
        Alert::Covered,
        Alert::OutOfReach,
        Alert::NoFog,
        Alert::Developed,
        Alert::MissingOrder,
    ] {
        let mut runtime = shared_patrol(&alert);
        let plan = profiles::profiled_plan(&mut runtime, AiProfile::default());
        let PlannedCommand::MoveUnit(request) = plan.command() else {
            panic!("{alert:?} {:?}", plan.command())
        };
        assert_eq!(request.unit_id.as_str(), "reserve", "{alert:?}");
        assert_eq!(request.target, HexCoord::new(1, 3), "{alert:?}");
        assert!(plan.execute(&mut runtime).expect("cover").is_accepted());
    }
}

fn shared_patrol(alert: &Alert) -> LocalRuntime {
    let at = HexCoord::new;
    let mut world = World::new("ai-policy-reinforcements", 10, 6);
    if matches!(alert, Alert::Collection) {
        super::victory::enable_cultural_victory(&mut world, 1);
    }
    let actor = &world.actor;
    let mut reserve = unit("reserve", actor, UnitKind::Warrior, at(2, 3));
    if matches!(alert, Alert::OutOfReach) {
        reserve = reserve.after_turn_movement_reset(MovementUnits::new(MovementUnits::PER_POINT));
    }
    // A patrol that has just attacked no longer projects an immediate
    // threat. The same unit still triggers the alert radius of both cities.
    let mut units = vec![
        reserve,
        unit("patrol", &world.foreign, UnitKind::Warrior, at(1, 1))
            .after_turn_movement_reset(MovementUnits::ZERO),
    ];
    let extra = match alert {
        Alert::SeparatePatrol => Some(unit("second", &world.foreign, UnitKind::Warrior, at(1, 5))),
        Alert::Occupied => Some(unit("worker", actor, UnitKind::Worker, at(0, 1))),
        Alert::Covered => Some(unit("guard", actor, UnitKind::Warrior, at(0, 2))),
        _ => None,
    };
    if let Some(extra) = extra {
        units.push(extra.after_turn_movement_reset(MovementUnits::ZERO));
    }
    let cities = [
        settlement("home", &world, actor, at(8, 3), true),
        settlement("older", &world, actor, at(1, 3), false).after_combat(
            actor.clone(),
            matches!(alert, Alert::OlderDamaged).then_some(5),
        ),
        settlement(
            "outpost",
            &world,
            actor,
            at(0, 1),
            matches!(alert, Alert::Developed),
        )
        .after_combat(
            actor.clone(),
            (!matches!(alert, Alert::NewestIntact)).then_some(5),
        ),
    ];
    let order = cities.iter().map(|c| c.id().clone()).collect();
    let mut state = world
        .state(units, cities)
        .with_city_founding_order((!matches!(alert, Alert::MissingOrder)).then_some(order));
    if matches!(alert, Alert::Collection) {
        state = state.with_artifacts([WorldArtifact::new(
            ArtifactId::new("mask").expect("artifact"),
            WorldArtifactType::ProphetMask,
            WorldArtifactLocation::Stored(CityId::new("older").expect("city")),
        )]);
    }
    if !matches!(alert, Alert::NoFog) {
        let hexes = (0..10).flat_map(|x| (0..6).map(move |y| at(x, y)));
        state = state.with_fog_of_war(actor_fog(&world, hexes.clone(), hexes));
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

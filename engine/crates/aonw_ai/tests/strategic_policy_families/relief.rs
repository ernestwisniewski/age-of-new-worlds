//! A forced retreat can leave a fortified defender beside an exposed city.

use core::num::NonZeroU32;

use aonw_ai::{AiProfile, PlannedCommand};

use super::{profiles::profiled_plan, *};

const CENTER: HexCoord = HexCoord::new(5, 2);

#[derive(Debug)]
enum Case {
    Exposed,
    Occupied,
    Undamaged,
    HiddenAttacker,
    NoFog,
    TwoCities,
    Stationed,
    Reserve,
}

#[test]
fn the_wounded_defender_returns_to_the_city_and_finishes_its_turn() {
    let (world, mut runtime) = session(&Case::Exposed);
    let plan = profiled_plan(&mut runtime, AiProfile::default());
    let PlannedCommand::MoveUnit(request) = plan.command() else {
        panic!("expected direct relief, got {:?}", plan.command());
    };
    assert_eq!(request.unit_id.as_str(), "guard");
    assert_eq!(request.target, CENTER);

    let report = StrategicPlanner
        .play_turn(&mut runtime, NonZeroU32::new(3).expect("budget"))
        .expect("relieve, recover and submit");
    assert!(report.completed_turn());
    let view = runtime.snapshot().expect("after submission");
    let guard = view
        .units()
        .iter()
        .find(|u| u.id().as_str() == "guard")
        .expect("guard");
    assert_eq!(HexCoord::new(guard.col(), guard.row()), CENTER);
    let replay = runtime.export_replay_json().expect("replay");
    let receipts: serde_json::Value = serde_json::from_str(&replay).expect("receipts");
    let entries = receipts["segments"][0]["entries"]
        .as_array()
        .expect("commands");
    assert_eq!(entries.len(), 3);
    assert_eq!(entries[0]["record"]["command"]["type"], "moveUnit");
    assert_eq!(entries[1]["record"]["command"]["type"], "fortifyUnit");
    let verified =
        LocalRuntime::verify_replay_json(world.map, world.rules, &replay).expect("verify replay");
    assert_eq!(verified.final_stamp, *report.final_stamp());
}

#[test]
fn healing_continues_without_a_vacant_damaged_center_and_visible_attacker() {
    for case in [
        Case::Occupied,
        Case::Undamaged,
        Case::HiddenAttacker,
        Case::NoFog,
        Case::TwoCities,
        Case::Stationed,
    ] {
        let (_, mut runtime) = session(&case);
        let plan = profiled_plan(&mut runtime, AiProfile::default());
        assert!(
            matches!(plan.command(), PlannedCommand::EndTurn(_)),
            "{case:?} {:?}",
            plan.command()
        );
        assert!(plan.execute(&mut runtime).expect("submit").is_accepted());
    }
}

#[test]
fn a_ready_reserve_covers_the_center_without_interrupting_recovery() {
    let (_, mut runtime) = session(&Case::Reserve);
    let plan = profiled_plan(&mut runtime, AiProfile::default());
    let PlannedCommand::MoveUnit(request) = plan.command() else {
        panic!("expected a reserve move, got {:?}", plan.command());
    };
    assert_eq!(request.unit_id.as_str(), "reserve");
    assert_eq!(request.target, CENTER);
    assert!(plan.execute(&mut runtime).expect("move").is_accepted());
}

fn session(case: &Case) -> (World, LocalRuntime) {
    let at = HexCoord::new;
    let world = World::new("ai-policy-relief", 11, 5);
    let attacker = at(6, 2);
    let mut units = vec![
        unit("guard", &world.actor, UnitKind::Warrior, at(4, 2))
            .after_health_recovery(Some(3))
            .after_fortify(),
        unit("attacker", &world.foreign, UnitKind::Warrior, attacker),
        unit("patrol", &world.foreign, UnitKind::Warrior, at(7, 2)),
    ];
    if matches!(case, Case::Occupied) {
        units.push(
            unit("defender", &world.actor, UnitKind::Warrior, CENTER)
                .after_health_recovery(Some(4))
                .after_fortify(),
        );
    }
    if matches!(case, Case::Reserve) {
        units.push(unit("reserve", &world.actor, UnitKind::Warrior, at(4, 3)));
    }
    let hp = (!matches!(case, Case::Undamaged)).then_some(5);
    let mut cities = vec![
        producing_city("home", &world.actor, at(0, 0)),
        producing_city("outpost", &world.actor, CENTER).after_combat(world.actor.clone(), hp),
        producing_city("annex", &world.actor, at(0, 4)),
    ];
    if matches!(case, Case::TwoCities) {
        cities.pop();
    }
    if matches!(case, Case::Stationed) {
        cities[0] = producing_city("home", &world.actor, at(4, 2));
    }
    let hexes = (0..11).flat_map(|x| (0..5).map(move |y| at(x, y)));
    let fog = actor_fog(
        &world,
        hexes.clone(),
        hexes.filter(|&h| !matches!(case, Case::HiddenAttacker) || h != attacker),
    );
    let mut state = world.state(units, cities);
    if !matches!(case, Case::NoFog) {
        state = state.with_fog_of_war(fog);
    }
    let state = state.try_build().expect("state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map.clone(),
            world.rules.clone(),
            state,
            world.actor.clone(),
        ))
        .expect("open");
    (world, runtime)
}

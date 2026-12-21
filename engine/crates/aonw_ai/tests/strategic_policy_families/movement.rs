use core::num::NonZeroU32;

use super::*;

#[test]
fn a_hidden_blocker_does_not_consume_the_turn_of_other_units() {
    let world = World::new("ai-policy-hidden-blocker", 5, 1);
    let enemy = unit(
        "enemy",
        &world.foreign,
        UnitKind::Warrior,
        HexCoord::new(0, 0),
    );
    let blocked = unit(
        "first",
        &world.actor,
        UnitKind::Warrior,
        HexCoord::new(1, 0),
    );
    let other = Unit::builder(
        UnitId::new("second").expect("unit id"),
        world.actor.clone(),
        UnitKind::Warrior,
        "second",
        HexCoord::new(4, 0),
        MovementUnits::new(MovementUnits::PER_POINT),
    )
    .build()
    .expect("unit");
    let state = world
        .state([blocked, enemy, other], [])
        .with_fog_of_war(actor_fog(
            &world,
            [],
            [HexCoord::new(1, 0), HexCoord::new(4, 0)],
        ))
        .try_build()
        .expect("state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map.clone(),
            world.rules.clone(),
            state,
            world.actor,
        ))
        .expect("open");

    let report = StrategicPlanner
        .play_turn(&mut runtime, NonZeroU32::new(3).expect("budget"))
        .expect("attempt blocked move, move other unit and submit");
    assert!(report.completed_turn());
    assert_eq!(report.executed_commands(), 3);
    let view = runtime.snapshot().expect("after submission");
    let position = |id: &str| {
        view.units()
            .iter()
            .find(|u| u.id().as_str() == id)
            .expect("owned unit")
            .col()
    };
    assert_eq!(position("first"), 1);
    assert_eq!(position("second"), 3);
    let replay = runtime.export_replay_json().expect("replay");
    let verified =
        LocalRuntime::verify_replay_json(world.map, world.rules, &replay).expect("verify replay");
    assert_eq!(verified.final_stamp, *report.final_stamp());
}

#[test]
fn a_unit_with_spare_movement_does_not_pace_between_two_hexes() {
    let world = World::new("ai-policy-single-destination", 2, 1);
    let warrior = unit(
        "warrior",
        &world.actor,
        UnitKind::Warrior,
        HexCoord::new(0, 0),
    );
    let state = world.state([warrior], []).try_build().expect("state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map,
            world.rules,
            state,
            world.actor,
        ))
        .expect("open");
    let report = StrategicPlanner
        .play_turn(&mut runtime, NonZeroU32::new(2).expect("budget"))
        .expect("move once and submit");
    assert!(report.completed_turn());
    let view = runtime.snapshot().expect("after submission");
    assert_eq!(view.units()[0].col(), 1);
    assert!(view.units()[0].movement_units() > 0);
}

#[test]
fn closing_on_a_ready_enemy_requires_movement_left_to_attack() {
    // At range two the only step puts the warrior in melee range. Spending
    // the last movement point would give the opponent the first strike.
    for (points, expected) in [
        (1, PlannedCommandFamily::Turn),
        (2, PlannedCommandFamily::Movement),
    ] {
        let world = World::new("ai-policy-first-strike", 3, 1);
        let warrior = Unit::builder(
            UnitId::new("warrior").expect("unit id"),
            world.actor.clone(),
            UnitKind::Warrior,
            "warrior",
            HexCoord::new(0, 0),
            MovementUnits::checked_from_whole_points(points).expect("movement"),
        )
        .build()
        .expect("warrior");
        let opponent = unit(
            "opponent",
            &world.foreign,
            UnitKind::Warrior,
            HexCoord::new(2, 0),
        );
        let state = world
            .state([warrior, opponent], [])
            .try_build()
            .expect("state");
        assert_family_executes(world, state, expected);
    }
}

#[test]
fn the_nearest_warrior_covers_the_first_founder_until_the_city_exists() {
    for direction in [1, -1] {
        let world = World::new("ai-policy-guard-founder", 11, 5);
        let at = |step| HexCoord::new(5 + step * direction, 2);
        let founder = unit("founder", &world.actor, UnitKind::Settler, at(-3));
        let guard = unit("guard", &world.actor, UnitKind::Warrior, at(-2));
        let reserve = unit("reserve", &world.actor, UnitKind::Warrior, at(0));
        let bait = unit("bait", &world.foreign, UnitKind::Settler, at(5));
        let state = world
            .state([founder, guard, reserve, bait], [])
            .try_build()
            .expect("state");
        let mut runtime = LocalRuntime::default();
        runtime
            .open(OpenSession::from_state(
                world.map,
                world.rules,
                state,
                world.actor,
            ))
            .expect("open");

        let report = StrategicPlanner
            .play_turn(&mut runtime, NonZeroU32::new(8).expect("budget"))
            .expect("start founding, advance the reserve and submit");
        assert!(report.completed_turn());
        assert_eq!(report.family_usage()[&PlannedCommandFamily::City], 1);
        let view = runtime.snapshot().expect("before settlement");
        assert!(view.cities().is_empty());
        let position = |id: &str| {
            let unit = view
                .units()
                .iter()
                .find(|u| u.id().as_str() == id)
                .expect("unit");
            HexCoord::new(unit.col(), unit.row())
        };
        assert_eq!(position("guard"), at(-2));
        assert!(position("reserve").distance_to(at(5)) < at(0).distance_to(at(5)));
    }
}

#[test]
fn the_only_guard_stays_near_the_capital_instead_of_chasing_a_distant_target() {
    let world = World::new("ai-policy-hold-capital", 6, 1);
    let home = HexCoord::new(0, 0);
    let guard = unit("guard", &world.actor, UnitKind::Warrior, home);
    let bait = unit(
        "bait",
        &world.foreign,
        UnitKind::Settler,
        HexCoord::new(5, 0),
    );
    let state = world
        .state(
            [guard, bait],
            [producing_city("capital", &world.actor, home)],
        )
        .try_build()
        .expect("state");
    assert_family_executes(world, state, PlannedCommandFamily::Turn);
}

#[test]
fn an_extra_warrior_can_advance_while_the_nearest_one_covers_the_city() {
    let world = World::new("ai-policy-release-reserve", 7, 1);
    let home = HexCoord::new(0, 0);
    let guard = unit("guard", &world.actor, UnitKind::Warrior, home);
    let reserve = unit(
        "reserve",
        &world.actor,
        UnitKind::Warrior,
        HexCoord::new(1, 0),
    );
    let target = unit(
        "target",
        &world.foreign,
        UnitKind::Settler,
        HexCoord::new(6, 0),
    );
    let state = world
        .state(
            [guard, reserve, target],
            [producing_city("capital", &world.actor, home)],
        )
        .try_build()
        .expect("state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map,
            world.rules,
            state,
            world.actor,
        ))
        .expect("open");
    let report = StrategicPlanner
        .play_turn(&mut runtime, NonZeroU32::new(8).expect("budget"))
        .expect("advance the reserve");
    assert!(report.completed_turn());
    let view = runtime.snapshot().expect("after submission");
    let guard = view
        .units()
        .iter()
        .find(|u| u.id().as_str() == "guard")
        .expect("guard");
    assert_eq!(guard.col(), 0);
    assert_eq!(report.family_usage()[&PlannedCommandFamily::Movement], 1);
}

#[test]
fn an_exposed_city_recalls_a_guard_even_when_another_city_is_safe() {
    let world = World::new("ai-policy-recall-guard", 11, 1);
    let home = HexCoord::new(2, 0);
    let guard = unit(
        "guard",
        &world.actor,
        UnitKind::Warrior,
        HexCoord::new(5, 0),
    );
    let enemy = unit(
        "enemy",
        &world.foreign,
        UnitKind::Warrior,
        HexCoord::new(0, 0),
    );
    let bait = unit(
        "bait",
        &world.foreign,
        UnitKind::Settler,
        HexCoord::new(7, 0),
    );
    let state = world
        .state(
            [guard, enemy, bait],
            [
                producing_city("capital", &world.actor, home),
                producing_city("safe", &world.actor, HexCoord::new(10, 0)),
            ],
        )
        .try_build()
        .expect("state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map,
            world.rules,
            state,
            world.actor,
        ))
        .expect("open");
    let StrategicPlanningOutcome::Planned(plan) =
        StrategicPlanner.plan(&mut runtime).expect("plan")
    else {
        panic!("expected a guard")
    };
    let aonw_ai::PlannedCommand::MoveUnit(request) = plan.command() else {
        panic!("expected a move")
    };
    assert!(request.target.distance_to(home) <= 1);
    assert!(plan.execute(&mut runtime).expect("execute").is_accepted());
}

#[test]
fn a_settler_approaches_an_open_site_from_either_side() {
    for (capital, origin) in [(0, 1), (6, 5)] {
        let target = settler_step(capital, origin, None);
        assert_eq!(target.distance_to(HexCoord::new(3, 1)), 1);
    }
}

#[test]
fn an_unknown_ring_does_not_reveal_a_foreign_city_or_attract_a_settler() {
    let empty = settler_step(0, 1, Some(false));
    let occupied = settler_step(0, 1, Some(true));
    assert_eq!(empty, occupied);
    assert_ne!(empty, settler_step(0, 1, None));
}

fn settler_step(capital: i32, origin: i32, hidden_city: Option<bool>) -> HexCoord {
    use super::profiles::profiled_plan;
    use aonw_ai::{AiProfile, PlannedCommand};

    let world = World::new("ai-policy-settler", 7, 3);
    let home = producing_city("home", &world.actor, HexCoord::new(capital, 1));
    let mut cities = vec![home];
    if hidden_city == Some(true) {
        cities.push(city("foreign", &world.foreign, HexCoord::new(3, 0)));
    }
    let founder = unit(
        "settler",
        &world.actor,
        UnitKind::Settler,
        HexCoord::new(origin, 1),
    )
    .after_turn_movement_reset(MovementUnits::new(MovementUnits::PER_POINT));
    let visible = (0..=6)
        .flat_map(|col| (0..3).map(move |row| HexCoord::new(col, row)))
        .filter(|at| hidden_city.is_none() || (at.col() <= 4 && *at != HexCoord::new(3, 0)));
    let state = world
        .state([founder], cities)
        .with_fog_of_war(actor_fog(&world, visible.clone(), visible))
        .try_build()
        .expect("state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map,
            world.rules,
            state,
            world.actor,
        ))
        .expect("open");
    let plan = profiled_plan(&mut runtime, AiProfile::default());
    let PlannedCommand::MoveUnit(request) = plan.command() else {
        panic!("move to site")
    };
    assert!(plan.execute(&mut runtime).expect("move").is_accepted());
    request.target
}

#[test]
fn a_founder_without_a_site_keeps_clear_of_a_visible_patrol() {
    let world = World::new("ai-policy-founder-patrol", 6, 1);
    let at = |col| HexCoord::new(col, 0);
    for exposed in [false, true] {
        let home = producing_city("home", &world.actor, at(5));
        let founder = unit("settler", &world.actor, UnitKind::Settler, at(4))
            .after_turn_movement_reset(MovementUnits::new(MovementUnits::PER_POINT));
        let enemy = unit("enemy", &world.foreign, UnitKind::Warrior, at(1)).after_combat(
            at(1),
            None,
            0,
            true,
        );
        let visible = ((if exposed { 1 } else { 3 })..=5).map(at);
        let state = world
            .state([founder, enemy], [home])
            .with_fog_of_war(actor_fog(&world, visible.clone(), visible))
            .try_build()
            .expect("state");
        let mut runtime = LocalRuntime::default();
        runtime
            .open(OpenSession::from_state(
                world.map.clone(),
                world.rules.clone(),
                state,
                world.actor.clone(),
            ))
            .expect("open");
        let plan = super::profiles::profiled_plan(&mut runtime, aonw_ai::AiProfile::default());
        let aonw_ai::PlannedCommand::MoveUnit(request) = plan.command() else {
            panic!("expected the settler to move, got {:?}", plan.command())
        };
        assert_eq!(request.target, at(if exposed { 5 } else { 3 }));
        assert!(plan.execute(&mut runtime).expect("execute").is_accepted());
    }
}

#[test]
fn a_settler_avoids_an_open_site_in_a_spent_patrols_reach() {
    // The nearest site (2, 1) is two steps from a warrior that already acted.
    // The fallback could still safely move left, but the other site is east.
    let target = alternate_settler_step(4, true);
    assert_eq!(target.col(), 5);
}

#[test]
fn a_settler_uses_an_alternative_when_no_visible_step_reaches_the_nearest_site() {
    // Both open sites are disclosed. Only the eastern approach is visible.
    let target = alternate_settler_step(5, false);
    assert_eq!(target.col(), 6);
}

fn alternate_settler_step(origin: i32, patrol: bool) -> HexCoord {
    let world = World::new("ai-policy-alternate-site", 11, 3);
    let at = |col| HexCoord::new(col, 1);
    let home = producing_city("home", &world.actor, at(5));
    let founder = unit("settler", &world.actor, UnitKind::Settler, at(origin))
        .after_turn_movement_reset(MovementUnits::new(MovementUnits::PER_POINT));
    let mut units = vec![founder];
    if patrol {
        units.push(
            unit("enemy", &world.foreign, UnitKind::Warrior, at(0)).after_combat(
                at(0),
                None,
                0,
                true,
            ),
        );
    }
    let discovered = (0..11).flat_map(|col| (0..3).map(move |row| HexCoord::new(col, row)));
    let visible = discovered.clone().filter(|hex| patrol || hex.col() != 4);
    let state = world
        .state(units, [home])
        .with_fog_of_war(actor_fog(&world, discovered, visible))
        .try_build()
        .expect("state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map,
            world.rules,
            state,
            world.actor,
        ))
        .expect("open");
    let plan = super::profiles::profiled_plan(&mut runtime, aonw_ai::AiProfile::default());
    let aonw_ai::PlannedCommand::MoveUnit(request) = plan.command() else {
        panic!("expected an alternative approach, got {:?}", plan.command())
    };
    assert!(plan.execute(&mut runtime).expect("execute").is_accepted());
    request.target
}

#[test]
fn a_safe_site_does_not_justify_a_step_inside_a_patrol_radius() {
    // The site at (1, 1) is safe, but every first step is exposed.
    let world = World::new("ai-policy-blocked-approach", 6, 3);
    let at = |col| HexCoord::new(col, 1);
    let home = producing_city("home", &world.actor, at(5));
    let founder = unit("settler", &world.actor, UnitKind::Settler, at(3))
        .after_turn_movement_reset(MovementUnits::new(MovementUnits::PER_POINT));
    let enemy =
        unit("enemy", &world.foreign, UnitKind::Warrior, at(4)).after_combat(at(4), None, 0, true);
    let state = world
        .state([founder, enemy], [home])
        .try_build()
        .expect("state");
    assert_family_executes(world, state, PlannedCommandFamily::Turn);
}

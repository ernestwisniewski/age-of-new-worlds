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

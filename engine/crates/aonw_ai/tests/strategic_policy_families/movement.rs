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
        .play_turn(&mut runtime, NonZeroU32::new(4).expect("budget"))
        .expect("attempt blocked move, skip, move other unit and submit");
    assert!(report.completed_turn());
    assert_eq!(report.executed_commands(), 4);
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

use core::num::NonZeroU32;

use aonw_ai::{AiProfile, PlannedCommand};
use aonw_domain::{MovementStep, QueuedMovePath, UnitPosture};

use super::{profiles::profiled_plan, *};

#[test]
fn a_wounded_warrior_retreats_to_a_safe_city_and_fortifies_once() {
    let world = World::new("ai-policy-retreat", 5, 1);
    let enemy = unit(
        "enemy",
        &world.foreign,
        UnitKind::Warrior,
        HexCoord::new(0, 0),
    );
    let warrior = wounded(&world, 5);
    let city = producing_city("home", &world.actor, HexCoord::new(3, 0));
    let state = world
        .state([warrior, enemy], [city])
        .try_build()
        .expect("state");
    let mut runtime = session(&world, state);
    let report = StrategicPlanner
        .play_turn(&mut runtime, NonZeroU32::new(3).expect("budget"))
        .expect("retreat, fortify and submit");
    assert!(report.completed_turn());
    assert_eq!(report.executed_commands(), 3);
    let view = runtime.snapshot().expect("submitted turn");
    let warrior = view
        .units()
        .iter()
        .find(|u| u.owner_player_id() == &world.actor)
        .expect("warrior");
    assert_eq!((warrior.col(), warrior.row()), (3, 0));
    assert_eq!(warrior.posture(), UnitPosture::Fortified);
    assert_eq!(warrior.hit_points(), Some(5));
    let replay = runtime.export_replay_json().expect("replay");
    let verification =
        LocalRuntime::verify_replay_json(world.map, world.rules, &replay).expect("verify replay");
    assert_eq!(verification.final_stamp, *report.final_stamp());
}

#[test]
fn a_wounded_defender_holds_its_city_instead_of_fleeing() {
    let world = World::new("ai-policy-hold", 4, 1);
    let enemy = unit(
        "enemy",
        &world.foreign,
        UnitKind::Warrior,
        HexCoord::new(0, 0),
    );
    let warrior = wounded(&world, 3);
    let city = producing_city("home", &world.actor, warrior.position());
    let state = world
        .state([warrior, enemy], [city])
        .try_build()
        .expect("state");
    let mut runtime = session(&world, state);
    let plan = profiled_plan(&mut runtime, AiProfile::default());
    assert!(matches!(plan.command(), PlannedCommand::FortifyUnit(_)));
    assert!(plan.execute(&mut runtime).expect("hold city").is_accepted());
    assert!(matches!(
        profiled_plan(&mut runtime, AiProfile::default()).command(),
        PlannedCommand::EndTurn(_)
    ));
}

#[test]
fn a_wounded_unit_does_not_flee_into_unseen_terrain() {
    let world = World::new("ai-policy-retreat-fog", 4, 1);
    let enemy = unit(
        "enemy",
        &world.foreign,
        UnitKind::Warrior,
        HexCoord::new(0, 0),
    );
    let warrior = wounded(&world, 2);
    let visible = [warrior.position(), enemy.position()];
    let state = world
        .state([warrior, enemy], [])
        .with_fog_of_war(actor_fog(&world, visible, visible))
        .try_build()
        .expect("state");
    let mut runtime = session(&world, state);
    let plan = profiled_plan(&mut runtime, AiProfile::default());
    assert!(matches!(plan.command(), PlannedCommand::FortifyUnit(_)));
    assert!(plan.execute(&mut runtime).expect("fortify").is_accepted());
}

#[test]
fn healing_continues_until_the_wound_clears_and_then_movement_resumes() {
    let mut world = World::new("ai-policy-resume", 4, 1);
    world.lifecycle = TurnLifecycle::try_new(
        &world.identity,
        BTreeMap::from([
            (world.actor.clone(), PlayerTurnState::Active),
            (world.foreign.clone(), PlayerTurnState::Finished),
        ]),
        [world.actor.clone(), world.foreign.clone()],
        [world.foreign.clone()],
        BTreeMap::new(),
        [],
        [],
        None,
    )
    .expect("foreign player already submitted");
    let warrior = wounded(&world, 9).after_fortify();
    let state = world.state([warrior], []).try_build().expect("state");
    let mut runtime = session(&world, state);
    let plan = profiled_plan(&mut runtime, AiProfile::default());
    assert!(matches!(plan.command(), PlannedCommand::EndTurn(_)));
    assert!(plan.execute(&mut runtime).expect("heal").is_accepted());
    let view = runtime.snapshot().expect("healed");
    assert_eq!(view.units()[0].hit_points(), None);
    assert_eq!(view.units()[0].posture(), UnitPosture::Fortified);
    let plan = profiled_plan(&mut runtime, AiProfile::default());
    assert!(matches!(
        plan.command(),
        PlannedCommand::CancelUnitAction(_)
    ));
    assert!(plan.execute(&mut runtime).expect("resume").is_accepted());
    let view = runtime.snapshot().expect("active");
    assert_eq!(view.units()[0].posture(), UnitPosture::Active);
    assert!(view.units()[0].movement_units() > 0);
    assert!(matches!(
        profiled_plan(&mut runtime, AiProfile::default()).command(),
        PlannedCommand::MoveUnit(_)
    ));
}

#[test]
fn recovery_does_not_replace_a_queued_destination() {
    let world = World::new("ai-policy-preserve-path", 4, 1);
    let origin = HexCoord::new(1, 0);
    let target = HexCoord::new(2, 0);
    let cost = MovementUnits::new(MovementUnits::PER_POINT);
    let path = QueuedMovePath::try_new(
        target,
        [
            MovementStep::new(origin, MovementUnits::ZERO, MovementUnits::ZERO),
            MovementStep::new(target, cost, cost),
        ],
    )
    .expect("queued path");
    let warrior = Unit::builder(
        UnitId::new("warrior").expect("warrior id"),
        world.actor.clone(),
        UnitKind::Warrior,
        "Warrior",
        origin,
        cost,
    )
    .with_hit_points(Some(3))
    .with_queued_path(Some(path))
    .build()
    .expect("warrior");
    let state = world.state([warrior], []).try_build().expect("state");
    assert_family_executes(world, state, PlannedCommandFamily::Turn);
}

fn wounded(world: &World, hp: u32) -> Unit {
    unit(
        "warrior",
        &world.actor,
        UnitKind::Warrior,
        HexCoord::new(1, 0),
    )
    .after_health_recovery(Some(hp))
}

fn session(world: &World, state: GameState) -> LocalRuntime {
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map.clone(),
            world.rules.clone(),
            state,
            world.actor.clone(),
        ))
        .expect("open");
    runtime
}

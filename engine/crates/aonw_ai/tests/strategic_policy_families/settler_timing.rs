//! Third-city exploration under ordinary fog.
use super::*;
use aonw_ai::{AiProfile, PlannedCommand};

fn frontier_step(hole: bool, visible: bool, rival: bool) -> Option<HexCoord> {
    let world = World::new("ai-policy-third-frontier", 7, 3);
    let at = |col| HexCoord::new(col, 1);
    let settler = unit("settler", &world.actor, UnitKind::Settler, at(3))
        .after_turn_movement_reset(MovementUnits::new(MovementUnits::PER_POINT));
    let mut units = vec![settler];
    if rival {
        units.push(unit(
            "other",
            &world.foreign,
            UnitKind::Settler,
            HexCoord::new(5, 0),
        ));
    }
    let known = world
        .map
        .tiles()
        .iter()
        .map(TileDefinition::coordinate)
        .filter(|&hex| hex.col() <= 5 && (!hole || hex != at(5)));
    let seen = known
        .clone()
        .filter(|hex| hex.col() != 4 || (visible && *hex == at(4)));
    let state = world
        .state(
            units,
            [
                producing_city("home", &world.actor, at(0)),
                producing_city("outpost", &world.actor, at(3)),
            ],
        )
        .with_fog_of_war(actor_fog(&world, known, seen))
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
    let plan = profiles::profiled_plan(&mut runtime, AiProfile::default());
    let step = match plan.command() {
        PlannedCommand::MoveUnit(request) => Some(request.target),
        PlannedCommand::EndTurn(_) => None,
        command => panic!("unexpected plan {command:?}"),
    };
    assert!(plan.execute(&mut runtime).expect("execute").is_accepted());
    if step.is_some() {
        let view = runtime.snapshot().expect("after moving");
        assert!(view.fog().discovered_hexes().contains(&at(5)));
    }
    step
}

#[test]
fn a_sheltered_settler_can_reveal_a_gap_from_a_clear_visible_tile() {
    assert_eq!(frontier_step(true, true, false), Some(HexCoord::new(4, 1)));
    assert_eq!(frontier_step(true, false, false), None);
    assert_eq!(frontier_step(true, true, true), None);
    // No internal gap. The undiscovered eastern edge alone cannot draw it out.
    assert_eq!(frontier_step(false, true, false), None);
}

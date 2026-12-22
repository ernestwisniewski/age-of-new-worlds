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

fn small_site_step(second_patrol: bool) -> HexCoord {
    let world = World::new("ai-policy-third-route", 7, 5);
    let at = |col| HexCoord::new(col, 4);
    let settler = unit("settler", &world.actor, UnitKind::Settler, at(4))
        .after_turn_movement_reset(MovementUnits::new(2 * MovementUnits::PER_POINT));
    let home = HexCoord::new(4, 1);
    let near = HexCoord::new(3, 1);
    let far = HexCoord::new(5, 0);
    let mut units = vec![
        settler,
        unit("near", &world.foreign, UnitKind::Warrior, near),
    ];
    if second_patrol {
        units.push(unit("far", &world.foreign, UnitKind::Warrior, far));
    }
    // Only (6, 4) is far enough from both cities. Its third neighbor is hidden.
    let hidden = HexCoord::new(6, 3);
    let known = world
        .map
        .tiles()
        .iter()
        .map(TileDefinition::coordinate)
        .filter(|&hex| {
            [near, far, home].contains(&hex) || (hex.row() >= 3 && hex.col() >= 2 && hex != hidden)
        });
    let state = world
        .state(
            units,
            [
                producing_city("home", &world.actor, home),
                producing_city("outpost", &world.actor, at(3)),
            ],
        )
        .with_fog_of_war(actor_fog(&world, known.clone(), known))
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
    let PlannedCommand::MoveUnit(request) = plan.command() else {
        panic!("expected a survey step, got {:?}", plan.command());
    };
    let target = request.target;
    assert!(plan.execute(&mut runtime).expect("move").is_accepted());
    let view = runtime.snapshot().expect("after surveying");
    assert!(view.fog().discovered_hexes().contains(&hidden));
    target
}

#[test]
fn a_small_site_guides_discovery_without_approaching_either_patrol() {
    // Both choices stay at least three hexes from the nearest patrol.
    // The usual tie-break would bring the other patrol from four to three.
    assert_eq!(small_site_step(false), HexCoord::new(5, 3));
    assert_eq!(small_site_step(true), HexCoord::new(5, 4));
}

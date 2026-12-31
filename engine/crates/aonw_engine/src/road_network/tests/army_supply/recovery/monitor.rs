use std::collections::BTreeSet;

use super::*;

const ORIGIN: HexCoord = HexCoord::new(4, 2);

fn start(guarded: bool) -> Unit {
    issue(soldier(ORIGIN, 1), guarded)
}

fn issue(unit: Unit, guarded: bool) -> Unit {
    let actor = owner();
    let map = terrain(&[]);
    let state = base(world([unit]), &[LINK]).try_build().unwrap();
    let context =
        EngineContext::canonical(&actor, &map, RulesetDefinition::standard()).with_world(&state);
    let id = UnitId::new("local-unit").unwrap();
    let command = MoveUnitCommand::new(state.revision().get(), &id, EAST);
    let command = if guarded {
        command.with_supply_recovery()
    } else {
        command
    };
    let moved = movement::apply_move_unit(&state, context, command).unwrap();
    assert_eq!(
        moved.unit().queued_path().unwrap().is_supply_recovery(),
        guarded
    );
    moved.unit().clone()
}

fn advance(builder: GameStateBuilder, scope: &[PlayerId], stopped: bool) -> Unit {
    let map = terrain(&[]);
    let state = builder.try_build().unwrap();
    let id = UnitId::new("local-unit").unwrap();
    let before = state.unit(&id).unwrap();
    let result = movement::advance_turn_movement(
        &state,
        &map,
        RulesetDefinition::standard(),
        scope,
        state.diplomacy().clone(),
        &BTreeSet::new(),
    )
    .unwrap();
    let unit = result
        .units
        .into_iter()
        .find(|unit| unit.id() == &id)
        .unwrap();
    assert_eq!(result.invalidated_order_unit_ids.contains(&id), stopped);
    assert_eq!(
        result
            .executions
            .iter()
            .any(|execution| execution.unit_id() == &id),
        !stopped
    );
    if stopped {
        assert_eq!(unit.position(), before.position());
        assert_eq!(
            unit.movement_units(),
            movement::maximum_movement_units(RulesetDefinition::standard(), before.kind(), false)
        );
        assert!(unit.queued_path().is_none());
    }
    unit
}

fn enemy(points: u32) -> Unit {
    Unit::builder(
        UnitId::new("enemy").unwrap(),
        visitor(),
        UnitKind::Warrior,
        "Enemy",
        HexCoord::new(2, 0),
        MovementUnits::new(points),
    )
    .build()
    .unwrap()
}

#[test]
fn guarded_orders_accept_only_the_current_safe_supply_destination() {
    let actor = owner();
    let map = terrain(&[]);
    let state = base(world([soldier(ORIGIN, 1)]), &[LINK])
        .try_build()
        .unwrap();
    let context =
        EngineContext::canonical(&actor, &map, RulesetDefinition::standard()).with_world(&state);
    let id = UnitId::new("local-unit").unwrap();
    // A reachable destination need not be the offered return.
    for target in [FRONT, SECOND] {
        let order = MoveUnitCommand::new(state.revision().get(), &id, target);
        assert!(movement::apply_move_unit(&state, context, order).is_ok());
        assert!(movement::apply_move_unit(&state, context, order.with_supply_recovery()).is_err());
    }
    let ordinary = base(world([start(false)]), &[LINK]).try_build().unwrap();
    let guarded = base(world([start(true)]), &[LINK]).try_build().unwrap();
    assert_ne!(
        GameEngine::state_digest(&ordinary),
        GameEngine::state_digest(&guarded)
    );
}

#[test]
fn safe_queued_return_arrives_and_consumes_the_order() {
    let result = advance(base(world([start(true)]), &[LINK]), &[owner()], false);
    assert_eq!(result.position(), EAST);
    assert!(result.queued_path().is_none());
}

#[test]
fn new_attack_range_stops_only_guarded_orders_before_the_first_step() {
    for simultaneous in [false, true] {
        let scope = if simultaneous {
            vec![owner(), visitor()]
        } else {
            vec![owner()]
        };
        let build = |guarded| {
            base(
                diplomatic_world(
                    [start(guarded), enemy(if simultaneous { 0 } else { 6 })],
                    DiplomaticRelationStatus::War,
                ),
                &[LINK],
            )
        };
        let stopped = advance(build(true), &scope, true);
        let fresh = base(
            diplomatic_world([stopped, enemy(6)], DiplomaticRelationStatus::War),
            &[LINK],
        );
        let alternative = inspect(fresh, &[]).unwrap();
        assert_ne!(alternative.path.last(), Some(&EAST));
        assert_eq!(advance(build(false), &scope, false).position(), EAST);
    }
}

#[test]
fn a_cut_line_restored_local_coverage_or_lost_sight_stop_a_return() {
    let guarded = start(true);
    let build = |segments| base(world([guarded.clone()]), segments);
    advance(build(&[]), &[owner()], true);
    advance(build(&[LINK, EAST]), &[owner()], true);
    advance(
        build(&[LINK]).with_fog_of_war(fog(&[WEST, LINK, guarded.position()])),
        &[owner()],
        true,
    );
}

#[test]
fn a_hidden_enemy_cannot_change_a_visible_return() {
    let guarded = start(true);
    let fog = fog(&[WEST, LINK, EAST, guarded.position()]);
    let state = base(
        diplomatic_world([guarded, enemy(6)], DiplomaticRelationStatus::War),
        &[LINK],
    )
    .with_fog_of_war(fog);
    assert_eq!(advance(state, &[owner()], false).position(), EAST);
}

#[test]
fn the_guard_survives_rebasing_and_checks_the_entire_remaining_path() {
    let far = HexCoord::new(6, 3);
    let cannon = unit(UnitKind::FieldCannon, far)
        .after_movement(far, MovementUnits::new(1), None)
        .unwrap();
    let queued = issue(cannon, true);
    // The enemy threatens only the final step, beyond this turn's allowance.
    let danger = diplomatic_world([queued.clone(), enemy(6)], DiplomaticRelationStatus::War);
    advance(base(danger, &[LINK]), &[owner()], true);
    let next = advance(base(world([queued]), &[LINK]), &[owner()], false);
    assert!(next.queued_path().unwrap().is_supply_recovery());
    advance(base(world([next]), &[]), &[owner()], true);
}

#[test]
fn earlier_enemy_movement_can_make_the_next_return_unsafe() {
    let from = HexCoord::new(4, 0);
    let cost = MovementUnits::new(2);
    let path = QueuedMovePath::try_new(
        HOSTILE,
        vec![
            MovementStep::new(from, MovementUnits::ZERO, MovementUnits::ZERO),
            MovementStep::new(HOSTILE, cost, cost),
        ],
    )
    .unwrap();
    let other = enemy(0)
        .after_movement(from, MovementUnits::ZERO, Some(path))
        .unwrap();
    let state = diplomatic_world([other, start(true)], DiplomaticRelationStatus::War);
    advance(base(state, &[LINK]), &[owner(), visitor()], true);
}

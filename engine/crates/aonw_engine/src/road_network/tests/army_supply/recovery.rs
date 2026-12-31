mod monitor;

use aonw_domain::{MovementStep, QueuedMovePath, UnitPosture};

use super::*;
use crate::{
    ArmySupplyMap, ArmySupplyRecovery, EngineContext, GameEngine, MoveUnitCommand,
    TerrainMovementQuery, UnitActionOptionsQuery, movement,
};

const SECOND: HexCoord = HexCoord::new(2, 2);
const HOSTILE: HexCoord = HexCoord::new(3, 0);

fn soldier(at: HexCoord, points: u32) -> Unit {
    unit(UnitKind::Warrior, at)
        .after_movement(at, MovementUnits::new(points), None)
        .unwrap()
}

fn inspect(builder: GameStateBuilder, water: &[HexCoord]) -> Option<ArmySupplyRecovery> {
    let actor = owner();
    let map = terrain(water);
    let state = builder.try_build().unwrap();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let id = UnitId::new("local-unit").unwrap();
    let revision = state.revision().get();
    let query = UnitActionOptionsQuery::new(revision, &id);
    let before = GameEngine::state_digest(&state);
    let options = GameEngine::unit_action_options(&state, context, query).unwrap();
    let overlay = options.supply_map.unwrap();
    let recovery = overlay.recovery?;
    assert_eq!(GameEngine::state_digest(&state), before);
    assert_eq!(options.supply.unwrap().source, None);
    let target = *recovery.path.last().unwrap();
    assert!(overlay.city.contains(&target) || overlay.road.contains(&target));
    let context = context.with_world(&state);
    let plan = movement::plan_terrain_route(
        &state,
        context,
        TerrainMovementQuery::new(revision, &id, target),
    )
    .unwrap();
    assert_eq!(plan.destination(), target);
    assert!(
        plan.steps()
            .iter()
            .copied()
            .map(MovementStep::coordinate)
            .eq(recovery.path.iter().copied())
    );
    assert_eq!(recovery.total_cost_units, plan.total_cost().get());
    assert_eq!(recovery.estimated_turns, plan.estimated_turns());
    let execution =
        movement::apply_move_unit(&state, context, MoveUnitCommand::new(revision, &id, target))
            .unwrap();
    assert_eq!(
        execution.unit().position(),
        plan.reachable_steps().last().unwrap().coordinate()
    );
    let arrived = soldier(target, 0);
    let mut resolver = ArmySupplyResolver::new(&state, &map, context.ruleset());
    assert_eq!(resolver.delivery_status(&arrived), Some(true));
    assert_eq!(
        resolver.for_unit(&arrived).unwrap().recovery_per_turn,
        recovery.recovery_per_turn
    );
    Some(recovery)
}

#[test]
fn city_and_road_returns_use_the_first_safe_canonical_destination() {
    let army = |at| world([soldier(at, 6)]);
    let direct = inspect(base(army(FRONT), &[LINK]), &[]).unwrap();
    assert_eq!(direct.path, [FRONT, EAST]);
    assert_eq!(direct.estimated_turns, 1);
    let road = inspect(base(army(REMOTE), &[LINK, EAST]), &[]).unwrap();
    assert_eq!(road.path, [REMOTE, HexCoord::new(3, 0)]);
    assert_eq!(road.estimated_turns, 1);
    assert_eq!(inspect(base(army(FRONT), &[LINK, EAST]), &[]), None);
    assert_eq!(inspect(base(army(FRONT), &[]), &[]), None);
}

#[test]
fn multiturn_return_counts_the_partially_spent_turn_and_orders_only_the_first_leg() {
    let far = HexCoord::new(6, 1);
    let result = inspect(base(world([soldier(far, 1)]), &[LINK, EAST]), &[]).unwrap();
    assert_eq!(result.path.first(), Some(&far));
    assert_eq!(result.path.len(), 4);
    assert_eq!(result.estimated_turns, 2);
}

fn encounter(at: HexCoord, status: DiplomaticRelationStatus) -> GameStateBuilder {
    let other = Unit::builder(
        UnitId::new("other").unwrap(),
        visitor(),
        UnitKind::Warrior,
        "Visitor",
        at,
        MovementUnits::new(6),
    )
    .build()
    .unwrap();
    base(
        diplomatic_world([soldier(FRONT, 6), other], status),
        &[LINK],
    )
}

#[test]
fn an_occupied_hex_or_visible_attack_range_disqualifies_a_nearer_return() {
    for relation in [
        DiplomaticRelationStatus::War,
        DiplomaticRelationStatus::Hostile,
    ] {
        let alternative = inspect(encounter(HOSTILE, relation), &[]).unwrap();
        assert_eq!(alternative.path, [FRONT, SECOND]);
    }
    let neutral = DiplomaticRelationStatus::Neutral;
    assert_eq!(
        inspect(encounter(HOSTILE, neutral), &[]).unwrap().path,
        [FRONT, EAST]
    );
    assert_eq!(
        inspect(encounter(EAST, neutral), &[]).unwrap().path,
        [FRONT, SECOND]
    );
}

#[test]
fn hidden_opponents_cannot_change_a_visible_return_and_unknown_corridors_are_rejected() {
    let visible = || fog(&[WEST, LINK, EAST, FRONT]);
    let hidden = inspect(
        encounter(HOSTILE, DiplomaticRelationStatus::War).with_fog_of_war(visible()),
        &[],
    );
    let clear = inspect(
        base(world([soldier(FRONT, 6)]), &[LINK]).with_fog_of_war(visible()),
        &[],
    );
    assert_eq!(hidden, clear);
    assert_eq!(clear.unwrap().path, [FRONT, EAST]);
    let no_sight = base(world([soldier(REMOTE, 6)]), &[LINK])
        .with_fog_of_war(fog(&[WEST, LINK, EAST, REMOTE]));
    assert_eq!(inspect(no_sight, &[]), None);
}

#[test]
fn unsafe_shortcuts_cannot_be_substituted_by_a_safe_but_unexecutable_detour() {
    let actor = owner();
    let map = terrain(&[]);
    let unit = soldier(REMOTE, 6);
    let state = world([unit.clone()]).with_cities([]).try_build().unwrap();
    let context =
        EngineContext::canonical(&actor, &map, RulesetDefinition::standard()).with_world(&state);
    let mut layer = ArmySupplyMap {
        road: vec![EAST],
        ..ArmySupplyMap::default()
    };
    let shortcut = layer.find_recovery(&state, context, &unit).unwrap().path[1];
    layer.threatened.push(shortcut);
    assert_eq!(layer.find_recovery(&state, context, &unit), None);
    let safe = HexCoord::new(4, 4);
    layer.road.push(safe);
    let route = layer.find_recovery(&state, context, &unit).unwrap();
    assert_eq!(route.path.last(), Some(&safe));
    assert!(!route.path.contains(&shortcut));
    layer.blockades.push(safe);
    assert_eq!(layer.find_recovery(&state, context, &unit), None);
}

#[test]
fn blocked_movement_exhaustion_and_existing_orders_do_not_offer_an_overwrite() {
    let model = |unit| base(world([unit]), &[LINK]);
    let barrier = (0..5).map(|row| HexCoord::new(3, row)).collect::<Vec<_>>();
    assert_eq!(inspect(model(soldier(REMOTE, 6)), &barrier), None);
    assert_eq!(inspect(model(soldier(FRONT, 0)), &[]), None);
    let zero = MovementUnits::ZERO;
    let cost = MovementUnits::new(2);
    let path = QueuedMovePath::try_new(
        REMOTE,
        vec![
            MovementStep::new(FRONT, zero, zero),
            MovementStep::new(REMOTE, cost, cost),
        ],
    )
    .unwrap();
    let queued = soldier(FRONT, 6)
        .after_movement(FRONT, cost, Some(path))
        .unwrap();
    assert_eq!(inspect(model(queued), &[]), None);
    let fortified = Unit::builder(
        UnitId::new("local-unit").unwrap(),
        owner(),
        UnitKind::Warrior,
        "Garrison",
        FRONT,
        zero,
    )
    .with_posture(UnitPosture::Fortified)
    .build()
    .unwrap();
    assert_eq!(inspect(model(fortified), &[]).unwrap().path, [FRONT, EAST]);
}

#[test]
fn an_unoccupied_foreign_city_center_cannot_be_a_return_step() {
    let foreign = City::builder(CityId::new("other").unwrap(), visitor(), "Other", EAST)
        .build()
        .unwrap();
    let state = diplomatic_world([soldier(FRONT, 6)], DiplomaticRelationStatus::Friendly)
        .with_cities([city("west", WEST), foreign]);
    assert_eq!(inspect(state, &[]).unwrap().path, [FRONT, SECOND]);
}

#[test]
fn only_the_recipients_own_pending_decisions_can_hide_a_suggestion() {
    use aonw_domain::{InteractionState, PendingInteraction};

    let pending = |owner_player_id| {
        let selection = PendingInteraction::ResearchSelection { owner_player_id };
        let builder = encounter(HOSTILE, DiplomaticRelationStatus::Neutral)
            .with_interaction(InteractionState::new(None, Some(selection)));
        inspect(builder, &[])
    };
    assert_eq!(pending(visitor()).unwrap().path, [FRONT, EAST]);
    assert_eq!(pending(owner()), None);
}

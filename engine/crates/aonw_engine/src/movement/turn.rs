mod supply_orders;
mod worker_orders;

use std::collections::BTreeSet;

use aonw_content::{MapDefinition, RulesetDefinition};
use aonw_domain::{
    DiplomacyState, FogOfWarState, GameState, InteractionState, PlayerId, Unit, UnitKind,
    UnitPosture,
};

use super::auto_explore::plan_auto_explore_for_world;
use super::fog::{merge_discovered_contacts, recompute_after_move};
use super::merchant::{MerchantPlanKind, plan_to_city, route_from_plan};
use super::query::plan_route_for_unit;
use super::transition::{movement_from_plan, reachable_path_hits_hidden_blocker};
use super::{
    MovementSearchWorkspace, UnitMovedEvent, UnitMovementExecution, maximum_movement_units,
};
use crate::{DomainEvent, EngineContext, army_supply::ReturnCheck};

pub(crate) struct TurnMovementUpdate {
    pub(crate) units: Vec<Unit>,
    pub(crate) fog_of_war: FogOfWarState,
    pub(crate) diplomacy: DiplomacyState,
    pub(crate) interaction: InteractionState,
    pub(crate) events: Vec<DomainEvent>,
    pub(crate) executions: Vec<UnitMovementExecution>,
    pub(crate) reset_unit_ids: Vec<aonw_domain::UnitId>,
    pub(crate) invalidated_order_unit_ids: Vec<aonw_domain::UnitId>,
    pub(crate) finished_auto_explore_unit_ids: Vec<aonw_domain::UnitId>,
}

struct MovementProgress {
    units: Vec<Unit>,
    fog: FogOfWarState,
    diplomacy: DiplomacyState,
    events: Vec<DomainEvent>,
    executions: Vec<UnitMovementExecution>,
    reset_unit_ids: Vec<aonw_domain::UnitId>,
    invalidated_order_unit_ids: Vec<aonw_domain::UnitId>,
}

pub(crate) fn advance_turn_movement(
    state: &GameState,
    map: &MapDefinition,
    ruleset: &RulesetDefinition,
    player_ids: &[PlayerId],
    diplomacy: DiplomacyState,
    fuel_limited: &BTreeSet<PlayerId>,
) -> Result<TurnMovementUpdate, crate::CommandRejectionCode> {
    let scope = player_ids.iter().cloned().collect::<BTreeSet<_>>();
    let mut progress = reset_and_advance_orders(
        state,
        map,
        ruleset,
        &scope,
        player_ids,
        diplomacy,
        fuel_limited,
    )?;
    let mut workspace = MovementSearchWorkspace::default();
    let mut finished_auto_explore_unit_ids = Vec::new();
    let mut interaction = state.interaction().clone().expire_turn_skip_for(&scope);
    worker_orders::advance_worker_automation(
        state,
        map,
        ruleset,
        &scope,
        &mut progress,
        &mut interaction,
    )?;
    for index in 0..progress.units.len() {
        let scout = progress.units[index].clone();
        if !scope.contains(scout.owner_player_id())
            || scout.kind() != UnitKind::Scout
            || scout.posture() != UnitPosture::AutoExploring
            || !scout.movement_units().is_positive()
            || scout.queued_path().is_some()
        {
            continue;
        }
        let context = movement_context(
            &scout,
            map,
            ruleset,
            state,
            &progress.fog,
            &progress.diplomacy,
        );
        let planned = plan_auto_explore_for_world(
            state.revision().get(),
            &progress.units,
            state.cities(),
            &progress.fog,
            &progress.diplomacy,
            state.match_lifecycle().identity(),
            state.transport_network(),
            context,
            &scout,
            &mut workspace,
        );
        let Ok(planned) = planned else {
            progress.units[index] = scout.after_auto_explore_finished();
            interaction = interaction.without_unit(scout.id());
            finished_auto_explore_unit_ids.push(scout.id().clone());
            continue;
        };
        if reachable_path_hits_hidden_blocker(
            &progress.units,
            &scout,
            planned.route.reachable_steps(),
            context,
        ) {
            progress.units[index] = scout.after_auto_explore_finished();
            interaction = interaction.without_unit(scout.id());
            finished_auto_explore_unit_ids.push(scout.id().clone());
            continue;
        }
        let movement = movement_from_plan(
            &scout,
            &planned.route,
            state.revision(),
            true,
            UnitPosture::AutoExploring,
        )
        .map_err(|error| error.code())?;
        let execution = movement.execution().cloned();
        progress.units[index] = movement.unit().clone();
        interaction = interaction.without_unit(scout.id());
        record_movement(&mut progress.events, &mut progress.executions, execution);
        recompute_scope_fog(
            &mut progress.fog,
            &mut progress.diplomacy,
            map,
            state,
            &progress.units,
            &[scout.owner_player_id().clone()],
        );
    }
    Ok(TurnMovementUpdate {
        units: progress.units,
        fog_of_war: progress.fog,
        diplomacy: progress.diplomacy,
        interaction,
        events: progress.events,
        executions: progress.executions,
        reset_unit_ids: progress.reset_unit_ids,
        invalidated_order_unit_ids: progress.invalidated_order_unit_ids,
        finished_auto_explore_unit_ids,
    })
}

fn reset_and_advance_orders(
    state: &GameState,
    map: &MapDefinition,
    ruleset: &RulesetDefinition,
    scope: &BTreeSet<PlayerId>,
    player_ids: &[PlayerId],
    mut diplomacy: DiplomacyState,
    fuel_limited: &BTreeSet<PlayerId>,
) -> Result<MovementProgress, crate::CommandRejectionCode> {
    if state
        .units()
        .iter()
        .filter(|unit| scope.contains(unit.owner_player_id()))
        .any(|unit| ruleset.unit(unit.kind()).is_none())
    {
        return Err(crate::CommandRejectionCode::UnitDefinitionMissing);
    }
    let mut supply = crate::army_supply::ArmySupplyResolver::new(state, map, ruleset);
    let mut reset_unit_ids = Vec::new();
    let mut units = Vec::with_capacity(state.units().len());
    for unit in state.units() {
        if !scope.contains(unit.owner_player_id()) {
            units.push(unit.clone());
            continue;
        }
        reset_unit_ids.push(unit.id().clone());
        let limited =
            unit.kind() == UnitKind::Tank && fuel_limited.contains(unit.owner_player_id());
        let maximum =
            maximum_movement_units(ruleset, unit.kind(), unit.carried_artifact_id().is_some());
        let reset = unit
            .after_turn_movement_reset(super::balance::with_fuel_limit(maximum, limited))
            .with_fuel_limited(limited);
        units.push(crate::unit_recovery::recover_fortified_unit(
            state,
            ruleset,
            reset,
            |unit| supply.for_unit(unit),
        )?);
    }
    let mut fog = state.fog_of_war().clone();
    let mut events = Vec::new();
    let mut executions = Vec::new();
    let mut invalidated_order_unit_ids = Vec::new();
    for index in 0..units.len() {
        if !scope.contains(units[index].owner_player_id()) {
            continue;
        }
        let original = units[index].clone();
        let context = movement_context(&original, map, ruleset, state, &fog, &diplomacy);
        let (updated, execution, invalidated) = if original.merchant_trade_route().is_some() {
            advance_merchant(state.revision().get(), &units, state, context, &original)
        } else if original
            .queued_path()
            .is_some_and(aonw_domain::QueuedMovePath::is_supply_recovery)
        {
            supply_orders::advance(state, &units, context, &original, &diplomacy, scope)
        } else if original.queued_path().is_some() && original.posture() != UnitPosture::AutoWorking
        {
            advance_queued(state, &units, context, &original)
        } else {
            (original, None, false)
        };
        // Trade paths may enter owned cities. Combat can leave a foreign
        // defender there before orders settle. Wait without consuming either
        // kind of merchant order or reporting a move that did not happen.
        if updated.kind() == UnitKind::Merchant
            && execution.is_some()
            && units.iter().any(|occupant| {
                occupant.position() == updated.position()
                    && !state
                        .occupancy_policy()
                        .permits(updated.owner_player_id(), occupant.owner_player_id())
            })
        {
            continue;
        }
        if invalidated {
            invalidated_order_unit_ids.push(updated.id().clone());
        }
        record_movement(&mut events, &mut executions, execution);
        units[index] = updated;
    }
    recompute_scope_fog(&mut fog, &mut diplomacy, map, state, &units, player_ids);
    Ok(MovementProgress {
        units,
        fog,
        diplomacy,
        events,
        executions,
        reset_unit_ids,
        invalidated_order_unit_ids,
    })
}

fn advance_queued(
    state: &GameState,
    units: &[Unit],
    context: EngineContext<'_>,
    unit: &Unit,
) -> (Unit, Option<UnitMovementExecution>, bool) {
    let Some(path) = unit.queued_path() else {
        return (unit.clone(), None, false);
    };
    let planning_context = if path.is_supply_recovery() {
        context
    } else if unit.kind() == UnitKind::Merchant {
        context
            .with_owned_city_stacking()
            .with_unrestricted_hidden_pathing()
    } else {
        context.with_unrestricted_hidden_pathing()
    };
    let plan = plan_route_for_unit(
        state.revision().get(),
        units,
        planning_context,
        unit,
        path.target(),
        unit.movement_units(),
        false,
    );
    if path.is_supply_recovery() {
        match crate::ArmySupplyMap::check_return(state, context, unit, path, plan.as_ref().ok()) {
            ReturnCheck::Continue => {}
            ReturnCheck::Complete => return (unit.without_queued_path(), None, true),
            ReturnCheck::Stop(reason) => {
                return (unit.after_supply_return_stopped(reason), None, true);
            }
        }
    }
    let Ok(plan) = plan else {
        return (unit.without_queued_path(), None, true);
    };
    if reachable_path_hits_hidden_blocker(units, unit, plan.reachable_steps(), context) {
        return (unit.clone(), None, false);
    }
    movement_from_plan(unit, &plan, state.revision(), true, unit.posture()).map_or_else(
        |_| {
            let stopped =
                unit.after_supply_return_stopped(aonw_domain::SupplyReturnStop::RouteUnavailable);
            (stopped, None, true)
        },
        |movement| {
            (
                movement.unit().clone(),
                movement.execution().cloned(),
                false,
            )
        },
    )
}

fn advance_merchant(
    revision: u64,
    units: &[Unit],
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
) -> (Unit, Option<UnitMovementExecution>, bool) {
    let Some(saved) = unit.merchant_trade_route() else {
        return (unit.clone(), None, false);
    };
    if unit.kind() != UnitKind::Merchant
        || unit.activity().blocks_manual_movement()
        || unit.posture() == UnitPosture::Fortified
    {
        return (unit.without_merchant_route(), None, true);
    }
    let Some(mut origin) = state.city(saved.origin_city_id()) else {
        return (unit.without_merchant_route(), None, true);
    };
    let Some(mut destination) = state.city(saved.destination_city_id()) else {
        return (unit.without_merchant_route(), None, true);
    };
    if origin.owner_player_id() != unit.owner_player_id()
        || destination.owner_player_id() != unit.owner_player_id()
        || origin.id() == destination.id()
    {
        return (unit.without_merchant_route(), None, true);
    }
    if unit.position() == destination.center() {
        core::mem::swap(&mut origin, &mut destination);
    }
    let plan = plan_to_city(
        revision,
        units,
        context,
        unit,
        destination,
        MerchantPlanKind::CyclicRoute,
    );
    let Ok(plan) = plan else {
        return (unit.without_merchant_route(), None, true);
    };
    if reachable_path_hits_hidden_blocker(units, unit, plan.reachable_steps(), context) {
        return (unit.clone(), None, false);
    }
    let Ok(movement) = movement_from_plan(
        unit,
        &plan,
        aonw_domain::StateRevision::new(revision),
        false,
        UnitPosture::Active,
    ) else {
        return (unit.without_merchant_route(), None, true);
    };
    let mut updated = movement.unit().clone();
    let route = if updated.position() == destination.center() {
        match plan_to_city(
            revision,
            units,
            context,
            &updated,
            origin,
            MerchantPlanKind::CyclicRoute,
        ) {
            Ok(reverse) => route_from_plan(
                context,
                destination.id().clone(),
                origin.id().clone(),
                &reverse,
            ),
            Err(_) => {
                return (
                    updated.without_merchant_route(),
                    movement.execution().cloned(),
                    true,
                );
            }
        }
    } else {
        route_from_plan(
            context,
            origin.id().clone(),
            destination.id().clone(),
            &plan,
        )
    };
    updated = updated.after_merchant_route_assigned(route);
    (updated, movement.execution().cloned(), false)
}

#[allow(clippy::too_many_arguments)]
fn movement_context<'world>(
    unit: &'world Unit,
    map: &'world MapDefinition,
    ruleset: &'world RulesetDefinition,
    state: &'world GameState,
    fog: &'world FogOfWarState,
    diplomacy: &'world DiplomacyState,
) -> EngineContext<'world> {
    EngineContext::canonical(unit.owner_player_id(), map, ruleset).with_movement_world(
        state.cities(),
        fog,
        diplomacy,
        state.transport_network(),
        state.match_lifecycle().identity(),
    )
}

fn record_movement(
    events: &mut Vec<DomainEvent>,
    executions: &mut Vec<UnitMovementExecution>,
    execution: Option<UnitMovementExecution>,
) {
    let Some(execution) = execution else {
        return;
    };
    let Some(last) = execution.steps().last() else {
        return;
    };
    events.push(DomainEvent::UnitMoved(UnitMovedEvent::new(
        execution.unit_id().clone(),
        execution.from(),
        last.coordinate(),
    )));
    executions.push(execution);
}

fn recompute_scope_fog(
    fog: &mut FogOfWarState,
    diplomacy: &mut DiplomacyState,
    map: &MapDefinition,
    state: &GameState,
    units: &[Unit],
    player_ids: &[PlayerId],
) {
    let refs = units.iter().collect::<Vec<_>>();
    for player_id in player_ids {
        *fog = recompute_after_move(fog, map, player_id, &refs, state.cities());
    }
    *diplomacy = merge_discovered_contacts(diplomacy, fog, &refs, state.cities());
}

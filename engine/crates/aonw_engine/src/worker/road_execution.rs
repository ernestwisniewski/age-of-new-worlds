//! Execution of an approved corridor. No rerouting after confirmation.
pub(super) mod stop;

use aonw_domain::{CityId, FogVisibility, GameState, HexCoord, Unit, UnitPosture, WorkerJob};
pub(crate) use stop::release_stopped;

use super::road_planning::{bypass_plans, road_plans, threatened, threatened_after_move};
use super::rules::{
    WorkerMutation, WorkerRuleError, clear_worker_pending, update_unit, validate_road,
};
use crate::movement::{
    maximum_movement_units, merge_discovered_contacts_after_unit_move, movement_from_plan,
    plan_route_for_unit, reachable_path_hits_hidden_blocker, recompute_after_unit_move,
};
use crate::{CommandRejectionCode, DomainEvent, EngineContext, ExecutionEvidence};

const UNAVAILABLE: CommandRejectionCode = CommandRejectionCode::WorkerRoadUnavailable;

pub(super) fn begin(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    command: super::BuildRoadCommand<'_>,
) -> Result<WorkerMutation, WorkerRuleError> {
    if command.report_stop && command.bypass_target().is_none() {
        return Err(UNAVAILABLE.into());
    }
    if let Some(endpoint) = command.repair_target() {
        return super::repair::begin(state, context, unit, endpoint);
    }
    if let Some(destination) = command.destination() {
        return start_corridor(state, context, unit, destination, command);
    }
    let turns = validate_road(state, context, unit, unit.position(), true)?;
    let job = WorkerJob::RoadConstruction {
        target: unit.position(),
        remaining_turns: turns,
        total_turns: turns,
    };
    update_unit(
        state,
        unit.after_worker_job_started(job),
        clear_worker_pending(state, unit),
    )
}

fn start_corridor(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    destination: &CityId,
    command: super::BuildRoadCommand<'_>,
) -> Result<WorkerMutation, WorkerRuleError> {
    let bypass = command.bypass_target();
    let report_stop = command.report_stop;
    // Recompute for this revision, never trust a client-supplied path or duration.
    let options = if bypass.is_some() {
        bypass_plans(state, context, unit)
    } else {
        road_plans(state, context, unit)
    };
    let plan = options
        .into_iter()
        .find(|plan| plan.destination == *destination && plan.bypass == bypass)
        .ok_or(UNAVAILABLE)?;
    if plan.path.first() != Some(&unit.position()) {
        return Err(UNAVAILABLE.into());
    }
    // Only a freshly offered alternative can get here for an active worker.
    // Replace the future corridor without granting movement or resetting work.
    if let Some(WorkerJob::RoadPlan {
        bypass: Some(_),
        remaining_turns,
        total_turns,
        ..
    }) = unit.activity().worker_job()
    {
        let job = WorkerJob::RoadPlan {
            target: unit.position(),
            destination: destination.clone(),
            bypass,
            report_stop,
            path: plan.path,
            remaining_turns: *remaining_turns,
            total_turns: *total_turns,
        };
        return update_unit(
            state,
            unit.with_worker_job(Some(job)),
            clear_worker_pending(state, unit),
        );
    }
    if traversable_link(state, unit, unit.position()) {
        return step(
            state,
            context,
            unit,
            destination,
            bypass,
            &plan.path,
            report_stop,
        );
    }
    let duration = validate_road(state, context, unit, unit.position(), true)?;
    update_unit(
        state,
        start_leg(unit, destination, bypass, plan.path, duration, report_stop),
        clear_worker_pending(state, unit),
    )
}

fn start_leg(
    unit: &Unit,
    destination: &CityId,
    bypass: Option<HexCoord>,
    path: Box<[HexCoord]>,
    duration: u32,
    report_stop: bool,
) -> Unit {
    unit.after_worker_job_started(WorkerJob::RoadPlan {
        target: unit.position(),
        destination: destination.clone(),
        bypass,
        report_stop,
        path,
        remaining_turns: duration,
        total_turns: duration,
    })
}

fn traversable_link(state: &GameState, unit: &Unit, hex: HexCoord) -> bool {
    let owner = unit.owner_player_id();
    state
        .city_at(hex)
        .is_some_and(|city| city.owner_player_id() == owner)
        || state
            .transport_network()
            .at(hex)
            .is_some_and(|road| road.is_operational() && road.built_by_player_id() == owner)
}

/// Inspect only disclosed obstacles. Hidden blockers are checked only as the
/// worker attempts a legal step, just like an ordinary movement order.
pub(super) fn safe(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    destination: &CityId,
    path: &[HexCoord],
) -> bool {
    let owner = unit.owner_player_id();
    let Some(city) = state.city(destination) else {
        return false;
    };
    // Only the stored, approved bypass may end away from the city.
    let reaches_target = match unit.activity().worker_job() {
        Some(WorkerJob::RoadPlan {
            bypass: Some(end), ..
        }) => path.last() == Some(end),
        _ => path
            .last()
            .is_some_and(|hex| hex.distance_to(city.center()) == 1),
    };
    let threatened = if matches!(
        unit.activity().worker_job(),
        Some(WorkerJob::RoadPlan {
            report_stop: true,
            ..
        })
    ) {
        stop::hazard(state, context, unit, path, state.fog_of_war()).is_some()
    } else {
        threatened(state, context, unit, path)
    };
    city.owner_player_id() == owner
        && reaches_target
        && path.first() == Some(&unit.position())
        && !threatened
        && path.iter().all(|&hex| {
            let visibility = context.visibility_at(hex);
            if visibility == FogVisibility::Hidden
                || crate::road_network::foreign_territory(state, owner, hex)
            {
                return false;
            }
            if let Some(road) = state.transport_network().at(hex)
                && (visibility == FogVisibility::Visible || road.built_by_player_id() == owner)
            {
                return road.built_by_player_id() == owner && road.is_operational();
            }
            if hex == unit.position() {
                return traversable_link(state, unit, hex)
                    || validate_road(state, context, unit, hex, false).is_ok();
            }
            visibility != FogVisibility::Visible || state.city_at(hex).is_none()
        })
}

/// A worker has no movement while constructing. Once a segment settles, use
/// the normal allowance and consume at most one edge of the approved path.
pub(crate) fn advance_road_plan(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
) -> Result<Option<WorkerMutation>, WorkerRuleError> {
    if let Some(WorkerJob::RoadRepair {
        path, total_turns, ..
    }) = unit.activity().worker_job()
    {
        return super::repair::advance(state, context, unit, path, *total_turns).map(Some);
    }
    let Some(WorkerJob::RoadPlan {
        destination,
        bypass,
        report_stop,
        path,
        ..
    }) = unit.activity().worker_job()
    else {
        return Err(UNAVAILABLE.into());
    };
    let context = context.with_world(state);
    if !safe(state, context, unit, destination, path) {
        return Err(UNAVAILABLE.into());
    }
    if !traversable_link(state, unit, unit.position()) {
        return Ok(None);
    }
    let ready = release(unit, context);
    if path.iter().all(|&hex| traversable_link(state, unit, hex)) {
        // A completed link can end in several already built segments.
        return update_unit(state, ready, clear_worker_pending(state, unit)).map(Some);
    }
    step(
        state,
        context,
        &ready,
        destination,
        *bypass,
        path,
        *report_stop,
    )
    .map(Some)
}

pub(super) fn release(unit: &Unit, context: EngineContext<'_>) -> Unit {
    unit.with_worker_job(None)
        .after_turn_movement_reset(maximum_movement_units(
            context.ruleset(),
            unit.kind(),
            unit.carried_artifact_id().is_some(),
        ))
}

fn step(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    destination: &CityId,
    bypass: Option<HexCoord>,
    path: &[HexCoord],
    report_stop: bool,
) -> Result<WorkerMutation, WorkerRuleError> {
    move_step(
        state,
        context,
        unit,
        path,
        |context, moved, fog, remaining| {
            // Newly disclosed danger stops the route now. Keep the actual movement
            // cost and exact path evidence, but do not spend the rest on construction.
            let danger = if report_stop {
                stop::hazard(state, context, moved, remaining, fog)
            } else {
                threatened_after_move(state, context, moved, remaining, fog)
                    .then_some(aonw_domain::BypassStopReason::EnemyRange)
            };
            if danger.is_none()
                && let Some(duration) = leg_duration(state, context, moved)
            {
                start_leg(
                    moved,
                    destination,
                    bypass,
                    remaining.into(),
                    duration,
                    report_stop,
                )
            } else if let Some(endpoint) = bypass.filter(|_| report_stop) {
                stop::record(state, moved.clone(), remaining, endpoint, danger)
            } else {
                moved.clone()
            }
        },
    )
}

pub(super) fn move_step(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    path: &[HexCoord],
    after_move: impl FnOnce(EngineContext<'_>, &Unit, &aonw_domain::FogOfWarState, &[HexCoord]) -> Unit,
) -> Result<WorkerMutation, WorkerRuleError> {
    let next = *path.get(1).ok_or(UNAVAILABLE)?;
    let context = context.with_world(state);
    let route = plan_route_for_unit(
        state.revision().get(),
        state.units(),
        context,
        unit,
        next,
        unit.movement_units(),
        false,
    )
    .map_err(|_| UNAVAILABLE)?;
    if route.reachable_steps().len() != 2
        || !route.destination_reachable_this_turn()
        || reachable_path_hits_hidden_blocker(state.units(), unit, route.reachable_steps(), context)
    {
        return Err(UNAVAILABLE.into());
    }
    let movement = movement_from_plan(unit, &route, state.revision(), false, UnitPosture::Active)
        .map_err(|_| UNAVAILABLE)?;
    let moved = movement.unit();
    let fog = recompute_after_unit_move(
        state.fog_of_war(),
        context.map(),
        moved,
        state.units(),
        state.cities(),
    );
    let replacement = after_move(context, moved, &fog, &path[1..]);
    let WorkerMutation::Update(mut update) =
        update_unit(state, replacement, clear_worker_pending(state, unit))?;
    update.diplomacy = merge_discovered_contacts_after_unit_move(
        state.diplomacy(),
        &fog,
        moved,
        state.units(),
        state.cities(),
    );
    update.fog_of_war = fog;
    update.events = Box::new([DomainEvent::UnitMoved(
        movement.event().cloned().ok_or(UNAVAILABLE)?,
    )]);
    update.evidence = Some(ExecutionEvidence::UnitMovement(
        movement.execution().cloned().ok_or(UNAVAILABLE)?,
    ));
    Ok(WorkerMutation::Update(update))
}

fn leg_duration(state: &GameState, context: EngineContext<'_>, moved: &Unit) -> Option<u32> {
    if traversable_link(state, moved, moved.position()) {
        return Some(1);
    }
    // Entry may consume the last movement point. In that case the first
    // turn is a wait, not a free turn of construction.
    validate_road(state, context, moved, moved.position(), false)
        .ok()?
        .checked_add(u32::from(!moved.movement_units().is_positive()))
}

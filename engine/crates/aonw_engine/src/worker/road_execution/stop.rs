//! Report only facts the worker's owner could observe when work stopped.

use aonw_domain::{
    BypassStop, BypassStopReason, FogOfWarState, FogVisibility, GameState, HexCoord, Unit,
    WorkerJob,
};

use super::{release, threatened_after_move, traversable_link};
use crate::{EngineContext, road_network::visible_blockader};

/// The movement phase has restored the worker's budget. Retain the
/// interruption on tracked bypasses and repairs, including after a saved turn.
pub(crate) fn release_stopped(state: &GameState, unit: &Unit, context: EngineContext<'_>) -> Unit {
    let ready = release(unit, context);
    if let Some(order) = unit
        .activity()
        .worker_job()
        .and_then(crate::worker::repair::Order::from_job)
    {
        return order.stopped(state, context, ready);
    }
    let Some(WorkerJob::RoadPlan {
        destination,
        bypass: Some(endpoint),
        report_stop: true,
        path,
        ..
    }) = unit.activity().worker_job()
    else {
        return ready;
    };
    let reason = if state
        .city(destination)
        .is_none_or(|city| city.owner_player_id() != unit.owner_player_id())
    {
        Some(BypassStopReason::AnchorLost)
    } else {
        hazard(state, context, unit, path, state.fog_of_war())
    };
    record(state, ready, path, *endpoint, reason)
}

pub(super) fn record(
    state: &GameState,
    worker: Unit,
    path: &[HexCoord],
    endpoint: HexCoord,
    reason: Option<BypassStopReason>,
) -> Unit {
    // Another crew may have completed the corridor during settlement.
    if path
        .iter()
        .all(|&hex| traversable_link(state, &worker, hex))
    {
        return worker;
    }
    worker.with_bypass_stop(BypassStop {
        endpoint,
        reason: reason.unwrap_or(BypassStopReason::RouteUnavailable),
    })
}

pub(in crate::worker) fn hazard(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    path: &[HexCoord],
    fog: &FogOfWarState,
) -> Option<BypassStopReason> {
    let owner = unit.owner_player_id();
    // Check sight before looking up occupancy. A hidden hostile unit must
    // neither change the reason nor leak a blockade.
    if path
        .iter()
        .any(|&hex| fog.visibility(owner, hex) != FogVisibility::Visible)
    {
        return Some(BypassStopReason::LostSight);
    }
    for &hex in path {
        if state
            .units_at(hex)
            .any(|occupant| occupant.id() != unit.id())
        {
            if state
                .transport_network()
                .at(hex)
                .is_some_and(|road| road.is_operational() && road.built_by_player_id() == owner)
                && visible_blockader(state, owner, context.ruleset(), hex)
            {
                return Some(BypassStopReason::Blockade);
            }
            return Some(BypassStopReason::Occupied);
        }
    }
    threatened_after_move(state, context, unit, path, fog).then_some(BypassStopReason::EnemyRange)
}

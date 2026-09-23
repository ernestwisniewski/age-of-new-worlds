use aonw_domain::{HexCoord, MovementUnits, UnitId};

use crate::SessionStamp;

/// One reachable tile.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct ReachableTileView {
    /// Tile coordinate.
    pub coordinate: HexCoord,
    /// Fixed-point path cost.
    pub cost: MovementUnits,
    /// Whether entering consumes the remaining current-turn movement.
    pub exhausts_movement: bool,
}

/// Reachable-overlay response.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ReachableResult {
    /// Version and authoritative identity metadata.
    pub stamp: SessionStamp,
    /// Queried unit.
    pub unit_id: UnitId,
    /// Movement available at query time.
    pub available_movement: MovementUnits,
    /// Whether a new manual targeting session may start.
    pub can_start_targeting: bool,
    /// Whether an existing manual targeting session may continue.
    pub can_retain_targeting: bool,
    /// Stable row-major reachable tiles.
    pub tiles: Box<[ReachableTileView]>,
}

/// One route step including the zero-cost origin.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct MovementStepView {
    /// Step coordinate.
    pub coordinate: HexCoord,
    /// Entry cost.
    pub enter_cost: MovementUnits,
    /// Cumulative route cost.
    pub cumulative_cost: MovementUnits,
}

/// Route-preview response.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct RoutePlanResult {
    /// Version and authoritative identity metadata.
    pub stamp: SessionStamp,
    /// Queried unit.
    pub unit_id: UnitId,
    /// Requested target.
    pub target: HexCoord,
    /// Planned destination, which can be an approach coordinate.
    pub destination: HexCoord,
    /// Total complete-route cost.
    pub total_cost: MovementUnits,
    /// Current-turn movement available.
    pub available_movement: MovementUnits,
    /// Current-turn movement remaining after the executable prefix.
    pub remaining_movement: MovementUnits,
    /// Calendar turns needed by the complete route.
    pub estimated_turns: u32,
    /// Calendar turn of each step, including origin turn one.
    pub step_turns: Box<[u32]>,
    /// Destination-step indices of recipient-known operational road edges.
    pub road_step_indices: Box<[u32]>,
    /// Ordered route including the origin.
    pub steps: Box<[MovementStepView]>,
}

use super::{ReachableRequest, RoutePlanRequest, RuntimeQueryResult};
use crate::{RuntimeError, session::Session};
use aonw_engine::{
    GameEngine, GameQuery, MovementSearchWorkspace, QueryResult, ReachableMovementQuery,
    TerrainMovementQuery,
};

pub(super) fn dispatch_route(
    session: &Session,
    request: &RoutePlanRequest,
    workspace: &mut MovementSearchWorkspace,
) -> Result<RuntimeQueryResult, RuntimeError> {
    let result = GameEngine::query_with_workspace(
        session.state(),
        session.context(),
        GameQuery::PlanRoute(TerrainMovementQuery::new(
            request.expected_revision,
            &request.unit_id,
            request.target,
        )),
        workspace,
    )
    .map_err(RuntimeError::Query)?;
    let QueryResult::Route(result) = result else {
        unreachable!("route query returns route response")
    };
    Ok(RuntimeQueryResult::RoutePlan(RoutePlanResult {
        stamp: session.stamp(),
        unit_id: result.unit_id().clone(),
        target: result.target(),
        destination: result.destination(),
        total_cost: result.total_cost(),
        available_movement: result.available_movement(),
        remaining_movement: result.remaining_movement(),
        estimated_turns: result.estimated_turns(),
        step_turns: result.step_turns().collect(),
        road_step_indices: result.road_step_indices().collect(),
        steps: result
            .steps()
            .iter()
            .map(|step| MovementStepView {
                coordinate: step.coordinate(),
                enter_cost: step.enter_cost(),
                cumulative_cost: step.cumulative_cost(),
            })
            .collect(),
    }))
}

pub(super) fn dispatch_reachable(
    session: &Session,
    request: &ReachableRequest,
    workspace: &mut MovementSearchWorkspace,
) -> Result<RuntimeQueryResult, RuntimeError> {
    let result = GameEngine::query_with_workspace(
        session.state(),
        session.context(),
        GameQuery::Reachable(ReachableMovementQuery::new(
            request.expected_revision,
            &request.unit_id,
        )),
        workspace,
    )
    .map_err(RuntimeError::Query)?;
    let QueryResult::Reachable(result) = result else {
        unreachable!("reachable query returns reachable response")
    };
    Ok(RuntimeQueryResult::Reachable(ReachableResult {
        stamp: session.stamp(),
        unit_id: result.unit_id().clone(),
        available_movement: result.available_movement(),
        can_start_targeting: result.can_start_targeting(),
        can_retain_targeting: result.can_retain_targeting(),
        tiles: result
            .tiles()
            .iter()
            .map(|tile| ReachableTileView {
                coordinate: tile.coordinate(),
                cost: tile.cost(),
                exhausts_movement: tile.exhausts_movement(),
            })
            .collect(),
    }))
}

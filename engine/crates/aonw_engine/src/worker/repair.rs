//! Route a ready worker to damaged infrastructure using the owner's visible map.
use std::cmp::Reverse;
use std::collections::{BTreeMap, BTreeSet, VecDeque};

use aonw_domain::{
    BypassStop, BypassStopReason, FogVisibility, GameState, HexCoord, TransportCondition, Unit,
    UnitKind, UnitMovementDomain, WorkerJob,
};

use super::road_execution::{move_step, release, stop::hazard};
use super::rules::{WorkerMutation, WorkerRuleError, clear_worker_pending, update_unit};
use crate::movement::{MovementCost, terrain_entry_cost};
use crate::road_network::foreign_territory;
use crate::unit_action::{UnitActionKind, has_cancelable_order, validate_unit_action};
use crate::{CommandRejectionCode, EngineContext, RoadImpact};

const UNAVAILABLE: CommandRejectionCode = CommandRejectionCode::WorkerRoadUnavailable;
const MAX_TILES: usize = 8192;
const MAX_CANDIDATES: usize = 32;

/// A revision-bound repair option, including the benefit at current positions.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct RoadRepairPlan {
    /// Worker position through the owned damaged road, including both ends.
    pub path: Box<[HexCoord]>,
    /// Advances until settlement, or zero for an immediate on-site repair.
    pub turns: u32,
    /// Cities regaining a connection bonus.
    pub cities: u32,
    /// Land combat units regaining supply.
    pub units: u32,
}

pub(super) fn plans(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
) -> Vec<RoadRepairPlan> {
    let owner = unit.owner_player_id();
    if unit.kind() != UnitKind::Worker
        || owner != context.actor_player_id()
        || !context.can_act()
        || !unit.movement_units().is_positive()
        || unit.road_action_spent()
        || has_cancelable_order(state, unit)
        || state
            .combat()
            .intended_attacks()
            .iter()
            .any(|order| order.attacker_unit_id() == unit.id())
    {
        return Vec::new();
    }
    let fog = state.fog_of_war();
    let mut targets: BTreeSet<_> = state
        .transport_network()
        .segments()
        .iter()
        .filter(|road| {
            road.built_by_player_id() == owner
                && !road.is_operational()
                && fog.visibility(owner, road.coordinate()) == FogVisibility::Visible
        })
        .map(aonw_domain::TransportSegment::coordinate)
        .collect();
    if targets.is_empty() {
        return Vec::new();
    }
    let reserved = super::planner_support::reserved_coordinates(state, unit);
    targets.retain(|hex| !reserved.contains(hex));
    if targets.is_empty() {
        return Vec::new();
    }
    let threats: Vec<_> = super::road_planning::threats(state, context, unit, fog).collect();
    let open = |hex: HexCoord| {
        fog.visibility(owner, hex) == FogVisibility::Visible
            && !reserved.contains(&hex)
            && !threats
                .iter()
                .any(|&(enemy, range)| enemy.distance_to(hex) <= u64::from(range))
            && !state.units_at(hex).any(|other| other.id() != unit.id())
            && traversable(state, context, unit, hex)
    };
    let mut offers = Vec::new();
    let start = unit.position();
    if !open(start) {
        return offers;
    }
    let mut queue = VecDeque::from([(start, 0_u32)]);
    let mut previous = BTreeMap::from([(start, start)]);
    while let Some((hex, turns)) = queue.pop_front() {
        if targets.remove(&hex) {
            let mut path = vec![hex];
            let mut cursor = hex;
            while cursor != start {
                cursor = previous[&cursor];
                path.push(cursor);
            }
            path.reverse();
            let RoadImpact { cities, units } = RoadImpact::repair(state, context, hex);
            offers.push(RoadRepairPlan {
                path: path.into(),
                turns,
                cities,
                units,
            });
            if targets.is_empty() || offers.len() == MAX_CANDIDATES {
                break;
            }
        }
        if turns >= 1199 {
            continue;
        }
        for next in hex.neighbors() {
            if previous.len() < MAX_TILES
                && !previous.contains_key(&next)
                && context.map().tile_at(next).is_some()
                && open(next)
            {
                previous.insert(next, hex);
                queue.push_back((next, turns + 1));
            }
        }
    }
    shortlist(offers)
}

// Order by military benefit, but preserve the fastest and best economic
// choices even if eight supply-heavy jobs would otherwise crowd them out.
fn shortlist(mut offers: Vec<RoadRepairPlan>) -> Vec<RoadRepairPlan> {
    const LIMIT: usize = 8;
    offers.sort_by_key(|offer| {
        (
            Reverse(offer.units),
            Reverse(offer.cities),
            offer.turns,
            offer.path.last().copied(),
        )
    });
    if offers.len() > LIMIT {
        // The stable military order breaks economic and travel-time ties.
        let fastest = offers
            .iter()
            .min_by_key(|offer| offer.turns)
            .and_then(|offer| offer.path.last())
            .copied();
        let economic = offers
            .iter()
            .min_by_key(|offer| Reverse(offer.cities))
            .and_then(|offer| offer.path.last())
            .copied();
        let mut excess = offers.len() - LIMIT;
        for index in (0..offers.len()).rev() {
            if excess == 0 {
                break;
            }
            let target = offers[index].path.last().copied();
            if target != fastest && target != economic {
                offers.remove(index);
                excess -= 1;
            }
        }
    }
    offers
}

fn traversable(state: &GameState, context: EngineContext<'_>, unit: &Unit, hex: HexCoord) -> bool {
    let owner = unit.owner_player_id();
    !foreign_territory(state, owner, hex)
        && state
            .city_at(hex)
            .is_none_or(|city| city.owner_player_id() == owner)
        && context.map().tile_at(hex).is_some_and(|tile| {
            matches!(
                terrain_entry_cost(tile, UnitMovementDomain::Land),
                MovementCost::Passable(_)
            )
        })
}

pub(super) fn begin(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    endpoint: HexCoord,
) -> Result<WorkerMutation, WorkerRuleError> {
    // Recompute exactly the offered options. Clients cannot submit a path.
    let plan = plans(state, context, unit)
        .into_iter()
        .find(|plan| plan.path.last() == Some(&endpoint))
        .ok_or(UNAVAILABLE)?;
    if plan.turns == 0 {
        validate_unit_action(
            state,
            context,
            unit,
            UnitActionKind::Road(TransportCondition::Operational),
        )
        .map_err(|_| UNAVAILABLE)?;
        let WorkerMutation::Update(mut update) = update_unit(
            state,
            unit.after_road_action(),
            clear_worker_pending(state, unit),
        )?;
        update
            .infrastructure
            .set_road_condition(endpoint, TransportCondition::Operational)
            .map_err(|_| UNAVAILABLE)?;
        return Ok(WorkerMutation::Update(update));
    }
    travel(state, context, unit, &plan.path, plan.turns)
}

pub(super) fn safe(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    path: &[HexCoord],
) -> bool {
    hazard(state, context, unit, path, state.fog_of_war()).is_none()
        && path.first() == Some(&unit.position())
        && path
            .last()
            .and_then(|hex| state.transport_network().at(*hex))
            .is_some_and(|road| {
                road.built_by_player_id() == unit.owner_player_id() && !road.is_operational()
            })
        && path
            .iter()
            .all(|&hex| traversable(state, context, unit, hex))
}

pub(super) fn advance(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    path: &[HexCoord],
    total_turns: u32,
) -> Result<WorkerMutation, WorkerRuleError> {
    if !safe(state, context, unit, path) || path.len() < 2 {
        return Err(UNAVAILABLE.into());
    }
    travel(state, context, &release(unit, context), path, total_turns)
}

fn travel(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    path: &[HexCoord],
    total_turns: u32,
) -> Result<WorkerMutation, WorkerRuleError> {
    let remaining_turns = u32::try_from(path.len().saturating_sub(1)).map_err(|_| UNAVAILABLE)?;
    move_step(state, context, unit, path, |context, moved, fog, suffix| {
        if let Some(reason) = hazard(state, context, moved, suffix, fog) {
            return interrupt(moved.clone(), suffix, reason);
        }
        moved.after_worker_job_started(WorkerJob::RoadRepair {
            target: moved.position(),
            path: suffix.into(),
            remaining_turns,
            total_turns,
        })
    })
}

pub(super) fn stopped(
    state: &GameState,
    context: EngineContext<'_>,
    worker: Unit,
    path: &[HexCoord],
) -> Unit {
    // If someone finished the owner's repair, there is nothing to retry.
    if path
        .last()
        .and_then(|hex| state.transport_network().at(*hex))
        .is_some_and(|road| {
            road.built_by_player_id() == worker.owner_player_id() && road.is_operational()
        })
    {
        return worker;
    }
    let reason = hazard(state, context, &worker, path, state.fog_of_war())
        .unwrap_or(BypassStopReason::RouteUnavailable);
    interrupt(worker, path, reason)
}

fn interrupt(worker: Unit, path: &[HexCoord], reason: BypassStopReason) -> Unit {
    let Some(&endpoint) = path.last() else {
        return worker;
    };
    worker.with_repair_stop(BypassStop { endpoint, reason })
}

#[test]
fn repair_shortlist_keeps_best_results_for_all_three_priorities() {
    let candidate = |col, units, cities, turns| RoadRepairPlan {
        path: Box::new([HexCoord::new(col, 0)]),
        units,
        cities,
        turns,
    };
    let mut offers: Vec<_> = (0..10).map(|col| candidate(col, 5, 1, 2)).collect();
    offers.push(candidate(10, 0, 3, 5));
    offers.push(candidate(11, 0, 0, 1));
    let expected = shortlist(offers.clone());
    offers.reverse();
    assert_eq!(expected, shortlist(offers));
    let sites: Vec<_> = expected.iter().map(|plan| plan.path[0]).collect();
    assert_eq!(
        sites,
        [0, 1, 2, 3, 4, 5, 10, 11].map(|col| HexCoord::new(col, 0))
    );
}

//! Reconnect a visibly interrupted road without sending a worker into combat.

use std::cmp::Reverse;
use std::collections::{BTreeMap, BTreeSet};

use aonw_domain::{CityId, FogVisibility, GameState, HexCoord, Unit, WorkerJob};

use super::{Board, RoadOptions, RoadPlan, origin_anchor, search};
use crate::EngineContext;
use crate::road_network::{RoadNetwork, RoadStatus};
use crate::{ArmySupplyResolver, ArmySupplyStatus, ROAD_GOLD_PER_CITY, ROAD_SUPPLY_PER_CITY};

const MAX_BYPASSES: usize = 3;

/// Current assessment of the already approved construction route.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct BypassReview {
    /// Most important reason to revisit this worker.
    pub reason: BypassReviewReason,
    /// Remaining nominal duration, including only unfinished work.
    pub turns: u32,
    /// Currently cut units that the approved route would resupply.
    pub restored_units: u32,
    /// Number of missing segments, including a partially built road.
    pub segments: u32,
}

/// Whether to draw the owner's attention to a bypass.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum BypassReviewReason {
    /// Current route still serves the network and no better offer exists.
    OnTrack,
    /// A step is threatened, obstructed or no longer verifiable.
    Unsafe,
    /// The remaining work would no longer undo a visible disruption.
    Unneeded,
    /// A safer eligible route serves more units or costs less.
    BetterRoute,
}

pub(super) fn review(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
) -> Option<RoadOptions> {
    let WorkerJob::RoadPlan {
        destination,
        bypass: Some(_),
        path,
        ..
    } = unit.activity().worker_job()?
    else {
        return None;
    };
    let owner = unit.owner_player_id();
    if owner != context.actor_player_id()
        || !context.can_act()
        || state.fog_of_war().visibility(owner, unit.position()) != FogVisibility::Visible
    {
        return None;
    }
    let (network, anchors) = RoadNetwork::with_anchors(state, owner, context.ruleset());
    let mut board = Board::new(state, context, unit, network, anchors);
    let (turns, segments) = search::remaining(&mut board, path);
    let safe = state
        .city(destination)
        .is_some_and(|city| city.owner_player_id() == owner)
        && path.iter().all(|&hex| {
            board.context.visibility_at(hex) == FogVisibility::Visible && board.tile(hex).is_some()
        });
    let mut review = BypassReview {
        reason: if safe {
            BypassReviewReason::Unneeded
        } else {
            BypassReviewReason::Unsafe
        },
        turns,
        restored_units: 0,
        segments,
    };
    let mut plans = evaluate(&mut board, Some((path, &mut review)));
    plans.retain(|candidate| candidate.path != *path && review.prefers(candidate));
    if review.reason == BypassReviewReason::OnTrack && !plans.is_empty() {
        review.reason = BypassReviewReason::BetterRoute;
    }
    Some(RoadOptions {
        review: Some(review),
        plans,
    })
}

impl BypassReview {
    fn prefers(&self, candidate: &RoadPlan) -> bool {
        self.reason != BypassReviewReason::OnTrack
            || (
                Reverse(candidate.restored_units),
                candidate.turns,
                candidate.build_hexes.len(),
            ) < (
                Reverse(self.restored_units),
                self.turns,
                self.segments as usize,
            )
    }
}

pub(super) fn plans(board: &mut Board<'_>) -> Vec<RoadPlan> {
    evaluate(board, None)
}

fn evaluate(
    board: &mut Board<'_>,
    active: Option<(&[HexCoord], &mut BypassReview)>,
) -> Vec<RoadPlan> {
    let Some(cut) = Disruption::near_worker(board) else {
        return Vec::new();
    };
    let state = board.state;
    let owner = board.unit.owner_player_id();
    let mut resolver = ArmySupplyResolver::new(state, board.context.map(), board.context.ruleset());
    let units: Vec<_> = state
        .units()
        .iter()
        .filter(|unit| {
            unit.owner_player_id() == owner
                && resolver
                    .for_unit(unit)
                    .is_some_and(|s| s.status == ArmySupplyStatus::Cut)
        })
        .collect();
    if let Some((path, review)) = active
        && review.reason != BypassReviewReason::Unsafe
        && review.segments > 0
        && let Some(plan) = cut.forecast(board, path.to_vec(), review.turns, &units, &mut resolver)
    {
        review.reason = BypassReviewReason::OnTrack;
        review.restored_units = plan.restored_units;
    }
    let goals = cut.goals(board, &units);
    let mut plans: Vec<RoadPlan> = Vec::new();
    for (path, turns) in search::bypass_sites(board, goals) {
        let Some(plan) = cut.forecast(board, path, turns, &units, &mut resolver) else {
            continue;
        };
        // Do not suggest extra construction when an earlier stop already
        // restores the same service.
        if !plans.iter().any(|shorter| {
            plan.path.starts_with(&shorter.path)
                && plan.restored_units == shorter.restored_units
                && plan.gold == shorter.gold
        }) {
            plans.push(plan);
        }
    }
    plans.sort_unstable_by_key(|plan| {
        (
            Reverse(plan.restored_units),
            plan.turns,
            plan.build_hexes.len(),
            plan.path.len(),
            plan.bypass,
        )
    });
    plans.truncate(MAX_BYPASSES);
    plans
}

/// Compare the worker's component with the same network without visible
/// blockades. An unrelated road that never reached a city is not a target.
struct Disruption {
    active: BTreeMap<HexCoord, CityId>,
    lost: BTreeSet<HexCoord>,
    blocked: BTreeSet<HexCoord>,
    origin: Option<CityId>,
}

impl Disruption {
    fn near_worker(board: &Board<'_>) -> Option<Self> {
        let owner = board.unit.owner_player_id();
        let start = board.unit.position();
        let open =
            RoadNetwork::anchors_without_blockades(board.state, owner, board.context.ruleset());
        let component = origin_anchor(&open, board.state, start)?;
        let mut active = BTreeMap::new();
        let mut lost = BTreeSet::new();
        let mut blocked = BTreeSet::new();
        for (&hex, id) in &open {
            if id != component {
                continue;
            }
            if let Some(anchor) = board.anchors.get(&hex) {
                active.insert(hex, anchor.clone());
            } else if board.network.status(hex) == Some(RoadStatus::Blockaded) {
                blocked.insert(hex);
            } else if board.state.fog_of_war().visibility(owner, hex) != FogVisibility::Hidden {
                lost.insert(hex);
            }
        }
        let origin = origin_anchor(&active, board.state, start).cloned();
        if origin.is_none()
            && !std::iter::once(start)
                .chain(start.neighbors())
                .any(|hex| lost.contains(&hex))
        {
            return None;
        }
        (!blocked.is_empty()).then_some(Self {
            active,
            lost,
            blocked,
            origin,
        })
    }

    fn goals(&self, board: &Board<'_>, units: &[&Unit]) -> BTreeSet<HexCoord> {
        let mut goals = BTreeSet::new();
        for (&hex, anchor) in &self.active {
            if Some(anchor) != self.origin.as_ref() {
                // Both intercity splits and construction from the isolated end.
                goals.extend(hex.neighbors());
            }
            if !units.is_empty()
                && board.state.city_at(hex).is_some()
                && hex.neighbors().any(|n| self.blocked.contains(&n))
            {
                // A new dispatch road may restore local delivery immediately.
                goals.extend(hex.neighbors());
            }
        }
        if self.origin.is_some() {
            for hex in &self.lost {
                goals.extend(hex.neighbors());
            }
            for unit in units {
                let position = unit.position();
                if std::iter::once(position)
                    .chain(position.neighbors())
                    .any(|hex| self.blocked.contains(&hex) || self.lost.contains(&hex))
                {
                    goals.extend(position.neighbors());
                }
            }
        }
        goals
    }

    fn forecast(
        &self,
        board: &mut Board<'_>,
        path: Vec<HexCoord>,
        turns: u32,
        units: &[&Unit],
        resolver: &mut ArmySupplyResolver<'_>,
    ) -> Option<RoadPlan> {
        let end = *path.last()?;
        let source = self
            .origin
            .as_ref()
            .or_else(|| end.neighbors().find_map(|hex| self.active.get(&hex)))?;
        let mut plan = board.plan(source, path, turns)?;
        let (network, after) = RoadNetwork::after_construction(
            board.state,
            board.unit.owner_player_id(),
            board.context.ruleset(),
            &plan.build_hexes,
        );
        let anchor = after.get(&end)?;
        let restored = units
            .iter()
            .filter(|unit| resolver.supplied_after_construction(unit, &network, &after))
            .count();
        let reconnected = self.lost.iter().any(|hex| after.get(hex) == Some(anchor))
            || self
                .active
                .iter()
                .any(|(hex, before)| before != source && after.get(hex) == Some(anchor));
        if restored == 0 && !reconnected {
            return None;
        }
        let count = i64::try_from(
            network
                .connected_count()
                .checked_sub(board.network.connected_count())?,
        )
        .ok()?;
        plan.bypass = Some(end);
        plan.restored_units = u32::try_from(restored).ok()?;
        plan.gold = count.checked_mul(ROAD_GOLD_PER_CITY)?;
        plan.supply = count.checked_mul(ROAD_SUPPLY_PER_CITY)?;
        Some(plan)
    }
}

pub(crate) mod garrison;

use core::cmp::Ordering;

use aonw_domain::{HexCoord, MovementUnits};
use aonw_local_runtime::{
    LocalRuntime, MoveUnitRequest, PlayerUnitView, PlayerViewSnapshot, ReachableRequest,
    ReachableResult, RuntimeError, RuntimeQuery, RuntimeQueryResult,
};

use crate::PlannedCommand;

/// Units that already received a movement destination during this actor turn.
pub(crate) type MovedUnits = std::collections::BTreeSet<aonw_domain::UnitId>;

#[derive(Clone, Debug, Eq, PartialEq)]
pub(crate) struct MoveCandidate {
    request: MoveUnitRequest,
    // Rank missing targets last. Distances between i32 coordinates cannot
    // reach u64::MAX, so both ranks fit in two words per reachable hex.
    distance_to_post: u64,
    distance_to_known_opponent: u64,
    cost: MovementUnits,
}

impl MoveCandidate {
    pub(crate) fn request(&self) -> &MoveUnitRequest {
        &self.request
    }

    pub(crate) fn into_request(self) -> MoveUnitRequest {
        self.request
    }

    pub(crate) fn into_command(self) -> PlannedCommand {
        PlannedCommand::MoveUnit(self.request)
    }

    pub(crate) const fn distance_to_known_opponent(&self) -> u64 {
        self.distance_to_known_opponent
    }
}

pub(crate) fn legal_move_candidates(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    moved: &MovedUnits,
) -> Result<Vec<MoveCandidate>, RuntimeError> {
    let mut candidates = Vec::new();
    visit_legal_move_candidates(runtime, snapshot, moved, false, |candidate| {
        candidates.push(candidate);
    })?;
    candidates.sort_by(compare_candidates);
    Ok(candidates)
}

pub(crate) fn bounded_tactical_move_candidates(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    moved: &MovedUnits,
    limit: usize,
) -> Result<Vec<MoveCandidate>, RuntimeError> {
    let mut candidates = Vec::with_capacity(limit);
    visit_legal_move_candidates(runtime, snapshot, moved, true, |candidate| {
        let index = candidates
            .binary_search_by(|current| compare_candidates(current, &candidate))
            .unwrap_or_else(core::convert::identity);
        if index < limit {
            candidates.insert(index, candidate);
            if candidates.len() > limit {
                candidates.pop();
            }
        }
    })?;
    Ok(candidates)
}

pub(crate) fn best_move_command(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    moved: &MovedUnits,
) -> Result<Option<PlannedCommand>, RuntimeError> {
    let mut selected: Option<MoveCandidate> = None;
    visit_legal_move_candidates(runtime, snapshot, moved, false, |candidate| {
        if selected
            .as_ref()
            .is_none_or(|current| compare_candidates(&candidate, current).is_lt())
        {
            selected = Some(candidate);
        }
    })?;
    Ok(selected.map(MoveCandidate::into_command))
}

// A manual route change may be legal even when the unit already has orders.
// The planner only chooses new destinations for units that still need one.
pub(crate) fn needs_destination(unit: &PlayerUnitView) -> bool {
    unit.owned_details()
        .is_some_and(|details| details.work() == aonw_engine::UnitWorkState::Ready)
}

fn reachable_tiles(
    runtime: &mut LocalRuntime,
    revision: u64,
    unit: &PlayerUnitView,
) -> Result<Option<ReachableResult>, RuntimeError> {
    let query = RuntimeQuery::Reachable(ReachableRequest {
        expected_revision: revision,
        unit_id: unit.id().clone(),
    });
    match runtime.query(&query) {
        Ok(RuntimeQueryResult::Reachable(result)) => Ok(Some(result)),
        Ok(_) => unreachable!("reachable query returns reachable response"),
        Err(RuntimeError::Query(_)) => Ok(None),
        Err(error) => Err(error),
    }
}

fn visit_legal_move_candidates(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    moved: &MovedUnits,
    tactical_only: bool,
    mut visit: impl FnMut(MoveCandidate),
) -> Result<(), RuntimeError> {
    let recipient = snapshot.recipient_player_id();
    let mut guards = garrison::assignments(snapshot, moved);
    garrison::cover_established_cities(snapshot, moved, &mut guards);
    garrison::cover_recruits(runtime, snapshot, moved, &mut guards)?;
    let threatened = snapshot
        .units()
        .iter()
        .flat_map(PlayerUnitView::threatened_hexes)
        .copied()
        .collect::<std::collections::BTreeSet<_>>();
    let mut known_opponents = snapshot
        .units()
        .iter()
        .filter(|unit| unit.owner_player_id() != recipient)
        .map(|unit| HexCoord::new(unit.col(), unit.row()))
        .collect::<Vec<_>>();
    let cities_only = known_opponents.is_empty();
    known_opponents.extend(
        snapshot
            .cities()
            .iter()
            .filter(|city| city.owner_player_id() != recipient)
            .map(aonw_local_runtime::PlayerCityView::center),
    );
    let revision = snapshot.stamp().revision.get();
    for unit in snapshot.units().iter().filter(|unit| {
        needs_destination(unit)
            && unit.carried_artifact_id().is_none()
            && !moved.contains(unit.id())
            && (!tactical_only || crate::strategy::is_military(unit.kind()))
    }) {
        let origin = HexCoord::new(unit.col(), unit.row());
        let post = guards.get(unit.id()).copied();
        if post == Some(origin) {
            continue;
        }
        let Some(reachable) = reachable_tiles(runtime, revision, unit)? else {
            continue;
        };
        let safe_destination = |tile: &aonw_local_runtime::ReachableTileView| {
            !threatened.contains(&tile.coordinate)
                || (tile.cost < reachable.available_movement
                    && crate::strategy::is_military(unit.kind()))
        };
        let post = post
            .and_then(|center| garrison::reinforcement(snapshot, unit, center))
            .filter(|&center| {
                reachable
                    .tiles
                    .iter()
                    .any(|t| t.coordinate == center && safe_destination(t))
            })
            .or(post);
        let founder = crate::strategy::is_founder(unit);
        for tile in reachable
            .tiles
            .iter()
            .filter(|tile| tile.coordinate != origin)
        {
            if post
                .is_some_and(|city| city.distance_to(tile.coordinate) >= city.distance_to(origin))
            {
                continue;
            }
            // Without a planned site the generic score approaches opponents.
            // A remembered city alone gives no assurance its garrison has left.
            if founder
                && (garrison::under_pressure(snapshot, tile.coordinate)
                    || (cities_only
                        && approaches_hidden_city(
                            snapshot,
                            &known_opponents,
                            origin,
                            tile.coordinate,
                        )))
            {
                continue;
            }
            // Combat is reconsidered after a move. Do not spend the last
            // point entering an exposed hex, or send a civilian into one.
            if !safe_destination(tile) {
                continue;
            }
            visit(MoveCandidate {
                request: MoveUnitRequest {
                    expected_revision: revision,
                    unit_id: unit.id().clone(),
                    target: tile.coordinate,
                },
                distance_to_post: post
                    .map_or(u64::MAX, |center| center.distance_to(tile.coordinate)),
                distance_to_known_opponent: known_opponents
                    .iter()
                    .map(|target| tile.coordinate.distance_to(*target))
                    .min()
                    .unwrap_or(u64::MAX),
                cost: tile.cost,
            });
        }
    }
    Ok(())
}

fn approaches_hidden_city(
    snapshot: &PlayerViewSnapshot,
    cities: &[HexCoord],
    origin: HexCoord,
    target: HexCoord,
) -> bool {
    let fog = snapshot.fog();
    fog.enabled()
        && cities.iter().any(|city| {
            let distance = city.distance_to(target);
            distance <= 2
                && distance < city.distance_to(origin)
                && fog.visible_hexes().binary_search(city).is_err()
        })
}

pub(crate) fn compare_move_requests(left: &MoveUnitRequest, right: &MoveUnitRequest) -> Ordering {
    left.unit_id
        .cmp(&right.unit_id)
        .then_with(|| left.target.cmp(&right.target))
}

fn compare_candidates(left: &MoveCandidate, right: &MoveCandidate) -> Ordering {
    compare_immediate_utility(left, right)
        .then_with(|| compare_move_requests(&left.request, &right.request))
}

fn compare_immediate_utility(left: &MoveCandidate, right: &MoveCandidate) -> Ordering {
    let rank = |candidate: &MoveCandidate| {
        (
            candidate.distance_to_post,
            candidate.distance_to_known_opponent,
            candidate.cost,
        )
    };
    rank(left).cmp(&rank(right))
}

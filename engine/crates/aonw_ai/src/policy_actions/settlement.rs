use aonw_domain::{HexCoord, UnitPosture};
use aonw_local_runtime::{
    CityPlanningRequest, LocalRuntime, MoveUnitRequest, PlayerViewSnapshot, ReachableRequest,
    RuntimeError, RuntimeQuery, RuntimeQueryResult,
};

use super::optional_query;
use crate::{
    PlannedCommand,
    actions::{MovedUnits, needs_destination},
    strategy::is_founder,
};

// Founding at the current position has already been considered. Ask the same
// recipient-safe planning query as the map, then move for this turn only.
pub(super) fn movement(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    moved: &MovedUnits,
) -> Result<Option<PlannedCommand>, RuntimeError> {
    let mut founders = snapshot
        .units()
        .iter()
        .filter(|unit| {
            is_founder(unit)
                && needs_destination(unit)
                && unit.posture() == UnitPosture::Active
                && unit.movement_units() > 0
                && unit.carried_artifact_id().is_none()
                && !moved.contains(unit.id())
        })
        .peekable();
    if founders.peek().is_none() {
        return Ok(None);
    }
    let revision = snapshot.stamp().revision.get();
    let query = RuntimeQuery::CityPlanning(CityPlanningRequest {
        expected_revision: revision,
    });
    let RuntimeQueryResult::CityPlanning { planning, .. } = runtime.query(&query)? else {
        unreachable!("city planning query returns city planning")
    };
    let threatened = |hex| {
        snapshot
            .units()
            .iter()
            .any(|unit| unit.threatened_hexes().contains(&hex))
    };
    let usable = |hex| {
        !threatened(hex)
            && !snapshot
                .units()
                .iter()
                .any(|unit| HexCoord::new(unit.col(), unit.row()) == hex)
    };
    // Only divert a founder for a known, unclaimed first ring. Crowded
    // borders still use local movement and the regular founding query.
    let room_to_grow = |hex: HexCoord| {
        hex.neighbors()
            .all(|neighbor| planning.growth_tiles.binary_search(&neighbor).is_ok())
    };
    let fog = snapshot.fog();
    for unit in founders {
        let origin = HexCoord::new(unit.col(), unit.row());
        let Some(site) = planning
            .city_sites
            .iter()
            .copied()
            .filter(|&hex| room_to_grow(hex) && usable(hex))
            .min_by_key(|&hex| (origin.distance_to(hex), hex))
        else {
            continue;
        };
        let request = RuntimeQuery::Reachable(ReachableRequest {
            expected_revision: revision,
            unit_id: unit.id().clone(),
        });
        let Some(RuntimeQueryResult::Reachable(reachable)) = optional_query(runtime, &request)?
        else {
            continue;
        };
        let next = reachable
            .tiles
            .iter()
            .filter(|tile| {
                !fog.enabled() || fog.visible_hexes().binary_search(&tile.coordinate).is_ok()
            })
            .filter(|tile| !threatened(tile.coordinate))
            .filter(|tile| tile.coordinate.distance_to(site) < origin.distance_to(site))
            .min_by_key(|tile| {
                (
                    tile.coordinate.distance_to(site),
                    tile.cost,
                    tile.coordinate,
                )
            });
        if let Some(tile) = next {
            return Ok(Some(PlannedCommand::MoveUnit(MoveUnitRequest {
                expected_revision: revision,
                unit_id: unit.id().clone(),
                target: tile.coordinate,
            })));
        }
    }
    Ok(None)
}

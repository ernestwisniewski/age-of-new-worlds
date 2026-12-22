use aonw_domain::{HexCoord, UnitPosture};
use aonw_local_runtime::{
    CityPlanningRequest, HexInspectionRequest, LocalRuntime, MoveUnitRequest, PlayerViewSnapshot,
    ReachableRequest, RuntimeError, RuntimeQuery, RuntimeQueryResult,
};

use super::optional_query;
use crate::{
    PlannedCommand,
    actions::{MovedUnits, garrison, needs_destination},
    strategy::is_founder,
};

// Keep the engine's city ranking, but secure some production for the
// capital's first recruits. Only inspect terrain the player has discovered.
pub(super) fn capital_tile(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    options: &aonw_engine::CityFoundingOptions,
) -> Result<Option<HexCoord>, RuntimeError> {
    let fog = snapshot.fog();
    let mut known = options
        .ranked_available_controlled_hexes()
        .iter()
        .copied()
        .filter(|hex| !fog.enabled() || fog.discovered_hexes().binary_search(hex).is_ok())
        .peekable();
    let preferred = known.peek().copied();
    if options.selected_controlled_hexes().is_empty() {
        for coordinate in known {
            let query = RuntimeQuery::HexInspection(HexInspectionRequest {
                expected_revision: snapshot.stamp().revision.get(),
                coordinate,
            });
            if let Some(RuntimeQueryResult::HexInspection { inspection, .. }) =
                optional_query(runtime, &query)?
                && inspection.yield_value.production > 0
            {
                return Ok(Some(coordinate));
            }
        }
    }
    Ok(preferred)
}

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
    // Spent patrols can recover movement before the founder acts again.
    let exposed = |hex| {
        garrison::under_pressure(snapshot, hex)
            || snapshot
                .units()
                .iter()
                .any(|unit| unit.threatened_hexes().contains(&hex))
    };
    let usable = |hex| {
        !exposed(hex)
            && !snapshot
                .units()
                .iter()
                .any(|unit| HexCoord::new(unit.col(), unit.row()) == hex)
    };
    // Aim for a full first ring on longer trips. A settler that could
    // arrive now can accept one missing neighbor instead of wandering.
    let growth_space = |hex: HexCoord| {
        hex.neighbors()
            .filter(|neighbor| planning.growth_tiles.binary_search(neighbor).is_ok())
            .count()
    };
    let fog = snapshot.fog();
    for unit in founders {
        let origin = HexCoord::new(unit.col(), unit.row());
        let mut sites = planning
            .city_sites
            .iter()
            .copied()
            .map(|hex| (hex, growth_space(hex)))
            .filter(|&(hex, space)| space >= 5 && usable(hex))
            .peekable();
        if sites.peek().is_none() {
            continue;
        }
        let request = RuntimeQuery::Reachable(ReachableRequest {
            expected_revision: revision,
            unit_id: unit.id().clone(),
        });
        let Some(RuntimeQueryResult::Reachable(reachable)) = optional_query(runtime, &request)?
        else {
            continue;
        };
        let steps = reachable
            .tiles
            .iter()
            .filter(|tile| {
                !fog.enabled() || fog.visible_hexes().binary_search(&tile.coordinate).is_ok()
            })
            .filter(|tile| !exposed(tile.coordinate))
            .collect::<Vec<_>>();
        // A disclosed site may have no safe approach this turn. Consider
        // other sites before handing the founder to generic movement.
        let Some((site, _)) = sites
            .filter(|&(site, space)| {
                if space == 5 {
                    return steps.iter().any(|tile| tile.coordinate == site);
                }
                steps
                    .iter()
                    .any(|tile| tile.coordinate.distance_to(site) < origin.distance_to(site))
            })
            .min_by_key(|&(hex, space)| (std::cmp::Reverse(space), origin.distance_to(hex), hex))
        else {
            continue;
        };
        let next = steps.into_iter().min_by_key(|tile| {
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

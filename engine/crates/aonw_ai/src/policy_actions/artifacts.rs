use aonw_domain::{HexCoord, UnitKind, UnitPosture};
use aonw_local_runtime::{
    LocalRuntime, MoveUnitRequest, PlayerArtifactLocationView, PlayerUnitView, PlayerViewSnapshot,
    RoutePlanRequest, RuntimeError, RuntimeQuery, RuntimeQueryResult,
};

use super::optional_query;
use crate::{
    PlannedCommand,
    actions::{MovedUnits, garrison, needs_destination},
    strategy::culture,
};

// Between automatic exploration legs a scout can take a specific order
// directly. Never cancel a path or wake an inactive unit to pursue a site.
pub(super) fn available(unit: &PlayerUnitView) -> bool {
    (unit.posture() == UnitPosture::Active && needs_destination(unit))
        || (unit.kind() == UnitKind::Scout
            && unit.posture() == UnitPosture::AutoExploring
            && unit.owned_details().is_some_and(|details| {
                details.queued_path().is_none() && !details.activity().blocks_manual_movement()
            }))
}

pub(super) fn movement(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    moved: &MovedUnits,
) -> Result<Option<PlannedCommand>, RuntimeError> {
    let ready = |unit: &PlayerUnitView| {
        unit.movement_units() > 0 && !moved.contains(unit.id()) && available(unit)
    };
    let collectors = snapshot.units().iter().filter(|unit| {
        (unit.kind() == UnitKind::Scout || unit.carried_artifact_id().is_some()) && ready(unit)
    });
    if snapshot.artifacts().is_empty()
        || (!culture::seeking(snapshot) && collectors.clone().next().is_none())
    {
        return Ok(None);
    }
    let mut stores = snapshot
        .cities()
        .iter()
        .filter(|city| city.owner_player_id() == snapshot.recipient_player_id())
        .filter(|city| {
            !snapshot.artifacts().iter().any(|artifact| {
                matches!(artifact.location(), PlayerArtifactLocationView::Stored(id) if id == city.id())
            })
        })
        .map(aonw_local_runtime::PlayerCityView::center)
        .collect::<Vec<_>>();
    if stores.is_empty() {
        return Ok(None);
    }
    for carrier in collectors
        .clone()
        .filter(|unit| unit.carried_artifact_id().is_some())
    {
        if let Some(command) = route(runtime, snapshot, carrier, &mut stores)? {
            return Ok(Some(command));
        }
        // Normal movement cannot enter an occupied city. Approach first,
        // then let the guard step just one hex aside for the handoff.
        for &center in &stores {
            let Some(guard) = snapshot
                .units()
                .iter()
                .find(|unit| position(unit) == center)
            else {
                continue;
            };
            if !ready(guard) || !garrison::can_redeploy(snapshot, guard) {
                continue;
            }
            let unit = if position(carrier).distance_to(center) == 1 {
                guard
            } else {
                carrier
            };
            let mut ring = center.neighbors().collect::<Vec<_>>();
            if let Some(command) = route(runtime, snapshot, unit, &mut ring)? {
                return Ok(Some(command));
            }
        }
    }

    // Do not divert another scout if every slot already has a collector.
    let collecting = snapshot
        .units()
        .iter()
        .filter(|unit| {
            unit.owned_details().is_some_and(|details| {
                unit.carried_artifact_id().is_some()
                    || details.activity().excavating_artifact_id().is_some()
            })
        })
        .count();
    if collecting >= stores.len() {
        return Ok(None);
    }
    let mut sites = snapshot
        .artifacts()
        .iter()
        .filter_map(|artifact| match artifact.location() {
            PlayerArtifactLocationView::Map(at)
                if culture::useful(snapshot, artifact.artifact_type()) =>
            {
                Some(*at)
            }
            _ => None,
        })
        .collect::<Vec<_>>();
    for scout in collectors.filter(|unit| unit.carried_artifact_id().is_none()) {
        if let Some(command) = route(runtime, snapshot, scout, &mut sites)? {
            return Ok(Some(command));
        }
    }
    if sites.is_empty() || !culture::seeking(snapshot) {
        return Ok(None);
    }
    nearby_soldier(runtime, snapshot, &sites, moved, ready)
}

// A nearby soldier can secure a missing type even without an explorer.
// Keep guards on duty and never start a long military detour.
fn nearby_soldier(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    sites: &[HexCoord],
    moved: &MovedUnits,
    ready: impl Fn(&PlayerUnitView) -> bool,
) -> Result<Option<PlannedCommand>, RuntimeError> {
    let guards = garrison::assignments(snapshot, moved);
    for unit in snapshot.units().iter().filter(|unit| {
        ready(unit) && !guards.contains_key(unit.id()) && garrison::can_redeploy(snapshot, unit)
    }) {
        for &site in sites {
            if position(unit).distance_to(site) == 1
                && let Some(PlannedCommand::MoveUnit(request)) =
                    route(runtime, snapshot, unit, &mut [site])?
                && request.target == site
            {
                return Ok(Some(PlannedCommand::MoveUnit(request)));
            }
        }
    }
    Ok(None)
}

fn position(unit: &PlayerUnitView) -> HexCoord {
    HexCoord::new(unit.col(), unit.row())
}

fn route(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    unit: &PlayerUnitView,
    targets: &mut [HexCoord],
) -> Result<Option<PlannedCommand>, RuntimeError> {
    let origin = position(unit);
    let revision = snapshot.stamp().revision.get();
    let fog = snapshot.fog();
    let safe = |at| {
        (!fog.enabled() || fog.visible_hexes().binary_search(&at).is_ok())
            && !snapshot
                .units()
                .iter()
                .any(|enemy| enemy.threatened_hexes().contains(&at))
    };
    targets.sort_unstable_by_key(|target| (origin.distance_to(*target), *target));
    for &target in targets.iter().filter(|&&at| at != origin && safe(at)) {
        let query = RuntimeQuery::RoutePlan(RoutePlanRequest {
            expected_revision: revision,
            unit_id: unit.id().clone(),
            target,
        });
        let Some(RuntimeQueryResult::RoutePlan(plan)) = optional_query(runtime, &query)? else {
            continue;
        };
        // Re-evaluate the remaining route each turn as threats and storage change.
        if plan.destination != target {
            continue;
        }
        let destination = plan
            .steps
            .iter()
            .zip(plan.step_turns.iter())
            .skip(1)
            .take_while(|(step, turn)| **turn == 1 && safe(step.coordinate))
            .last();
        if let Some((step, _)) = destination {
            return Ok(Some(PlannedCommand::MoveUnit(MoveUnitRequest {
                expected_revision: revision,
                unit_id: unit.id().clone(),
                target: step.coordinate,
            })));
        }
    }
    Ok(None)
}

use aonw_domain::{HexCoord, UnitPosture};
use aonw_local_runtime::{
    LocalRuntime, MoveUnitRequest, PlayerUnitView, PlayerViewSnapshot, ReachableRequest,
    RuntimeError, RuntimeQuery, RuntimeQueryResult, UnitActionOptionsRequest, UnitActionRequest,
};

use super::optional_query;
use crate::{PlannedCommand, actions::MovedUnits, strategy::is_military};

pub(super) fn recovery_command(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    moved: &MovedUnits,
) -> Result<Option<PlannedCommand>, RuntimeError> {
    let revision = snapshot.stamp().revision.get();
    for unit in snapshot
        .units()
        .iter()
        .filter(|unit| needs_recovery_order(unit, moved))
    {
        let request = UnitActionRequest {
            expected_revision: revision,
            unit_id: unit.id().clone(),
        };
        let query = RuntimeQuery::UnitActionOptions(UnitActionOptionsRequest {
            include_supply_map: false,
            expected_revision: revision,
            unit_id: unit.id().clone(),
        });
        let Some(RuntimeQueryResult::UnitActionOptions { options, .. }) =
            optional_query(runtime, &query)?
        else {
            continue;
        };
        if unit.posture() == UnitPosture::Fortified {
            if !options.can_heal && options.can_cancel && options.queued_move.is_none() {
                return Ok(Some(PlannedCommand::CancelUnitAction(request)));
            }
            continue;
        }
        if !options.can_fortify || !options.can_heal || options.has_cancelable_order {
            continue;
        }
        if !moved.contains(unit.id())
            && let Some(target) = retreat_target(runtime, snapshot, unit)?
        {
            return Ok(Some(PlannedCommand::MoveUnit(MoveUnitRequest {
                expected_revision: revision,
                unit_id: unit.id().clone(),
                target,
            })));
        }
        return Ok(Some(PlannedCommand::FortifyUnit(request)));
    }
    Ok(None)
}

fn needs_recovery_order(unit: &PlayerUnitView, moved: &MovedUnits) -> bool {
    let Some(details) = unit.owned_details() else {
        return false;
    };
    if !is_military(unit.kind()) || details.activity().blocks_manual_movement() {
        return false;
    }
    let health = unit.hit_points().zip(unit.maximum_hit_points());
    match unit.posture() {
        // Full health has no stored wound. Keep healing past the initial retreat threshold.
        UnitPosture::Fortified => health.is_none_or(|(hp, max)| hp >= max),
        UnitPosture::Active => {
            health.is_some_and(|(hp, max)| hp <= max / 2)
                && (crate::actions::needs_destination(unit) || moved.contains(unit.id()))
        }
        _ => false,
    }
}

fn retreat_target(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    unit: &PlayerUnitView,
) -> Result<Option<HexCoord>, RuntimeError> {
    let origin = HexCoord::new(unit.col(), unit.row());
    let threatened = |hex| {
        snapshot
            .units()
            .iter()
            .any(|enemy| enemy.threatened_hexes().contains(&hex))
    };
    let city_distance = |hex| {
        snapshot
            .cities()
            .iter()
            .filter(|city| city.owner_player_id() == snapshot.recipient_player_id())
            .map(|city| city.center().distance_to(hex))
            .min()
    };
    // A defender already in its own city should hold its ground.
    if !threatened(origin) || city_distance(origin) == Some(0) {
        return Ok(None);
    }
    let query = RuntimeQuery::Reachable(ReachableRequest {
        expected_revision: snapshot.stamp().revision.get(),
        unit_id: unit.id().clone(),
    });
    let Some(RuntimeQueryResult::Reachable(reachable)) = optional_query(runtime, &query)? else {
        return Ok(None);
    };
    let fog = snapshot.fog();
    Ok(reachable
        .tiles
        .iter()
        .filter(|tile| {
            !fog.enabled() || fog.visible_hexes().binary_search(&tile.coordinate).is_ok()
        })
        .filter(|tile| !threatened(tile.coordinate))
        .min_by_key(|tile| (city_distance(tile.coordinate), tile.cost, tile.coordinate))
        .map(|tile| tile.coordinate))
}

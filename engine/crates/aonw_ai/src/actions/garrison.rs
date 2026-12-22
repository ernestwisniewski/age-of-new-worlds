use std::collections::BTreeMap;

use aonw_domain::{CityProductionTarget, HexCoord, TroopKind, UnitId, UnitKind, UnitPosture};
use aonw_local_runtime::{
    LocalRuntime, PlayerArtifactLocationView, PlayerUnitView, PlayerViewSnapshot,
    ProductionOptionsRequest, RuntimeError, RuntimeQuery, RuntimeQueryResult,
};

use super::{MovedUnits, needs_destination};
use crate::strategy::is_military;

/// A lone city always needs cover. Larger empires keep a mobile reserve
/// until an enemy approaches or a victory depends on holding cities.
pub(crate) fn assignments<'a>(
    snapshot: &'a PlayerViewSnapshot,
    moved: &MovedUnits,
) -> BTreeMap<&'a UnitId, HexCoord> {
    let actor = snapshot.recipient_player_id();
    let mut cities = snapshot
        .cities()
        .iter()
        .filter(|city| city.owner_player_id() == actor)
        .collect::<Vec<_>>();
    if cities.is_empty() {
        // Founding completes at settlement. Cover the occupied site for the
        // rest of the opening round, before it appears in the city list.
        let sites = snapshot.units().iter().filter_map(|unit| {
            let job = unit.owned_details()?.activity().city_founding_job()?;
            Some(job.center())
        });
        return assign_guards(snapshot, moved, sites);
    }
    let only_city = cities.len() == 1;
    let enemies = snapshot
        .units()
        .iter()
        .filter(|unit| unit.owner_player_id() != actor && is_military(unit.kind()))
        .collect::<Vec<_>>();
    let victory = snapshot.victory();
    let hold_land = victory.domination_enabled()
        && victory.domination().iter().any(|progress| {
            progress.player_id() == actor
                && progress.total_passable_hexes() > 0
                && progress.missing_control_hexes() == 0
        });
    let hold_collection = victory.cultural_enabled()
        && victory.own_cultural().unique_stored_artifacts()
            >= victory.cultural_required_artifacts();
    cities.retain(|city| {
        only_city || hold_land || enemies.iter().any(|enemy| threatens(enemy, city.center()))
            || (hold_collection && snapshot.artifacts().iter().any(|artifact| {
                matches!(artifact.location(), PlayerArtifactLocationView::Stored(id) if id == city.id())
            }))
    });
    // Preserve founding order for equal threats, including the first city.
    cities.sort_by_key(|city| {
        (
            !enemies
                .iter()
                .any(|enemy| enemy.threatened_hexes().contains(&city.center())),
            !enemies.iter().any(|enemy| threatens(enemy, city.center())),
            city.origin().map(|(_, index)| index),
            city.id(),
        )
    });
    assign_guards(
        snapshot,
        moved,
        cities
            .into_iter()
            .map(aonw_local_runtime::PlayerCityView::center),
    )
}

// A busy center can push a new settler onto the first ring. Keep nearby
// reserves out of ordinary movement while a patrol can threaten that ring.
// Preserve city assignments and release reserves if they block production.
pub(super) fn cover_recruits<'a>(
    runtime: &mut LocalRuntime,
    snapshot: &'a PlayerViewSnapshot,
    posts: &mut BTreeMap<&'a UnitId, HexCoord>,
) -> Result<(), RuntimeError> {
    let actor = snapshot.recipient_player_id();
    let cities = snapshot
        .cities()
        .iter()
        .filter(|city| city.owner_player_id() == actor);
    if !snapshot.fog().enabled() || cities.clone().count() != 2 {
        return Ok(());
    }
    for city in cities {
        let Some(queue) = city
            .owned_details()
            .and_then(|details| details.production_queue())
        else {
            continue;
        };
        if queue.target() != CityProductionTarget::Unit(UnitKind::Settler)
            || !snapshot.units().iter().any(|enemy| {
                enemy.owner_player_id() != actor
                    && is_military(enemy.kind())
                    && position(enemy).distance_to(city.center()) <= 3
            })
        {
            continue;
        }
        let mut reserves = snapshot
            .units()
            .iter()
            .filter(|unit| position(unit).distance_to(city.center()) == 1 && can_guard(unit))
            .peekable();
        if reserves.peek().is_none() {
            continue;
        }
        if queue.invested_production() > 0 {
            let query = RuntimeQuery::ProductionOptions(ProductionOptionsRequest {
                expected_revision: snapshot.stamp().revision.get(),
                city_id: city.id().clone(),
            });
            let RuntimeQueryResult::ProductionOptions { options, .. } = runtime.query(&query)?
            else {
                unreachable!("production options")
            };
            if options.units().iter().any(|unit| {
                unit.option().target() == queue.target() && unit.option().forecast().spawn_blocked()
            }) {
                continue;
            }
        }
        for unit in reserves {
            posts.entry(unit.id()).or_insert_with(|| position(unit));
        }
    }
    Ok(())
}

fn assign_guards<'a>(
    snapshot: &'a PlayerViewSnapshot,
    moved: &MovedUnits,
    centers: impl IntoIterator<Item = HexCoord>,
) -> BTreeMap<&'a UnitId, HexCoord> {
    let mut posts = BTreeMap::new();
    for center in centers {
        let guard = snapshot
            .units()
            .iter()
            .filter(|unit| can_guard(unit) && !posts.contains_key(unit.id()))
            // A stationary defender still covers its own center. Keep an
            // approaching guard in the pool after its last step this turn
            // so that replanning does not call in every reserve.
            .filter(|unit| {
                position(unit) == center
                    || (unit.posture() == UnitPosture::Active
                        && (needs_destination(unit) || moved.contains(unit.id())))
            })
            .min_by_key(|unit| (position(unit).distance_to(center), unit.id()));
        if let Some(unit) = guard {
            posts.insert(unit.id(), center);
        }
    }
    posts
}

fn threatens(enemy: &PlayerUnitView, center: HexCoord) -> bool {
    position(enemy).distance_to(center) <= 2 || enemy.threatened_hexes().contains(&center)
}

/// Only free a ground unit for artifact duty outside the alert radius.
pub(crate) fn can_redeploy(snapshot: &PlayerViewSnapshot, guard: &PlayerUnitView) -> bool {
    can_guard(guard) && !under_pressure(snapshot, position(guard))
}

pub(crate) fn under_pressure(snapshot: &PlayerViewSnapshot, at: HexCoord) -> bool {
    snapshot.units().iter().any(|unit| {
        unit.owner_player_id() != snapshot.recipient_player_id()
            && is_military(unit.kind())
            && threatens(unit, at)
    })
}

fn can_guard(unit: &PlayerUnitView) -> bool {
    is_military(unit.kind())
        && unit.carried_artifact_id().is_none()
        && !matches!(
            unit.kind(),
            UnitKind::ScoutShip | UnitKind::Warship | UnitKind::ReconPlane
        )
        && unit.owned_details().is_some_and(|details| {
            details.queued_path().is_none()
                && !details.activity().blocks_manual_movement()
                && !details
                    .army()
                    .iter()
                    .any(|troop| troop.kind() == TroopKind::Settler)
        })
}

fn position(unit: &PlayerUnitView) -> HexCoord {
    HexCoord::new(unit.col(), unit.row())
}

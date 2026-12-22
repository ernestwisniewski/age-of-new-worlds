use std::collections::BTreeMap;

use aonw_domain::{CityProductionTarget, HexCoord, TroopKind, UnitId, UnitKind, UnitPosture};
use aonw_local_runtime::{
    HexInspectionRequest, LocalRuntime, MoveUnitRequest, PlayerArtifactLocationView,
    PlayerCityView, PlayerUnitView, PlayerViewSnapshot, ProductionOptionsRequest, RuntimeError,
    RuntimeQuery, RuntimeQueryResult,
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
    cities.retain(|city| {
        only_city
            || hold_land
            || enemies.iter().any(|enemy| threatens(enemy, city.center()))
            || protects_collection(snapshot, city)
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

fn protects_collection(snapshot: &PlayerViewSnapshot, city: &PlayerCityView) -> bool {
    let victory = snapshot.victory();
    victory.cultural_enabled()
        && victory.own_cultural().unique_stored_artifacts()
            >= victory.cultural_required_artifacts()
        && snapshot.artifacts().iter().any(|artifact| {
            matches!(artifact.location(), PlayerArtifactLocationView::Stored(id) if id == city.id())
        })
}

// A fortified defender can be pushed out of a city without losing its
// posture. The normal guard assignment waits for healing to finish.
// Reinforce a breached center before the next attack if no ready guard
// on the ring can take the post.
pub(crate) fn relief(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    moved: &MovedUnits,
) -> Result<Option<MoveUnitRequest>, RuntimeError> {
    let actor = snapshot.recipient_player_id();
    let cities = snapshot
        .cities()
        .iter()
        .filter(|city| city.owner_player_id() == actor);
    if !snapshot.fog().enabled() || cities.clone().count() < 3 {
        return Ok(None);
    }
    for city in cities.clone().filter(|city| city.hit_points().is_some()) {
        let center = city.center();
        let adjacent = |unit: &PlayerUnitView| position(unit).distance_to(center) == 1;
        if snapshot.units().iter().any(|unit| position(unit) == center)
            || !snapshot.units().iter().any(|unit| {
                unit.owner_player_id() != actor && is_military(unit.kind()) && adjacent(unit)
            })
        {
            continue;
        }
        let guards = snapshot.units().iter().filter(|unit| {
            unit.owner_player_id() == actor
                && adjacent(unit)
                && can_guard(unit)
                && !moved.contains(unit.id())
        });
        if guards.clone().any(needs_destination) {
            continue;
        }
        for unit in guards.filter(|unit| {
            unit.posture() == UnitPosture::Fortified
                && unit.hit_points().is_some()
                && !cities.clone().any(|other| other.center() == position(unit))
        }) {
            // Reachable includes restored movement for fortified units.
            // One direct move wakes the guard without a separate cancel.
            let expected_revision = snapshot.stamp().revision.get();
            let Some(reachable) = super::reachable_tiles(runtime, expected_revision, unit)? else {
                continue;
            };
            if reachable.tiles.iter().any(|tile| tile.coordinate == center) {
                return Ok(Some(MoveUnitRequest {
                    expected_revision,
                    unit_id: unit.id().clone(),
                    target: center,
                }));
            }
        }
    }
    Ok(None)
}

fn developing_third_city(snapshot: &PlayerViewSnapshot) -> Option<&PlayerCityView> {
    let actor = snapshot.recipient_player_id();
    let cities = snapshot
        .cities()
        .iter()
        .filter(|c| c.owner_player_id() == actor);
    if !snapshot.fog().enabled()
        || cities.clone().count() != 3
        || cities
            .clone()
            .any(|city| !matches!(city.origin(), Some((Some(owner), _)) if owner == actor))
    {
        return None;
    }
    cities
        .max_by_key(|city| city.origin().map(|(_, index)| index))
        .filter(|city| {
            city.owned_details()
                .is_some_and(|details| details.buildings().is_empty())
        })
}

// An attacker that spent its movement can alert two garrisons. When the
// older city only sees the same patrol at a distance, let its approaching
// reserve cover the exposed settlement if it can get there this turn.
pub(super) fn reinforcement(
    snapshot: &PlayerViewSnapshot,
    unit: &PlayerUnitView,
    post: HexCoord,
) -> Option<HexCoord> {
    let newest = developing_third_city(snapshot)?;
    let center = newest.center();
    if center == post || newest.hit_points().is_none() {
        return None;
    }
    let actor = snapshot.recipient_player_id();
    let mut cities = snapshot
        .cities()
        .iter()
        .filter(|city| city.owner_player_id() == actor);
    let older = cities.clone().find(|city| city.center() == post)?;
    if older.hit_points().is_some()
        || protects_collection(snapshot, older)
        || cities.any(|city| city.center() == position(unit))
    {
        return None;
    }
    if snapshot.units().iter().any(|u| {
        position(u) == center
            || (u.owner_player_id() == actor
                && is_military(u.kind())
                && position(u).distance_to(center) == 1)
    }) {
        return None;
    }
    let mut shared = false;
    for enemy in snapshot
        .units()
        .iter()
        .filter(|u| u.owner_player_id() != actor && is_military(u.kind()) && threatens(u, post))
    {
        if position(enemy).distance_to(post) != 2
            || position(enemy).distance_to(center) != 1
            || enemy.threatened_hexes().contains(&post)
        {
            return None;
        }
        shared = true;
    }
    shared.then_some(center)
}

// While a third settlement has no buildings, avoid abandoning an older
// city between alerts. Keep one local defender in place without recalling
// troops or taking a guard away from a higher priority assignment.
pub(super) fn cover_established_cities<'a>(
    snapshot: &'a PlayerViewSnapshot,
    moved: &MovedUnits,
    posts: &mut BTreeMap<&'a UnitId, HexCoord>,
) {
    let Some(newest) = developing_third_city(snapshot) else {
        return;
    };
    let cities = snapshot
        .cities()
        .iter()
        .filter(|c| c.owner_player_id() == snapshot.recipient_player_id());
    for city in cities.filter(|city| city.id() != newest.id()) {
        let center = city.center();
        if !patrols_on_approach(snapshot, center) {
            continue;
        }
        let guard = snapshot
            .units()
            .iter()
            .filter(|unit| {
                position(unit).distance_to(center) <= 1
                    && can_guard(unit)
                    && needs_destination(unit)
                    && !moved.contains(unit.id())
                    && !posts.contains_key(unit.id())
            })
            .min_by_key(|unit| (position(unit).distance_to(center), unit.id()));
        if let Some(unit) = guard {
            posts.insert(unit.id(), position(unit));
        }
    }
}

fn patrols_on_approach(snapshot: &PlayerViewSnapshot, center: HexCoord) -> bool {
    let mut patrols = 0;
    for enemy in snapshot.units().iter().filter(|unit| {
        unit.owner_player_id() != snapshot.recipient_player_id() && is_military(unit.kind())
    }) {
        match position(enemy).distance_to(center) {
            // At close range ordinary garrison assignments take over.
            0..=2 => return false,
            3 => patrols += 1,
            _ => {}
        }
    }
    patrols >= 2
}

// A busy center can push a new settler onto the first ring. Keep nearby
// reserves out of ordinary movement while a patrol can threaten that ring.
// Preserve city assignments and release reserves if they block production.
pub(super) fn cover_recruits<'a>(
    runtime: &mut LocalRuntime,
    snapshot: &'a PlayerViewSnapshot,
    moved: &MovedUnits,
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
        if queue.invested_production() > 0 {
            let query = RuntimeQuery::ProductionOptions(ProductionOptionsRequest {
                expected_revision: snapshot.stamp().revision.get(),
                city_id: city.id().clone(),
            });
            let RuntimeQueryResult::ProductionOptions { options, .. } = runtime.query(&query)?
            else {
                unreachable!("production options")
            };
            if let Some(unit) = options
                .units()
                .iter()
                .find(|u| u.option().target() == queue.target())
            {
                let forecast = unit.option().forecast();
                if forecast.spawn_blocked() {
                    continue;
                }
                if forecast.estimated_turns() == Some(1) {
                    cover_deployment(runtime, snapshot, city.center(), moved, posts)?;
                }
            }
        }
        let reserves = snapshot
            .units()
            .iter()
            .filter(|unit| position(unit).distance_to(city.center()) == 1 && can_guard(unit));
        for unit in reserves {
            posts.entry(unit.id()).or_insert_with(|| position(unit));
        }
    }
    Ok(())
}

// Keep a defender that already blocks the only two-step line from a
// patrol to the opening. It can still attack or take a regular city post.
fn blocks_approach(snapshot: &PlayerViewSnapshot, at: HexCoord, target: HexCoord) -> bool {
    snapshot.units().iter().any(|enemy| {
        let from = position(enemy);
        enemy.owner_player_id() != snapshot.recipient_player_id()
            && is_military(enemy.kind())
            && from.distance_to(at) == 1
            && from.distance_to(target) == 2
            && !target
                .neighbors()
                .any(|n| n != at && n.distance_to(from) == 1)
    })
}

// A busy center sends production to its first available neighbor. Check
// the next visible land opening too, since an empty lake is no fallback.
fn exposed_opening(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    center: HexCoord,
) -> Result<Option<HexCoord>, RuntimeError> {
    let mut first = None;
    for coordinate in center.neighbors() {
        if snapshot
            .fog()
            .visible_hexes()
            .binary_search(&coordinate)
            .is_err()
            || snapshot.units().iter().any(|u| position(u) == coordinate)
        {
            continue;
        }
        let query = RuntimeQuery::HexInspection(HexInspectionRequest {
            expected_revision: snapshot.stamp().revision.get(),
            coordinate,
        });
        let RuntimeQueryResult::HexInspection { inspection, .. } = runtime.query(&query)? else {
            unreachable!("terrain inspection")
        };
        if !inspection.can_found_city_on_terrain {
            continue;
        }
        if !under_pressure(snapshot, coordinate) {
            return Ok(first);
        }
        if first.is_some() {
            break;
        }
        first = Some(coordinate);
    }
    Ok(None)
}

fn cover_deployment<'a>(
    runtime: &mut LocalRuntime,
    snapshot: &'a PlayerViewSnapshot,
    center: HexCoord,
    moved: &MovedUnits,
    posts: &mut BTreeMap<&'a UnitId, HexCoord>,
) -> Result<(), RuntimeError> {
    if !snapshot.units().iter().any(|u| position(u) == center)
        && !posts.values().any(|&post| post == center)
    {
        return Ok(());
    }
    let Some(target) = exposed_opening(runtime, snapshot, center)? else {
        return Ok(());
    };
    // A reserve outside the ring cannot uncover an earlier deployment
    // tile. Normal movement checks reachability and last-step exposure.
    let reserve = snapshot
        .units()
        .iter()
        .filter(|unit| {
            let at = position(unit);
            at.distance_to(center) == 2
                && at.distance_to(target) == 1
                && needs_destination(unit)
                && !moved.contains(unit.id())
                && can_guard(unit)
                && !posts.contains_key(unit.id())
                && !blocks_approach(snapshot, at, target)
        })
        .min_by_key(|unit| unit.id());
    if let Some(unit) = reserve {
        posts.insert(unit.id(), target);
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

use aonw_domain::{HexCoord, UnitId, UnitPosture};
use aonw_local_runtime::{
    LocalRuntime, MoveUnitRequest, PlayerUnitView, PlayerViewSnapshot, RuntimeError,
};

use super::{can_guard, center_recruit_forecast, position};
use crate::actions::{MovedUnits, needs_destination, reachable_tiles};
use crate::strategy::is_military;

fn exposed(snapshot: &PlayerViewSnapshot, center: HexCoord) -> bool {
    !snapshot.units().iter().any(|unit| position(unit) == center)
        && snapshot.units().iter().any(|unit| {
            unit.owner_player_id() != snapshot.recipient_player_id()
                && is_military(unit.kind())
                && position(unit).distance_to(center) == 1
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
        if !exposed(snapshot, center) {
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
            let Some(reachable) = reachable_tiles(runtime, expected_revision, unit)? else {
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

// A basic warrior can deal four damage. Leave room for one point of
// recovery at settlement when deciding whether to give up a civilian raid.
const CRITICAL_HP: i64 = 3;

pub(crate) fn cover_instead_of_raid(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    attacker: &UnitId,
    moved: &MovedUnits,
) -> Result<Option<MoveUnitRequest>, RuntimeError> {
    if !snapshot.fog().enabled() || moved.contains(attacker) {
        return Ok(None);
    }
    let actor = snapshot.recipient_player_id();
    let cities = snapshot
        .cities()
        .iter()
        .filter(|c| c.owner_player_id() == actor);
    let Some(guard) = snapshot.units().iter().find(|u| u.id() == attacker) else {
        return Ok(None);
    };
    let at = position(guard);
    if !can_guard(guard) || !needs_destination(guard) || cities.clone().any(|c| c.center() == at) {
        return Ok(None);
    }

    let mut posts = cities
        .filter(|city| {
            city.hit_points().is_some_and(|hp| hp <= CRITICAL_HP)
                && at.distance_to(city.center()) == 1
                && exposed(snapshot, city.center())
        })
        .collect::<Vec<_>>();
    if posts.is_empty() {
        return Ok(None);
    }
    posts.sort_by_key(|city| (city.hit_points(), city.id()));
    let expected_revision = snapshot.stamp().revision.get();
    let Some(reach) = reachable_tiles(runtime, expected_revision, guard)? else {
        return Ok(None);
    };
    for city in posts {
        let target = city.center();
        let threatened = snapshot
            .units()
            .iter()
            .any(|u| u.threatened_hexes().contains(&target));
        // Keep the usual movement reserve on a threatened destination.
        if !reach.tiles.iter().any(|tile| {
            tile.coordinate == target && (!threatened || tile.cost < reach.available_movement)
        }) {
            continue;
        }
        // A recruit can occupy the center at settlement, too late to
        // intercept an attack that is still available this round.
        if !threatened
            && center_recruit_forecast(runtime, expected_revision, city)?
                .is_some_and(|f| matches!(f.estimated_turns(), Some(0 | 1)))
        {
            continue;
        }
        return Ok(Some(MoveUnitRequest {
            expected_revision,
            unit_id: attacker.clone(),
            target,
        }));
    }
    Ok(None)
}

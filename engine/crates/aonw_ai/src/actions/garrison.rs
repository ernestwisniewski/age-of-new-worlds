use std::collections::BTreeMap;

use aonw_domain::{HexCoord, TroopKind, UnitId, UnitKind};
use aonw_local_runtime::{PlayerUnitView, PlayerViewSnapshot};

use crate::strategy::is_military;

/// A lone city always needs cover. Larger empires keep a mobile reserve
/// until a visible force approaches a city or can already fire on it.
pub(crate) fn assignments(snapshot: &PlayerViewSnapshot) -> BTreeMap<&UnitId, HexCoord> {
    let actor = snapshot.recipient_player_id();
    let mut cities = snapshot
        .cities()
        .iter()
        .filter(|city| city.owner_player_id() == actor)
        .collect::<Vec<_>>();
    if cities.is_empty() {
        return BTreeMap::new();
    }
    let only_city = cities.len() == 1;
    let enemies = snapshot
        .units()
        .iter()
        .filter(|unit| unit.owner_player_id() != actor && is_military(unit.kind()))
        .collect::<Vec<_>>();
    if enemies.is_empty() && !only_city {
        return BTreeMap::new();
    }
    cities.retain(|city| only_city || enemies.iter().any(|enemy| threatens(enemy, city.center())));
    // Preserve founding order for equal threats, including the first city.
    cities.sort_by_key(|city| {
        (
            !enemies
                .iter()
                .any(|enemy| enemy.threatened_hexes().contains(&city.center())),
            city.origin().map(|(_, index)| index),
            city.id(),
        )
    });
    let mut posts = BTreeMap::new();
    for city in cities {
        let center = city.center();
        let guard = snapshot
            .units()
            .iter()
            .filter(|unit| can_guard(unit) && !posts.contains_key(unit.id()))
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

/// A guard may step aside for a delivery only outside the city's alert radius.
pub(crate) fn can_make_room(snapshot: &PlayerViewSnapshot, guard: &PlayerUnitView) -> bool {
    can_guard(guard)
        && !snapshot.units().iter().any(|unit| {
            unit.owner_player_id() != snapshot.recipient_player_id()
                && is_military(unit.kind())
                && threatens(unit, position(guard))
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

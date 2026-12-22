//! Observe additional settlers before planning and pending city sites after
//! submission. The replay determines whether an order succeeded.

use aonw_domain::{HexCoord, UnitKind};
use aonw_engine::{CanonicalQueryError, CommandRejectionCode as Rejection};
use aonw_local_runtime::{
    CityFoundingOptionsRequest, CityFoundingPreview, CityPlanningRequest, LocalRuntime,
    PlayerUnitView, PlayerViewSnapshot, ReachableRequest, RuntimeError, RuntimeQuery,
    RuntimeQueryResult,
};
use serde_json::{Value, json};

pub(super) fn options(
    runtime: &mut LocalRuntime,
    view: &PlayerViewSnapshot,
    settler: &PlayerUnitView,
) -> Value {
    let expected_revision = view.stamp().revision.get();
    let planning = RuntimeQuery::CityPlanning(CityPlanningRequest { expected_revision });
    let RuntimeQueryResult::CityPlanning { planning, .. } =
        runtime.query(&planning).expect("planning")
    else {
        unreachable!("city planning response")
    };
    let movement = RuntimeQuery::Reachable(ReachableRequest {
        expected_revision,
        unit_id: settler.id().clone(),
    });
    let RuntimeQueryResult::Reachable(reachable) =
        runtime.query(&movement).expect("settler movement")
    else {
        unreachable!("reachable response")
    };
    let origin = HexCoord::new(settler.col(), settler.row());
    let mut sites = Vec::new();
    let mut unthreatened_moves = Vec::new();
    let mut unthreatened_sites = Vec::new();
    let mut full_ring = Vec::new();
    // Measure the current attack overlay separately from the policy's
    // extra caution around patrols. Neither guarantees legal founding.
    for tile in &reachable.tiles {
        let hex = tile.coordinate;
        if hex == origin {
            continue;
        }
        let coordinate = [hex.col(), hex.row()];
        let site = planning.city_sites.binary_search(&hex).is_ok();
        if site {
            sites.push(coordinate);
        }
        if view.fog().visible_hexes().binary_search(&hex).is_ok()
            && !view.units().iter().any(|unit| {
                HexCoord::new(unit.col(), unit.row()) == hex
                    || unit.threatened_hexes().contains(&hex)
            })
        {
            unthreatened_moves.push(coordinate);
            if site {
                unthreatened_sites.push(coordinate);
                // The settlement policy wants all six neighbors known and unclaimed.
                if hex
                    .neighbors()
                    .all(|adjacent| planning.growth_tiles.binary_search(&adjacent).is_ok())
                {
                    full_ring.push(coordinate);
                }
            }
        }
    }
    json!({
        "turn": view.turn(), "unit": settler.id().as_str(),
        "origin": [origin.col(), origin.row()],
        "discovered": view.fog().discovered_hexes().len(),
        "citySites": planning.city_sites.len(),
        "reachableSites": sites, "unthreatenedMoves": unthreatened_moves,
        "unthreatenedSites": unthreatened_sites,
        "unthreatenedFullRingSites": full_ring,
    })
}

pub(super) fn observe(
    runtime: &mut LocalRuntime,
    view: &PlayerViewSnapshot,
    unit: &PlayerUnitView,
) -> Value {
    let origin = HexCoord::new(unit.col(), unit.row());
    let expected_revision = view.stamp().revision.get();
    // An empty preview is rejected if the engine cannot complete a connected draft.
    let preview = RuntimeQuery::CityFoundingOptions(CityFoundingOptionsRequest {
        expected_revision,
        founder_unit_id: unit.id().clone(),
        draft: Some(CityFoundingPreview {
            selected_controlled_hexes: Box::default(),
            toggle: None,
        }),
    });
    let rejection = match runtime.query(&preview) {
        Ok(RuntimeQueryResult::CityFoundingOptions { .. }) => None,
        Err(RuntimeError::Query(CanonicalQueryError::City(
            code @ (Rejection::CitySiteInvalid
            | Rejection::CityCenterOccupied
            | Rejection::CityCenterClaimed
            | Rejection::CityCenterTooClose
            | Rejection::CityControlledHexesInvalid),
        ))) => Some(format!("{code:?}")),
        _ => panic!("unexpected founding preview result"),
    };
    let planning = RuntimeQuery::CityPlanning(CityPlanningRequest { expected_revision });
    let RuntimeQueryResult::CityPlanning { planning, .. } =
        runtime.query(&planning).expect("planning")
    else {
        unreachable!("city planning response")
    };
    let movement = RuntimeQuery::Reachable(ReachableRequest {
        expected_revision,
        unit_id: unit.id().clone(),
    });
    let RuntimeQueryResult::Reachable(reachable) = runtime.query(&movement).expect("movement")
    else {
        unreachable!("reachable response")
    };
    let patrols = view
        .units()
        .iter()
        .filter(|other| {
            other.owner_player_id() != view.recipient_player_id()
                && !matches!(
                    other.kind(),
                    UnitKind::Settler | UnitKind::Merchant | UnitKind::Worker | UnitKind::Scout
                )
        })
        .map(|other| HexCoord::new(other.col(), other.row()))
        .collect::<Vec<_>>();
    let nearest = |hex: HexCoord| patrols.iter().map(|pos| pos.distance_to(hex)).min();
    let exposed = |hex| {
        view.units()
            .iter()
            .any(|other| other.threatened_hexes().contains(&hex))
    };
    // Planning can report sites the settler cannot yet reach. Keep them
    // separate from visible, reachable destinations and from a legal preview.
    let occupied = |hex| {
        view.units()
            .iter()
            .any(|u| HexCoord::new(u.col(), u.row()) == hex)
    };
    let danger = |hex| exposed(hex) || nearest(hex).is_some_and(|distance| distance <= 2);
    let candidates = planning
        .city_sites
        .iter()
        .map(|&hex| {
            let space = hex
                .neighbors()
                .filter(|neighbor| planning.growth_tiles.binary_search(neighbor).is_ok())
                .count();
            json!({
                "at": [hex.col(), hex.row()], "growth": space,
                "distance": origin.distance_to(hex), "occupied": occupied(hex),
                "exposed": danger(hex),
            })
        })
        .collect::<Vec<_>>();
    let mut sites = 0;
    let mut blocked = 0;
    for tile in &reachable.tiles {
        let hex = tile.coordinate;
        if hex == origin
            || planning.city_sites.binary_search(&hex).is_err()
            || (view.fog().enabled() && view.fog().visible_hexes().binary_search(&hex).is_err())
            || occupied(hex)
        {
            continue;
        }
        sites += 1;
        if danger(hex) {
            blocked += 1;
        }
    }
    json!({
        "turn":view.turn(), "unit":unit.id().as_str(), "at":[unit.col(),unit.row()],
        "canFound":rejection.is_none(), "rejection":rejection, "candidates":candidates,
        "discovered":view.fog().discovered_hexes().len(), "underAttack":exposed(origin), "nearestPatrol":nearest(origin),
        "visibleSites":sites, "blockedSites":blocked,
    })
}

// Separate windows by actual founding events. A capture does not advance
// the milestone and an accepted order may be interrupted before settlement.
pub(super) fn split_stops(sample: &mut Value, second: Option<u64>, third: Option<u64>) {
    let Some(stops) = sample["stops"].as_array_mut() else {
        return;
    };
    let mut later = Vec::new();
    for stop in core::mem::take(stops) {
        let turn = stop["turn"].as_u64().expect("stop turn");
        if second.is_some_and(|t| t < turn) {
            if third.is_none_or(|t| turn <= t) {
                later.push(stop);
            }
        } else if turn <= 30 {
            stops.push(stop);
        }
    }
    sample["thirdStops"] = Value::Array(later);
}

// The first planner can still see a pending order after submitting.
// The last planner settles the round immediately, leaving no such window.
pub(super) fn observe_pending(view: &PlayerViewSnapshot, sample: &mut Value) {
    let actor = view.recipient_player_id();
    if view.turn() > 30
        || !sample["pending"].is_null()
        || !view
            .cities()
            .iter()
            .any(|city| city.owner_player_id() == actor)
    {
        return;
    }
    let Some((founder, center)) = view.units().iter().find_map(|unit| {
        let job = unit.owned_details()?.activity().city_founding_job()?;
        Some((unit.id(), job.center()))
    }) else {
        return;
    };
    let enemies = view
        .units()
        .iter()
        .filter(|unit| unit.owner_player_id() != actor)
        .map(|unit| {
            json!({
                "unit":unit.id().as_str(), "at":[unit.col(),unit.row()],
                "movement":unit.movement_units(),
                "threatensCenter":unit.threatened_hexes().contains(&center),
            })
        })
        .collect::<Vec<_>>();
    sample["pending"] = json!({
        "turn":view.turn(), "unit":founder.as_str(), "at":[center.col(),center.row()],
        "visibleEnemies":enemies,
    });
}

#[test]
fn stops_belong_to_the_city_still_pending_at_turn_start() {
    let mut sample = json!({"stops":[{"turn":18},{"turn":19},{"turn":35},{"turn":36}]});
    split_stops(&mut sample, Some(18), Some(35));
    assert_eq!(sample["stops"], json!([{"turn":18}]));
    assert_eq!(sample["thirdStops"], json!([{"turn":19},{"turn":35}]));
    let mut stalled = json!({"stops":[{"turn":30},{"turn":31}]});
    split_stops(&mut stalled, None, None);
    assert_eq!(stalled["stops"], json!([{"turn":30}]));
    assert_eq!(stalled["thirdStops"], json!([]));
}

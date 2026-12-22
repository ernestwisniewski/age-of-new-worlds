//! Observe additional settlers before planning and pending city sites after
//! submission. The replay determines whether an order succeeded.

use aonw_domain::{HexCoord, UnitKind};
use aonw_engine::{
    CanonicalQueryError, CommandRejectionCode as Rejection, TerrainMovementQueryError as Movement,
};
use aonw_local_runtime::{
    CityFoundingOptionsRequest, CityFoundingPreview, CityPlanningRequest, LocalRuntime,
    PlayerUnitView, PlayerViewSnapshot, ReachableRequest, RoutePlanRequest, RuntimeError,
    RuntimeQuery, RuntimeQueryResult,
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

// Count only exact destinations. Report whether any step on this turn's
// part of the route offers a safe visible stopping point.
fn route_to(
    runtime: &mut LocalRuntime,
    request: RoutePlanRequest,
    safe: impl Fn(HexCoord) -> bool,
) -> (Option<u32>, bool) {
    let target = request.target;
    match runtime.query(&RuntimeQuery::RoutePlan(request)) {
        Ok(RuntimeQueryResult::RoutePlan(plan)) if plan.destination == target => {
            let progress = plan
                .steps
                .iter()
                .zip(plan.step_turns.iter())
                .skip(1)
                .take_while(|(_, turn)| **turn == 1)
                .any(|(step, _)| safe(step.coordinate));
            (Some(plan.estimated_turns), progress)
        }
        Ok(RuntimeQueryResult::RoutePlan(_))
        | Err(RuntimeError::Query(CanonicalQueryError::Rejected(
            Movement::TargetOccupied
            | Movement::MovementCapacityInsufficient
            | Movement::PathNotFound,
        ))) => (None, false),
        _ => panic!("unexpected route result"),
    }
}

fn founding_rejection(
    runtime: &mut LocalRuntime,
    expected_revision: u64,
    unit: &PlayerUnitView,
) -> Option<String> {
    // An empty preview is rejected if the engine cannot complete a connected draft.
    let preview = RuntimeQuery::CityFoundingOptions(CityFoundingOptionsRequest {
        expected_revision,
        founder_unit_id: unit.id().clone(),
        draft: Some(CityFoundingPreview {
            selected_controlled_hexes: Box::default(),
            toggle: None,
        }),
    });
    match runtime.query(&preview) {
        Ok(RuntimeQueryResult::CityFoundingOptions { .. }) => None,
        Err(RuntimeError::Query(CanonicalQueryError::City(
            code @ (Rejection::CitySiteInvalid
            | Rejection::CityCenterOccupied
            | Rejection::CityCenterClaimed
            | Rejection::CityCenterTooClose
            | Rejection::CityControlledHexesInvalid),
        ))) => Some(format!("{code:?}")),
        _ => panic!("unexpected founding preview result"),
    }
}

pub(super) fn military(kind: UnitKind) -> bool {
    !matches!(
        kind,
        UnitKind::Settler | UnitKind::Merchant | UnitKind::Worker | UnitKind::Scout
    )
}

fn visible_patrols(view: &PlayerViewSnapshot) -> Vec<HexCoord> {
    view.units()
        .iter()
        .filter(|other| {
            other.owner_player_id() != view.recipient_player_id() && military(other.kind())
        })
        .map(|other| HexCoord::new(other.col(), other.row()))
        .collect()
}

pub(super) fn observe(
    runtime: &mut LocalRuntime,
    view: &PlayerViewSnapshot,
    unit: &PlayerUnitView,
) -> Value {
    let origin = HexCoord::new(unit.col(), unit.row());
    let expected_revision = view.stamp().revision.get();
    let rejection = founding_rejection(runtime, expected_revision, unit);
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
    let patrols = visible_patrols(view);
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
            let (turns, progress) = if occupied(hex) {
                (None, false)
            } else {
                route_to(
                    runtime,
                    RoutePlanRequest {
                        expected_revision,
                        unit_id: unit.id().clone(),
                        target: hex,
                    },
                    |step| {
                        (!view.fog().enabled()
                            || view.fog().visible_hexes().binary_search(&step).is_ok())
                            && !danger(step)
                    },
                )
            };
            json!({
                "routeTurns":turns, "safeStep":progress,
                "at": [hex.col(), hex.row()], "growth": space,
                "distance": origin.distance_to(hex), "occupied": occupied(hex),
                "exposed": danger(hex),
            })
        })
        .collect::<Vec<_>>();
    let mut safe_exits = Vec::new();
    let mut sites = 0;
    let mut blocked = 0;
    for tile in &reachable.tiles {
        let hex = tile.coordinate;
        if hex == origin
            || (view.fog().enabled() && view.fog().visible_hexes().binary_search(&hex).is_err())
            || occupied(hex)
        {
            continue;
        }
        let threatened = danger(hex);
        if !threatened {
            safe_exits.push([hex.col(), hex.row()]);
        }
        if planning.city_sites.binary_search(&hex).is_ok() {
            sites += 1;
            blocked += u32::from(threatened);
        }
    }
    json!({
        "turn":view.turn(), "unit":unit.id().as_str(), "at":[unit.col(),unit.row()],
        "canFound":rejection.is_none(), "rejection":rejection, "candidates":candidates,
        "discovered":view.fog().discovered_hexes().len(), "underAttack":exposed(origin), "nearestPatrol":nearest(origin),
        "safeExits":safe_exits,"patrols":patrols.iter().map(|hex|[hex.col(),hex.row()]).collect::<Vec<_>>(),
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

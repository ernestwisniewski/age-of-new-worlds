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
    let can_found = match runtime.query(&preview) {
        Ok(RuntimeQueryResult::CityFoundingOptions { .. }) => true,
        Err(RuntimeError::Query(CanonicalQueryError::City(
            Rejection::CitySiteInvalid
            | Rejection::CityCenterOccupied
            | Rejection::CityCenterClaimed
            | Rejection::CityCenterTooClose
            | Rejection::CityControlledHexesInvalid,
        ))) => false,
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
    let mut sites = 0;
    let mut blocked = 0;
    for tile in &reachable.tiles {
        let hex = tile.coordinate;
        if hex == origin
            || planning.city_sites.binary_search(&hex).is_err()
            || (view.fog().enabled() && view.fog().visible_hexes().binary_search(&hex).is_err())
            || view
                .units()
                .iter()
                .any(|other| HexCoord::new(other.col(), other.row()) == hex)
        {
            continue;
        }
        sites += 1;
        if exposed(hex) || nearest(hex).is_some_and(|distance| distance <= 2) {
            blocked += 1;
        }
    }
    json!({
        "turn":view.turn(), "unit":unit.id().as_str(), "at":[unit.col(),unit.row()],
        "canFound":can_found, "underAttack":exposed(origin), "nearestPatrol":nearest(origin),
        "visibleSites":sites, "blockedSites":blocked,
    })
}

// The first planner can still see a pending order after submitting.
// The last planner settles the round immediately, leaving no such window.
pub(super) fn observe_pending(view: &PlayerViewSnapshot, sample: &mut Value) {
    let actor = view.recipient_player_id();
    if !sample["pending"].is_null()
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

//! Routes available to distant reserves before the owner's first order.
use aonw_domain::{HexCoord, TroopKind, UnitKind};
use aonw_engine::UnitWorkState;
use aonw_local_runtime::{
    LocalRuntime, PlayerViewSnapshot, RoutePlanRequest, RuntimeError, RuntimeQuery,
    RuntimeQueryResult,
};
use serde_json::{Value, json};

use super::{Opening, STARTER, expansion::military, starter_order};

#[test]
#[ignore = "follow reserves on eighty mirrored Starter worlds"]
fn compare_reinforcements() {
    for worlds in [2900..2940, 3000..3040] {
        starter_order::check_rotations(STARTER, worlds.clone());
        starter_order::compare_orders(STARTER, Opening::SwapSeats, worlds, &[false], true);
    }
}

// Use only the planning player's view. The replay later identifies the
// actual third foundation, including games with captures or missing cities.
pub(super) fn observe(runtime: &mut LocalRuntime, view: &PlayerViewSnapshot) -> Option<Value> {
    let actor = view.recipient_player_id();
    let cities = view
        .cities()
        .iter()
        .filter(|c| c.owner_player_id() == actor);
    if cities.clone().count() != 3 {
        return None;
    }
    let newest = cities.clone().max_by_key(|c| c.origin().map(|(_, i)| i))?;
    let center = newest.center();
    let own = view
        .units()
        .iter()
        .filter(|u| u.owner_player_id() == actor && military(u.kind()));
    if own
        .clone()
        .any(|u| HexCoord::new(u.col(), u.row()).distance_to(center) <= 1)
    {
        return None;
    }
    let nearest = view
        .units()
        .iter()
        .filter(|u| u.owner_player_id() != actor && military(u.kind()))
        .map(|u| HexCoord::new(u.col(), u.row()).distance_to(center))
        .min()?;
    if nearest > 3 {
        return None;
    }
    let mut reserves = Vec::new();
    for unit in own {
        let details = unit.owned_details().expect("owner");
        if details.work() != UnitWorkState::Ready
            || unit.carried_artifact_id().is_some()
            || matches!(
                unit.kind(),
                UnitKind::ScoutShip | UnitKind::Warship | UnitKind::ReconPlane
            )
            || details
                .army()
                .iter()
                .any(|t| t.kind() == TroopKind::Settler)
        {
            continue;
        }
        let at = HexCoord::new(unit.col(), unit.row());
        let post = cities
            .clone()
            .find(|c| c.center() == at)
            .map(|c| c.id().as_str());
        let query = RuntimeQuery::RoutePlan(RoutePlanRequest {
            expected_revision: view.stamp().revision.get(),
            unit_id: unit.id().clone(),
            target: center,
        });
        let turns = match runtime.query(&query) {
            Ok(RuntimeQueryResult::RoutePlan(plan)) if plan.destination == center => {
                Some(plan.estimated_turns)
            }
            Ok(RuntimeQueryResult::RoutePlan(_)) | Err(RuntimeError::Query(_)) => None,
            other => panic!("reserve route {other:?}"),
        };
        reserves.push(json!({"id":unit.id().as_str(),"at":[at.col(),at.row()],
            "distance":at.distance_to(center),"stationed":post,"turns":turns}));
    }
    Some(
        json!({"turn":view.turn(),"city":newest.id().as_str(),"hp":newest.hit_points(),
        "nearestEnemy":nearest,"reserves":reserves}),
    )
}

#[derive(Default)]
pub(super) struct Totals {
    exposed: u32,
    route: u32,
    same_turn: u32,
    arrived: u32,
}

impl Totals {
    pub(super) fn record(&mut self, city: &Value) {
        for sample in city["reinforcements"].as_array().into_iter().flatten() {
            self.exposed += 1;
            let available = sample["reserves"]
                .as_array()
                .expect("reserves")
                .iter()
                .filter(|r| r["stationed"].is_null() && r["turns"].is_number());
            self.route += u32::from(available.clone().next().is_some());
            let mut immediate = available.filter(|r| r["turns"] == 1);
            self.same_turn += u32::from(immediate.clone().next().is_some());
            self.arrived += u32::from(immediate.any(|r| r["id"] == sample["guardAfter"]));
        }
    }

    pub(super) fn report(&self) -> Value {
        json!({"exposed":self.exposed,"route":self.route,"sameTurn":self.same_turn,"arrived":self.arrived})
    }
}

#[test]
fn separate_stationed_guards_and_count_each_opportunity_once() {
    let mut totals = Totals::default();
    totals.record(&json!({"reinforcements":[
        {"reserves":[{"id":"a","turns":1,"stationed":"home"},{"id":"b","turns":null}],"guardAfter":"a"},
        {"reserves":[{"id":"a","turns":2}],"guardAfter":null},
        {"reserves":[{"id":"a","turns":1},{"id":"b","turns":1}],"guardAfter":"b"},
        {"reserves":[{"id":"a","turns":1}],"guardAfter":"b"}
    ]}));
    assert_eq!(
        totals.report(),
        json!({"exposed":4,"route":3,"sameTurn":2,"arrived":1})
    );
}

#[test]
fn a_reserve_can_reach_the_new_city_before_the_second_hit() {
    let (game, _) = super::settler_visibility::survey_duel(
        STARTER,
        2515,
        super::full_matches::Series::Paired {
            opening: Opening::SwapSeats,
            swap_countries: false,
            reverse_order: true,
        },
        true,
    );
    let city = &game.consolidation["player-1"];
    assert_eq!(city["founded"], 38);
    let samples = city["reinforcements"].as_array().expect("opportunities");
    let sample = samples
        .iter()
        .find(|s| s["turn"] == 40)
        .expect("after the first hit");
    assert_eq!(sample["hp"], 13);
    let reserve = sample["reserves"]
        .as_array()
        .expect("reserves")
        .iter()
        .find(|r| r["at"] == json!([2, 5]))
        .expect("approaching guard");
    assert_eq!(reserve["distance"], 3);
    assert_eq!(reserve["turns"], 1);
    assert!(reserve["stationed"].is_null());
    assert_eq!(sample["guardAfter"], reserve["id"]);
    assert!(city["firstCapture"].is_null());
    assert!(city["firstOtherLoss"].is_null());
}

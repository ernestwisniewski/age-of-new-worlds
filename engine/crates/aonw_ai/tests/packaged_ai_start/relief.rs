//! Measure relief from the owner's actual planning opportunity. A city can
//! fall between settlement and this player's first order in the next round.
use aonw_domain::{HexCoord, UnitPosture};
use aonw_local_runtime::{
    LocalRuntime, PlayerUnitView, ReachableRequest, RuntimeError, RuntimeQuery, RuntimeQueryResult,
};
use serde_json::{Value, json};

use super::{Opening, STARTER, expansion, starter_order};

#[test]
#[ignore = "follow damaged cities and their defenders on eighty mirrored Starter worlds"]
fn compare_relief() {
    for worlds in [2700..2740, 2800..2840] {
        starter_order::check_rotations(STARTER, worlds.clone());
        starter_order::compare_orders(STARTER, Opening::SwapSeats, worlds, &[false], true);
    }
}

#[derive(Default)]
pub(super) struct Survey(Vec<(String, Value)>);

impl Survey {
    pub(super) fn observe(
        &mut self,
        runtime: &mut LocalRuntime,
        view: &aonw_local_runtime::PlayerViewSnapshot,
    ) {
        let actor = view.recipient_player_id();
        if let Some(sample) = super::reinforcements::observe(runtime, view) {
            self.0.push((actor.as_str().to_owned(), sample));
        }
        let at = |unit: &PlayerUnitView| HexCoord::new(unit.col(), unit.row());
        for city in view
            .cities()
            .iter()
            .filter(|city| city.owner_player_id() == actor && city.hit_points().is_some())
        {
            let center = city.center();
            if view.units().iter().any(|unit| at(unit) == center) {
                continue;
            }
            let enemies = view
                .units()
                .iter()
                .filter(|unit| unit.owner_player_id() != actor && expansion::military(unit.kind()));
            if !enemies
                .clone()
                .any(|unit| at(unit).distance_to(center) == 1)
            {
                continue;
            }
            let patrols = enemies
                .filter(|unit| at(unit).distance_to(center) <= 3)
                .count();
            let mut guards = Vec::new();
            for guard in view.units().iter().filter(|unit| {
                unit.owner_player_id() == actor
                    && expansion::military(unit.kind())
                    && at(unit).distance_to(center) == 1
            }) {
                let details = guard.owned_details().expect("owner");
                let query = RuntimeQuery::Reachable(ReachableRequest {
                    expected_revision: view.stamp().revision.get(),
                    unit_id: guard.id().clone(),
                });
                let reachable = match runtime.query(&query) {
                    Ok(RuntimeQueryResult::Reachable(result)) => {
                        result.tiles.iter().any(|tile| tile.coordinate == center)
                    }
                    Err(RuntimeError::Query(_)) => false,
                    other => panic!("guard reachability {other:?}"),
                };
                guards.push(json!({
                    "id":guard.id().as_str(), "at":[guard.col(),guard.row()],
                    "fortified":guard.posture()==UnitPosture::Fortified,
                    "ready":details.work()==aonw_engine::UnitWorkState::Ready,
                    "carrying":guard.carried_artifact_id().is_some(),
                    "hp":guard.hit_points(),"reachable":reachable,
                }));
            }
            self.0.push((
                actor.as_str().to_owned(),
                json!({
                    "turn":view.turn(), "city":city.id().as_str(), "hp":city.hit_points(),
                    "patrols":patrols, "guards":guards,
                }),
            ));
        }
    }

    pub(super) fn attach(self, report: &mut Value) {
        for (actor, mut sample) in self.0 {
            let Some(city) = report.get_mut(&actor) else {
                continue;
            };
            let Some(start) = city["founded"].as_u64() else {
                continue;
            };
            let turn = sample["turn"].as_u64().expect("turn");
            if !(start + 1..=start + 10).contains(&turn) {
                continue;
            }
            let field = if sample.get("reserves").is_some() {
                if sample["city"] != city["city"] {
                    continue;
                }
                "reinforcements"
            } else {
                "relief"
            };
            // The loss turn can still contain the original owner's orders.
            // A later recapture or reuse of the ID belongs to another window.
            if sample["city"] == city["city"]
                && city["firstCapture"]
                    .as_u64()
                    .or_else(|| city["destroyed"].as_u64())
                    .is_some_and(|lost| lost < turn)
            {
                continue;
            }
            let round = &city["rounds"][usize::try_from(turn - start).expect("round")];
            if round["settled"] != true {
                continue;
            }
            let end = std::iter::once(&round["third"])
                .chain(round["other"].as_array().expect("cities"))
                .find(|c| c["city"] == sample["city"]);
            sample["guardAfter"] = end.map_or(Value::Null, |c| c["centerGuardId"].clone());
            if city[field].is_null() {
                city[field] = json!([]);
            }
            city[field].as_array_mut().expect("samples").push(sample);
        }
    }
}

#[derive(Default)]
pub(super) struct Totals {
    exposed: u32,
    nearby: u32,
    fortified: u32,
    returned: u32,
}

impl Totals {
    pub(super) fn record(&mut self, city: &Value) {
        for sample in city["relief"].as_array().into_iter().flatten() {
            self.exposed += 1;
            let guards = sample["guards"].as_array().expect("guards");
            self.nearby += u32::from(!guards.is_empty());
            let mut options = guards
                .iter()
                .filter(|g| g["fortified"] == true && g["reachable"] == true);
            self.fortified += u32::from(options.clone().next().is_some());
            self.returned += u32::from(options.any(|g| g["id"] == sample["guardAfter"]));
        }
    }

    pub(super) fn report(&self) -> Value {
        json!({"exposed":self.exposed,"nearby":self.nearby,
               "reachableFortified":self.fortified,"fortifiedAtCenter":self.returned})
    }
}

#[test]
fn count_only_matching_defenders_in_settled_rounds_after_founding() {
    let mut rounds = vec![
        json!({"settled":true,"third":null,
        "other":[{"city":"older","centerGuardId":"guard"}]});
        11
    ];
    rounds[2]["other"][0]["centerGuardId"] = json!("replacement");
    rounds[3]["other"] = json!([]);
    rounds[10]["settled"] = json!(false);
    let mut report = json!({"actor":{"founded":42,"rounds":rounds}});
    let mut survey = Survey::default();
    for turn in [42, 43, 44, 45, 52, 53] {
        survey.0.push((
            "actor".into(),
            json!({
                "turn":turn,"city":"older","guards":[
                    {"id":"guard","fortified":true,"reachable":true},
                    {"id":"replacement","fortified":true,"reachable":false}
                ]
            }),
        ));
    }
    survey.0.push(("other".into(), json!({"turn":43})));
    survey.attach(&mut report);
    assert!(report.get("other").is_none());
    let mut totals = Totals::default();
    totals.record(&report["actor"]);
    assert_eq!(
        totals.report(),
        json!({
            "exposed":3,"nearby":3,"reachableFortified":3,"fortifiedAtCenter":1
        })
    );
}

#[test]
fn keep_the_loss_turn_without_reopening_a_recaptured_or_rebuilt_city() {
    for loss in ["firstCapture", "destroyed"] {
        let mut report = json!({"actor":{"city":"new","founded":42,
            "rounds":[null, {"settled":true,"third":null,"other":[]},
                {"settled":true,"third":null,"other":[]}]}});
        report["actor"][loss] = json!(43);
        let mut survey = Survey::default();
        for (turn, city) in [(43, "new"), (44, "new"), (44, "older")] {
            survey
                .0
                .push(("actor".into(), json!({"turn":turn,"city":city,"guards":[]})));
        }
        survey.attach(&mut report);
        let samples = report["actor"]["relief"]
            .as_array()
            .expect("owner decisions");
        assert_eq!(samples.len(), 2);
        assert_eq!(samples[0]["turn"], 43);
        assert_eq!(samples[1]["city"], "older");
    }
}

fn southern_defense(offset: u64) -> Value {
    let (mut game, _) = super::settler_visibility::survey_duel(
        STARTER,
        offset,
        super::full_matches::Series::Paired {
            opening: Opening::SwapSeats,
            swap_countries: false,
            reverse_order: true,
        },
        true,
    );
    game.consolidation["player-1"].take()
}

#[test]
fn the_original_relief_world_keeps_its_older_centers_guarded_with_army_supply() {
    // At behavior 11 this opening needed relief on turn 66. With supplies
    // the third city is already founded on turn 50, before that attack.
    let city = southern_defense(933);
    assert_eq!(city["founded"], 50);
    assert!(city["firstOtherLoss"].is_null());
    let rounds = city["rounds"].as_array().expect("settled history");
    assert_eq!(rounds.len(), 11);
    for round in rounds {
        let older = round["other"].as_array().expect("older cities");
        assert_eq!(older.len(), 2);
        let post = older
            .iter()
            .find(|c| c["city"] == "city_player-1_1_3")
            .unwrap();
        assert_eq!(post["centerGuard"], true);
        assert!(post["hp"].is_null());
    }
}

#[test]
fn the_retreated_guard_can_reach_the_damaged_center_before_submission() {
    // The same exposed center now needs two successive returns on world 2609.
    let city = southern_defense(1608);
    let opportunities = city["relief"].as_array().expect("owner decisions");
    for (turn, hp, origin) in [(63, 11, [0, 3]), (64, 6, [0, 4])] {
        let sample = opportunities
            .iter()
            .find(|r| r["turn"] == turn && r["city"] == "city_player-1_1_3")
            .expect("relief opportunity");
        assert_eq!(sample["hp"], hp);
        let guard = &sample["guards"][0];
        assert_eq!(guard["at"], json!(origin));
        assert_eq!(guard["hp"], 2);
        assert_eq!(guard["fortified"], true);
        assert_eq!(guard["ready"], false);
        assert_eq!(guard["reachable"], true);
        assert_eq!(sample["guardAfter"], guard["id"]);
    }
    assert_eq!(city["firstOtherLoss"], 65);
}

//! Compare production and completed improvements with actual worker casualties.
use std::collections::BTreeMap;

use serde_json::{Value, json};

use super::{Opening, STARTER, starter_order};

#[test]
#[ignore = "compare worker training sites on eighty mirrored Starter worlds"]
fn compare_workers() {
    for worlds in [3300..3340, 3400..3440] {
        starter_order::check_rotations(STARTER, worlds.clone());
        starter_order::compare_orders(STARTER, Opening::SwapSeats, worlds, &[false], true);
    }
}

#[derive(Default)]
pub(super) struct Workers {
    orders: BTreeMap<String, BTreeMap<String, Vec<u64>>>,
    recruits: BTreeMap<String, BTreeMap<String, Vec<u64>>>,
    improvements: BTreeMap<String, Vec<u64>>,
    roads: BTreeMap<String, Vec<u64>>,
}

impl Workers {
    // A worker can finish after a save or after a different player's
    // submission. Attribute each event independently at the time it occurs.
    pub(super) fn production(&mut self, data: &Value, owner: &str, city: &str, turn: u64) {
        let records = if data["unitType"] == "worker" {
            &mut self.recruits
        } else {
            &mut self.orders
        };
        records
            .entry(owner.to_owned())
            .or_default()
            .entry(city.to_owned())
            .or_default()
            .push(turn);
    }

    pub(super) fn completion(&mut self, event: &Value, owner: &str, turn: u64) {
        let jobs = match event["completion"]["type"].as_str() {
            Some("fieldImprovement") => &mut self.improvements,
            Some("road") => &mut self.roads,
            other => panic!("unexpected worker job {other:?}"),
        };
        jobs.entry(owner.to_owned()).or_default().push(turn);
    }

    pub(super) fn report(&self) -> Value {
        json!({
            "orders": self.orders,
            "recruits": self.recruits,
            "improvements": self.improvements,
            "roads": self.roads,
        })
    }
}

#[test]
fn count_only_accepted_training_and_attribute_work_to_the_worker_after_a_save() {
    let order = |accepted: bool| {
        json!({
            "context": {"actorPlayerId":"owner"},
            "record": {"command":{"type":"startUnitProduction","unit":"worker","cityId":"home"}},
            "result": {"accepted":accepted,"events":[]}
        })
    };
    let settlement = |events: Value| {
        json!({
            "context": {"actorPlayerId":"other"},
            "result": {"accepted":true,"events":events}
        })
    };
    let mut game = super::duel_events::DuelEvents::default();
    let boundary = json!({"type":"allPlayersSubmitted"});
    game.record(&json!({"segments":[{
        "initialState":{"turn":20,"cities":[{"id":"home","ownerPlayerId":"owner"}],"units":[]},
        "entries":[order(false), order(true), settlement(json!([boundary])),
            settlement(json!([boundary, {
                "type":"cityProducedUnit","cityId":"home","unitType":"worker","producedUnitId":"w"
            }]))]
    }]}).to_string());
    // The city has since changed hands. Neither its new owner nor the actor
    // submitting the turn gets credit for the previous owner's worker.
    game.record(
        &json!({"segments":[{
            "initialState":{"turn":22,"cities":[{"id":"home","ownerPlayerId":"other"}],
                "units":[{"id":"w","kind":"worker","ownerPlayerId":"owner"}]},
            "entries":[settlement(json!([boundary, {
                "type":"workerCompletedJob","unitId":"w","completion":{"type":"road"}
            }])),settlement(json!([boundary, {
                "type":"workerCompletedJob","unitId":"w","completion":{"type":"fieldImprovement"}
            }]))]
        }]})
        .to_string(),
    );
    assert_eq!(
        game.workers.report(),
        json!({
            "orders":{"owner":{"home":[20]}}, "recruits":{"owner":{"home":[21]}},
            "roads":{"owner":[22]}, "improvements":{"owner":[23]},
        })
    );
}

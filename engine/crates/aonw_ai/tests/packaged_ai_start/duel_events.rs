//! Milestones from verified simultaneous duel receipts, including across saves.

use std::collections::{BTreeMap, BTreeSet};

use serde_json::Value;

#[derive(Default)]
pub(super) struct DuelEvents {
    pub(super) first_attacker: Option<String>,
    pub(super) first_attack_turn: Option<u64>,
    pub(super) first_attack_killed_settler: bool,
    pub(super) departures: BTreeMap<String, Value>,
    pub(super) first_fortify_turn: Option<u64>,
    pub(super) second_city_turn: BTreeMap<String, u64>,
    pub(super) first_settler_loss_turn: Option<u64>,
    founders: BTreeSet<String>,
}

impl DuelEvents {
    pub(super) fn record(&mut self, replay: &str) {
        let replay: Value = serde_json::from_str(replay).expect("verified replay");
        for segment in replay["segments"].as_array().expect("segments") {
            let initial = &segment["initialState"];
            let mut turn = initial["turn"].as_u64().expect("initial turn");
            let mut settlers = initial["units"]
                .as_array()
                .expect("units")
                .iter()
                .filter(|unit| unit["kind"] == "settler")
                .map(|unit| unit["id"].as_str().expect("settler id"))
                .collect::<BTreeSet<_>>();
            for entry in segment["entries"].as_array().expect("entries") {
                if entry["result"]["accepted"] != true {
                    continue;
                }
                let command = &entry["record"]["command"];
                let first_attack = self.first_attacker.is_none() && command["type"] == "attackHex";
                match command["type"].as_str() {
                    Some("attackHex") if first_attack => {
                        let actor = entry["context"]["actorPlayerId"].as_str().expect("actor");
                        self.first_attacker = Some(actor.to_owned());
                        self.first_attack_turn = Some(turn);
                    }
                    Some("fortifyUnit") => {
                        self.first_fortify_turn.get_or_insert(turn);
                    }
                    _ => {}
                }
                let events = entry["result"]["events"].as_array().expect("events");
                for event in events {
                    match event["type"].as_str() {
                        Some("cityFounded") => {
                            // One submission can settle cities for both players.
                            let owner = event["ownerPlayerId"].as_str().expect("city owner");
                            if !self.founders.insert(owner.to_owned()) {
                                self.second_city_turn
                                    .entry(owner.to_owned())
                                    .or_insert(turn);
                            }
                        }
                        Some("cityProducedUnit") if event["unitType"] == "settler" => {
                            settlers.insert(event["producedUnitId"].as_str().expect("recruit"));
                        }
                        Some("unitMoved")
                            if command["type"] == "moveUnit"
                                && command["unitId"] == event["unitId"] =>
                        {
                            let actor = entry["context"]["actorPlayerId"].as_str().expect("actor");
                            let unit = event["unitId"].as_str().expect("mover");
                            // An accepted route may not actually move until a later turn.
                            // Capture the first executed move after founding, including
                            // its actual endpoint when it spans multiple hexes.
                            if settlers.contains(unit) && self.founders.contains(actor) {
                                self.departures.entry(actor.to_owned()).or_insert_with(|| {
                                    serde_json::json!({
                                        "turn": turn, "unit": unit,
                                        "from": event["from"], "to": event["to"],
                                    })
                                });
                            }
                        }
                        Some("unitKilled") => {
                            let victim = event["subjectUnitId"].as_str().expect("casualty");
                            if settlers.remove(victim) {
                                self.first_settler_loss_turn.get_or_insert(turn);
                                self.first_attack_killed_settler |= first_attack;
                            }
                        }
                        _ => {}
                    }
                }
                // One turnEnded per seat, but a single round boundary.
                if events
                    .iter()
                    .any(|event| event["type"] == "allPlayersSubmitted")
                {
                    turn += 1;
                }
            }
        }
    }
}

#[test]
fn settlement_uses_event_owners_and_counts_a_round_once_across_replay_windows() {
    use serde_json::json;

    let mut opening = DuelEvents::default();
    let window = |turn, entries: Value| {
        json!({"segments": [{
            "initialState": {"turn": turn, "units": []}, "entries": entries,
        }]})
        .to_string()
    };
    let founding = json!({"type": "cityFounded", "ownerPlayerId": "a"});
    opening.record(&window(
        1,
        json!([{
            "context": {"actorPlayerId":"b"},
            "result": {"accepted":true, "events":[founding, {"type":"allPlayersSubmitted"}]}
        }]),
    ));
    opening.record(&window(16, json!([
        {"record":{"command":{"type":"attackHex"}}, "result":{"accepted":false}},
        {"result":{"accepted":true, "events":[
            {"type":"allPlayersSubmitted"}, {"type":"cityProducedUnit","unitType":"settler","producedUnitId":"s"},
            {"type":"turnEnded"}, {"type":"turnEnded"}
        ]}},
        {"context":{"actorPlayerId":"b"}, "record":{"command":{"type":"attackHex"}},
            "result":{"accepted":true,"events":[{"type":"unitKilled","subjectUnitId":"s"}]}},
        {"result":{"accepted":true,"events":[founding]}}
    ])));
    assert_eq!(opening.first_attacker.as_deref(), Some("b"));
    assert_eq!(opening.first_attack_turn, Some(17));
    assert!(opening.first_attack_killed_settler);
    assert_eq!(opening.first_settler_loss_turn, Some(17));
    assert_eq!(opening.second_city_turn["a"], 17);
    assert_eq!(opening.first_fortify_turn, None);
}

#[test]
fn the_first_attack_and_a_later_settler_loss_can_share_a_turn() {
    use serde_json::json;

    let mut opening = DuelEvents::default();
    let step = |at| {
        json!({
            "context": {"actorPlayerId": "a"},
            "record": {"command": {"type": "moveUnit", "unitId": "s"}},
            "result": {"accepted": true, "events": [{
                "type": "unitMoved", "unitId": "s", "from": {"col": at, "row": 0},
                "to": {"col": at + 1, "row": 0}
            }]}
        })
    };
    let attack = |target| {
        json!({
            "context": {"actorPlayerId": "b"},
            "record": {"command": {"type": "attackHex"}},
            "result": {"accepted": true, "events": [{"type":"unitKilled", "subjectUnitId": target}]}
        })
    };
    opening.record(
        &json!({"segments": [{
            "initialState": {"turn": 1, "units": [{"kind":"settler", "id":"s"}]},
            "entries": [step(0), {"result": {"accepted": true, "events": [
                {"type": "cityFounded", "ownerPlayerId": "a"}
            ]}}]
        }, {
            "initialState": {"turn": 12, "units": [{"kind":"settler", "id":"s"}]},
            "entries": [step(2), step(3), attack("warrior"), attack("s")]
        }]})
        .to_string(),
    );
    let departure = &opening.departures["a"];
    assert_eq!(departure["turn"], 12);
    assert_eq!(departure["to"]["col"], 3);
    assert_eq!(opening.first_attack_turn, opening.first_settler_loss_turn);
    assert!(!opening.first_attack_killed_settler);
}

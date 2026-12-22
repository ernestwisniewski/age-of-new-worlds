//! Milestones from verified simultaneous duel receipts, including across saves.

use std::collections::BTreeMap;

use serde_json::{Value, json};

#[path = "duel_events/roster.rs"]
mod roster;

use roster::Roster;

#[derive(Default)]
struct Capital {
    // Drop the link on capture or destruction, but keep the founder's timings.
    city: Option<String>,
    worker_start: Option<u64>,
    worker_finish: Option<u64>,
    settler_start: Option<u64>,
    settler_finish: Option<u64>,
    expansion_founder: Option<String>,
}

#[derive(Default)]
pub(super) struct DuelEvents {
    pub(super) first_attacker: Option<String>,
    pub(super) first_attack_turn: Option<u64>,
    pub(super) first_attack_killed_settler: bool,
    pub(super) departures: BTreeMap<String, Value>,
    pub(super) first_fortify_turn: Option<u64>,
    pub(super) second_founding_order: BTreeMap<String, u64>,
    pub(super) interrupted_founders: BTreeMap<String, u64>,
    pub(super) founder_attackers: BTreeMap<String, String>,
    pub(super) second_city_turn: BTreeMap<String, u64>,
    pub(super) third_city_turn: BTreeMap<String, u64>,
    pub(super) first_settler_loss_turn: Option<u64>,
    pub(super) first_settler_loss_owner: Option<String>,
    pub(super) settler_loss_turns: BTreeMap<String, u64>,
    capitals: BTreeMap<String, Capital>,
    roster: Roster,
}

impl DuelEvents {
    pub(super) fn early_settler_losses(&self) -> Value {
        self.roster.early_settler_losses()
    }

    pub(super) fn capital_production(&self) -> Value {
        self.capitals.iter().map(|(owner, capital)| {
            (owner, json!({
                "workerStart": capital.worker_start, "workerFinish": capital.worker_finish,
                "settlerStart": capital.settler_start, "settlerFinish": capital.settler_finish,
            }))
        }).collect()
    }

    // Exclude missing finishes independently. A lost capital may have
    // trained a worker without ever completing its first settler.
    pub(super) fn completion_gaps(&self) -> (Option<u64>, Option<u64>) {
        let mut capitals = self.capitals.values();
        let (Some(a), Some(b)) = (capitals.next(), capitals.next()) else {
            return (None, None);
        };
        let gap = |a: Option<u64>, b: Option<u64>| Some(a?.abs_diff(b?));
        (
            gap(a.worker_finish, b.worker_finish),
            gap(a.settler_finish, b.settler_finish),
        )
    }

    fn capital_mut(&mut self, city: &Value) -> Option<&mut Capital> {
        let id = city.as_str().expect("city id");
        self.capitals
            .values_mut()
            .find(|capital| capital.city.as_deref() == Some(id))
    }

    fn founding(&mut self, event: &Value, turn: u64) {
        // One submission can settle cities for both players.
        let owner = event["ownerPlayerId"].as_str().expect("city owner");
        if self.second_city_turn.contains_key(owner) {
            self.third_city_turn.entry(owner.to_owned()).or_insert(turn);
        } else if self.capitals.contains_key(owner) {
            self.second_city_turn
                .entry(owner.to_owned())
                .or_insert(turn);
        } else {
            let city = event["cityId"].as_str().expect("capital");
            self.capitals.insert(
                owner.to_owned(),
                Capital {
                    city: Some(city.to_owned()),
                    ..Capital::default()
                },
            );
        }
    }

    // A replacement may reuse a lost unit's ID. Keep the first order and
    // first actual completion per capital, even across save boundaries.
    fn production(&mut self, data: &Value, turn: u64) {
        let Some(capital) = self.capital_mut(&data["cityId"]) else {
            return;
        };
        let time = match (data["unit"].as_str(), data["unitType"].as_str()) {
            (Some("worker"), None) => &mut capital.worker_start,
            (Some("settler"), None) => &mut capital.settler_start,
            (None, Some("worker")) => &mut capital.worker_finish,
            (None, Some("settler")) => &mut capital.settler_finish,
            _ => return,
        };
        time.get_or_insert(turn);
    }

    fn casualty(&mut self, event: &Value, turn: u64, first_attack: bool) {
        let victim = event["subjectUnitId"].as_str().expect("casualty");
        let Some(owner) = self.roster.killed_settler(victim, event, turn) else {
            return;
        };
        // A replacement may reuse an earlier founder's ID.
        if self.second_founding_order.get(&owner) == Some(&turn)
            && self.capitals[&owner].expansion_founder.as_deref() == Some(victim)
        {
            self.interrupted_founders.insert(owner.clone(), turn);
            if let Some(attacker) = event["attackerUnitId"].as_str() {
                self.founder_attackers
                    .insert(owner.clone(), attacker.to_owned());
            }
        }
        self.first_settler_loss_turn.get_or_insert(turn);
        self.first_settler_loss_owner
            .get_or_insert_with(|| owner.clone());
        self.settler_loss_turns.entry(owner).or_insert(turn);
        self.first_attack_killed_settler |= first_attack;
    }

    pub(super) fn record(&mut self, replay: &str) {
        let replay: Value = serde_json::from_str(replay).expect("verified replay");
        for segment in replay["segments"].as_array().expect("segments") {
            let initial = &segment["initialState"];
            let mut turn = initial["turn"].as_u64().expect("initial turn");
            self.roster.resume(initial);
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
                    Some("foundCity") => {
                        let actor = entry["context"]["actorPlayerId"].as_str().expect("actor");
                        if let Some(capital) = self.capitals.get_mut(actor)
                            && capital.expansion_founder.is_none()
                        {
                            let founder = command["founderUnitId"].as_str().expect("founder");
                            capital.expansion_founder = Some(founder.to_owned());
                            self.second_founding_order.insert(actor.to_owned(), turn);
                        }
                    }
                    Some("startUnitProduction") => self.production(command, turn),
                    Some("fortifyUnit") => {
                        self.first_fortify_turn.get_or_insert(turn);
                    }
                    _ => {}
                }
                let events = entry["result"]["events"].as_array().expect("events");
                for event in events {
                    self.roster.update(event, turn);
                    match event["type"].as_str() {
                        Some("cityFounded") => self.founding(event, turn),
                        Some("cityCaptured" | "cityDestroyed") => {
                            if let Some(capital) = self.capital_mut(&event["target"]["cityId"]) {
                                capital.city = None;
                            }
                        }
                        Some("cityProducedUnit") => self.production(event, turn),
                        Some("unitMoved")
                            if command["type"] == "moveUnit"
                                && command["unitId"] == event["unitId"] =>
                        {
                            let actor = entry["context"]["actorPlayerId"].as_str().expect("actor");
                            let unit = event["unitId"].as_str().expect("mover");
                            // An accepted route may not actually move until a later turn.
                            // Capture the first executed move after founding, including
                            // its actual endpoint when it spans multiple hexes.
                            if self.roster.owns_settler(actor, unit)
                                && self.capitals.contains_key(actor)
                            {
                                self.departures.entry(actor.to_owned()).or_insert_with(|| {
                                    serde_json::json!({
                                        "turn": turn, "unit": unit,
                                        "from": event["from"], "to": event["to"],
                                    })
                                });
                            }
                        }
                        Some("unitKilled") => self.casualty(event, turn, first_attack),
                        _ => {}
                    }
                }
                // Completions belong to the turn being settled. A fresh unit
                // usually becomes ready on the next turn. Advance only once.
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

fn window(turn: u64, cities: &[(&str, &str)], entries: &Value) -> String {
    let cities: Vec<_> = cities
        .iter()
        .map(|(id, owner)| json!({"id": id, "ownerPlayerId": owner}))
        .collect();
    json!({"segments":[{"initialState":{"turn":turn,"units":[],"cities":cities}, "entries":entries}]}).to_string()
}

#[test]
fn settlement_uses_event_owners_and_counts_a_round_once_across_replay_windows() {
    let mut opening = DuelEvents::default();
    let founding = json!({"type": "cityFounded", "cityId": "capital", "ownerPlayerId": "a"});
    opening.record(&window(
        1,
        &[],
        &json!([{
            "context": {"actorPlayerId":"b"},
            "result": {"accepted":true, "events":[founding, {"type":"allPlayersSubmitted"}]}
        }]),
    ));
    opening.record(&window(16, &[("capital","a")], &json!([
        {"record":{"command":{"type":"attackHex"}}, "result":{"accepted":false}},
        {"result":{"accepted":true, "events":[
            {"type":"allPlayersSubmitted"}, {"type":"cityProducedUnit","cityId":"capital","unitType":"settler","producedUnitId":"s"},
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
    assert_eq!(opening.first_settler_loss_owner.as_deref(), Some("a"));
    assert_eq!(opening.settler_loss_turns["a"], 17);
    assert_eq!(opening.second_city_turn["a"], 17);
    assert_eq!(opening.first_fortify_turn, None);
    assert!(opening.third_city_turn.is_empty());
    for turn in [32, 45] {
        opening.record(&window(turn, &[], &json!([settle(&json!([founding]))])));
    }
    assert_eq!(opening.second_city_turn["a"], 17);
    assert_eq!(opening.third_city_turn["a"], 32);
}

#[test]
fn the_first_attack_and_a_later_settler_loss_can_share_a_turn() {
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
            "initialState": {"turn": 1, "cities": [], "units": [{"kind":"settler", "id":"s", "ownerPlayerId": "a"}]},
            "entries": [step(0), {"result": {"accepted": true, "events": [
                {"type": "cityFounded", "cityId": "capital", "ownerPlayerId": "a"}
            ]}}]
        }, {
            "initialState": {"turn": 12, "cities": [], "units": [{"kind":"settler", "id":"s", "ownerPlayerId": "a"}]},
            "entries": [step(2), step(3), attack("warrior"), attack("s")]
        }]})
        .to_string(),
    );
    let departure = &opening.departures["a"];
    assert_eq!(departure["turn"], 12);
    assert_eq!(departure["to"]["col"], 3);
    assert_eq!(opening.first_attack_turn, opening.first_settler_loss_turn);
    assert!(!opening.first_attack_killed_settler);
    assert_eq!(opening.first_settler_loss_owner.as_deref(), Some("a"));
}

fn start(city: &str, kind: &str, accepted: bool) -> Value {
    json!({
        "record": {"command": {"type":"startUnitProduction", "cityId":city, "unit":kind}},
        "result": {"accepted":accepted, "events":[]}
    })
}

fn produce(city: &str, kind: &str) -> Value {
    json!({"type":"cityProducedUnit", "cityId":city, "unitType":kind, "producedUnitId":kind})
}

fn settle(events: &Value) -> Value {
    json!({"context": {"actorPlayerId":"b"}, "result": {"accepted":true, "events":events}})
}

fn first_round() -> Value {
    settle(&json!([
        {"type":"cityFounded", "cityId":"a1", "ownerPlayerId":"a"},
        {"type":"cityFounded", "cityId":"b1", "ownerPlayerId":"b"},
        {"type":"allPlayersSubmitted"}
    ]))
}

#[test]
fn capital_timing_uses_the_producing_city_and_counts_each_milestone_once() {
    let mut opening = DuelEvents::default();
    let end = json!({"type":"allPlayersSubmitted"});
    opening.record(&window(1, &[], &json!([
        first_round(),
        start("a1", "worker", true), start("a1", "settler", false),
        settle(&json!([
            end, produce("a1", "worker"), {"type":"cityFounded","cityId":"a2","ownerPlayerId":"a"}
        ])),
        start("a2", "settler", true), start("b1", "settler", true),
        settle(&json!([end, produce("a2", "settler"), produce("b1", "settler")])),
        start("a1", "settler", true)
    ])));
    opening.record(&window(
        7,
        &[("a1", "a")],
        &json!([
            settle(&json!([end, produce("a1", "settler")])),
            start("a1", "settler", true),
            settle(&json!([end, produce("a1", "settler")]))
        ]),
    ));
    assert_eq!(opening.completion_gaps(), (None, Some(4)));
    assert_eq!(
        opening.capital_production(),
        json!({
            "a":{"workerStart":2, "workerFinish":2, "settlerStart":4, "settlerFinish":7},
            "b":{"workerStart":null, "workerFinish":null, "settlerStart":3, "settlerFinish":3}
        })
    );
}

#[test]
fn lost_capitals_do_not_credit_later_production_to_either_player() {
    for loss in ["cityCaptured", "cityDestroyed"] {
        let mut opening = DuelEvents::default();
        opening.record(&window(1, &[], &json!([
            first_round(), start("a1", "worker", true),
            settle(&json!([produce("b1", "warrior"), {"type":loss,"target":{"type":"city","cityId":"a1"},"attackerUnitId":"warrior"}, {"type":"allPlayersSubmitted"}]))
        ])));
        // A later window can contain a captured city or a replacement with the same ID.
        opening.record(&window(
            3,
            &[("a1", "b")],
            &json!([
                start("a1", "settler", true),
                settle(&json!([produce("a1", "worker")]))
            ]),
        ));
        assert_eq!(opening.completion_gaps(), (None, None));
        let times = opening.capital_production();
        assert_eq!(times["a"]["workerStart"], 2);
        for player in ["a", "b"] {
            assert!(times[player]["settlerStart"].is_null());
            assert!(times[player]["workerFinish"].is_null());
        }
    }
}

#[test]
fn the_capturing_army_owns_future_recruits_but_not_existing_settlers() {
    let mut opening = DuelEvents::default();
    let end = json!({"type":"allPlayersSubmitted"});
    let kill = json!({"type":"unitKilled", "subjectUnitId":"settler"});
    opening.record(&window(1, &[], &json!([
        first_round(),
        settle(&json!([produce("a1", "warrior"), produce("b1", "settler"), end])),
        // B submits last. A captures B's city. A later replacement reuses the same ID.
        settle(&json!([
            {"type":"cityCaptured", "target":{"type":"city", "cityId":"b1"}, "attackerUnitId":"warrior"},
            kill, end
        ])),
        settle(&json!([produce("b1", "settler"), end])),
        settle(&json!([kill, end])),
        settle(&json!([produce("b1", "settler"), kill]))
    ])));
    assert_eq!(opening.first_settler_loss_turn, Some(3));
    assert_eq!(opening.first_settler_loss_owner.as_deref(), Some("b"));
    assert_eq!(opening.settler_loss_turns["b"], 3);
    assert_eq!(opening.settler_loss_turns["a"], 5);
}

#[test]
fn a_new_segment_resets_unit_ownership_and_preserves_earlier_losses() {
    let mut opening = DuelEvents::default();
    let kill = settle(&json!([{"type":"unitKilled", "subjectUnitId":"s"}]));
    for (turn, owner) in [(12, "b"), (18, "a"), (23, "b")] {
        opening.record(
            &json!({"segments":[{
                "initialState": {"turn":turn, "cities":[], "units":[
                    {"kind":"settler", "id":"s", "ownerPlayerId":owner}
                ]},
                "entries":[kill]
            }]})
            .to_string(),
        );
    }
    assert_eq!(opening.first_settler_loss_owner.as_deref(), Some("b"));
    assert_eq!(opening.settler_loss_turns["b"], 12);
    assert_eq!(opening.settler_loss_turns["a"], 18);
}

#[test]
fn second_founding_order_tracks_the_first_accepted_attempt_even_if_it_fails() {
    let order = |actor, accepted| {
        json!({
            "context": {"actorPlayerId": actor}, "record":{"command":{"type":"foundCity","founderUnitId":"s"}},
            "result":{"accepted":accepted, "events":[]}
        })
    };
    let mut opening = DuelEvents::default();
    let end = json!({"type":"allPlayersSubmitted"});
    opening.record(&window(
        1,
        &[],
        &json!([
            order("a", true),
            order("b", true),
            first_round(),
            order("a", false),
            order("b", true),
            settle(&json!([end])),
            order("a", true),
            settle(&json!([end])),
            order("a", true),
            settle(&json!([{"type":"cityFounded","cityId":"a2","ownerPlayerId":"a"}, end]))
        ]),
    ));
    assert_eq!(opening.second_founding_order["b"], 2);
    assert_eq!(opening.second_founding_order["a"], 3);
    assert!(!opening.second_city_turn.contains_key("b"));
    assert_eq!(opening.second_city_turn["a"], 4);
}

#[test]
fn only_the_ordered_founders_death_in_the_same_round_interrupts_founding() {
    for (victim, later, interrupted) in [
        ("s", false, true),
        ("other", false, false),
        ("s", true, false),
    ] {
        let mut opening = DuelEvents::default();
        opening.record(&window(
            1,
            &[],
            &json!([first_round(), {
                "context": {"actorPlayerId":"a"},
                "record":{"command":{"type":"foundCity","founderUnitId":"s"}},
                "result":{"accepted":true, "events":[]}
            }]),
        ));
        // A save boundary can fall between accepting the order and resolving combat.
        let turn = if later { 3 } else { 2 };
        opening.record(
            &json!({"segments":[{
                "initialState":{"turn":turn,"cities":[],"units":[
                    {"kind":"settler","id":victim,"ownerPlayerId":"a"}
                ]},
                "entries":[settle(&json!([{"type":"unitKilled","subjectUnitId":victim,"attackerUnitId":"warrior"}]))]
            }]})
            .to_string(),
        );
        assert_eq!(opening.interrupted_founders.contains_key("a"), interrupted);
        assert_eq!(
            opening.founder_attackers.get("a").map(String::as_str),
            interrupted.then_some("warrior")
        );
        assert_eq!(opening.settler_loss_turns["a"], turn);
    }
}

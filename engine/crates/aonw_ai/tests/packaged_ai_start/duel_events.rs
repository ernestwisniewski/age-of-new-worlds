//! Milestones from verified simultaneous duel receipts, including across saves.

use std::collections::{BTreeMap, BTreeSet};

use serde_json::{Value, json};

#[path = "duel_events/consolidation.rs"]
mod consolidation;
#[path = "duel_events/departure.rs"]
mod departure;
#[path = "duel_events/roster.rs"]
mod roster;
#[path = "duel_events/third_expansion.rs"]
mod third_expansion;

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
    pub(super) workers: super::workers::Workers,
    pub(super) outcomes: super::priorities::Outcomes,
    pub(super) priorities: Value,
    pub(super) artifact_deliveries: BTreeMap<String, Vec<u64>>,
    pub(super) deployments: super::initiative::Deployments,
    // A movement and a founding order can share the same turn.
    pub(super) settler_moves: BTreeMap<String, BTreeSet<u64>>,
    pub(super) founding_orders: BTreeMap<String, BTreeSet<u64>>,
    pub(super) claims: BTreeMap<u64, Vec<Value>>,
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
    consolidation: BTreeMap<String, consolidation::City>,
    capitals: BTreeMap<String, Capital>,
    roster: Roster,
    recruits: BTreeMap<String, departure::Recruit>,
    third: BTreeMap<String, third_expansion::Milestones>,
}

impl DuelEvents {
    pub(super) fn third_expansion(&self) -> Value {
        self.third
            .iter()
            .map(|(owner, data)| (owner, data.report()))
            .collect()
    }

    pub(super) fn departures_after_second_city(&self, settlers: &Value) -> Value {
        self.recruits
            .iter()
            .map(|(owner, recruit)| {
                let mut report = recruit.report(&settlers[owner]["thirdStops"]);
                self.deployments.attach(owner, &mut report);
                (owner, report)
            })
            .collect()
    }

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
        let city = event["cityId"].as_str().expect("city");
        if let Some(expansion) = self.third.get_mut(owner) {
            expansion.third_city.get_or_insert_with(|| city.to_owned());
            self.third_city_turn.entry(owner.to_owned()).or_insert(turn);
            self.track_third_city(owner, city, turn);
        } else if self.capitals.contains_key(owner) {
            self.third
                .insert(owner.to_owned(), third_expansion::Milestones::new(city));
            self.second_city_turn
                .entry(owner.to_owned())
                .or_insert(turn);
        } else {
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
        if data["unit"] == "worker" || data["unitType"] == "worker" {
            let city = data["cityId"].as_str().expect("producing city");
            let owner = self.roster.city_owner(city).expect("worker owner");
            self.workers.production(data, owner, city, turn);
            if data["unitType"] == "worker" {
                let id = data["producedUnitId"].as_str().expect("worker");
                self.outcomes.worker_produced(id, city, owner, turn);
            }
        }
        self.third_production(data, turn);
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

    fn founding_order(&mut self, entry: &Value, turn: u64) {
        let actor = entry["context"]["actorPlayerId"].as_str().expect("actor");
        let founder = entry["record"]["command"]["founderUnitId"]
            .as_str()
            .expect("founder");
        if let Some(capital) = self.capitals.get_mut(actor)
            && capital.expansion_founder.is_none()
        {
            capital.expansion_founder = Some(founder.to_owned());
            self.second_founding_order.insert(actor.to_owned(), turn);
        }
        self.founding_orders
            .entry(founder.to_owned())
            .or_default()
            .insert(turn);
        self.third_order(actor, founder, turn);
    }

    fn casualty(&mut self, event: &Value, turn: u64, first_attack: bool) {
        let victim = event["subjectUnitId"].as_str().expect("casualty");
        if let Some(kind) = self.roster.kind(victim) {
            self.outcomes.casualty(victim, kind, turn);
        }
        let Some(owner) = self.roster.killed_settler(victim, event, turn) else {
            return;
        };
        self.third_loss(&owner, victim, event, turn);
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

    fn movement(&mut self, entry: &Value, event: &Value, turn: u64) {
        let unit = event["unitId"].as_str().expect("mover");
        let Some(owner) = self.roster.settler_owner(unit) else {
            return;
        };
        self.settler_moves
            .entry(unit.to_owned())
            .or_default()
            .insert(turn);
        let departure = || {
            json!({
                "turn": turn, "unit": unit, "from": event["from"], "to": event["to"],
            })
        };
        // Queued moves can execute in another player's submission.
        if let Some(data) = self.third.get_mut(owner).filter(|m| m.third_city.is_none()) {
            data.movement.get_or_insert_with(departure);
        }
        // Keep the opening comparison specific to direct move commands.
        let command = &entry["record"]["command"];
        if command["type"] == "moveUnit"
            && command["unitId"] == unit
            && entry["context"]["actorPlayerId"] == owner
            && self.capitals.contains_key(owner)
        {
            self.departures
                .entry(owner.to_owned())
                .or_insert_with(departure);
        }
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
                if let Some(actor) = entry["context"]["actorPlayerId"].as_str() {
                    self.outcomes.accepted_order(actor);
                }
                for (owner, recruit) in &mut self.recruits {
                    recruit.accepted_order(owner, entry, turn);
                }
                let command = &entry["record"]["command"];
                let first_attack = self.first_attacker.is_none() && command["type"] == "attackHex";
                match command["type"].as_str() {
                    Some("attackHex") => {
                        self.outcomes.attack(entry, turn);
                        if first_attack {
                            let actor = entry["context"]["actorPlayerId"].as_str().expect("actor");
                            self.first_attacker = Some(actor.to_owned());
                            self.first_attack_turn = Some(turn);
                        }
                    }
                    Some("foundCity") => self.founding_order(entry, turn),
                    Some("startUnitProduction") => self.production(command, turn),
                    Some("fortifyUnit") => {
                        self.first_fortify_turn.get_or_insert(turn);
                    }
                    _ => {}
                }
                let events = entry["result"]["events"].as_array().expect("events");
                for event in events {
                    for recruit in self.recruits.values_mut() {
                        recruit.observe(event, turn);
                    }
                    self.observe_city(event, turn);
                    self.roster.update(event, turn);
                    match event["type"].as_str() {
                        Some("artifactStored") if event["sourceUnitId"].is_string() => {
                            let owner = event["ownerPlayerId"].as_str().expect("artifact owner");
                            self.artifact_deliveries
                                .entry(owner.to_owned())
                                .or_default()
                                .push(turn);
                        }
                        Some("cityFounded") => self.founding(event, turn),
                        Some("cityClaimedHex") if turn <= 45 => {
                            self.claims.entry(turn).or_default().push(json!({
                                "city":event["cityId"],"at":[event["col"],event["row"]]
                            }));
                        }
                        Some("cityCaptured" | "cityDestroyed") => {
                            if event["type"] == "cityCaptured" {
                                self.outcomes.capture(
                                    event["target"]["cityId"].as_str().expect("city"),
                                    turn,
                                );
                            }
                            if let Some(capital) = self.capital_mut(&event["target"]["cityId"]) {
                                capital.city = None;
                            }
                        }
                        Some("cityProducedUnit") => self.production(event, turn),
                        Some("workerCompletedJob") => {
                            let id = event["unitId"].as_str().expect("worker");
                            let owner = self.roster.unit_owner(id).expect("worker owner");
                            self.workers.completion(event, owner, turn);
                        }
                        Some("unitMoved") => self.movement(entry, event, turn),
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

#[cfg(test)]
#[path = "duel_events/settlement.rs"]
mod settlement;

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

#[cfg(test)]
#[path = "duel_events/tests.rs"]
mod tests;

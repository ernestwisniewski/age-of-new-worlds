use std::collections::BTreeMap;

use serde_json::{Value, json};

#[derive(Default)]
struct Settler {
    // Starting units and detachments have no observed production event.
    production: Option<(String, u64)>,
    moved: bool,
}

struct Unit {
    kind: String,
    owner: String,
    settler: Option<Settler>,
}

#[derive(Default)]
pub(super) struct Roster {
    cities: BTreeMap<String, String>,
    units: BTreeMap<String, Unit>,
    losses: BTreeMap<String, Value>,
}

impl Roster {
    // The segment's initial state determines ownership. Preserve the history
    // of surviving settlers across saves, discarding units missing on reload.
    pub(super) fn resume(&mut self, initial: &Value) {
        self.cities = initial["cities"]
            .as_array()
            .expect("cities")
            .iter()
            .map(|city| {
                (
                    city["id"].as_str().expect("city").to_owned(),
                    city["ownerPlayerId"].as_str().expect("owner").to_owned(),
                )
            })
            .collect();
        let mut previous = std::mem::take(&mut self.units);
        for unit in initial["units"].as_array().expect("units") {
            let id = unit["id"].as_str().expect("unit");
            let owner = unit["ownerPlayerId"].as_str().expect("owner");
            let settler = (unit["kind"] == "settler").then(|| {
                previous
                    .remove(id)
                    .filter(|old| old.owner == owner)
                    .and_then(|old| old.settler)
                    .unwrap_or_default()
            });
            self.units.insert(
                id.to_owned(),
                Unit {
                    kind: unit["kind"].as_str().expect("kind").to_owned(),
                    owner: owner.to_owned(),
                    settler,
                },
            );
        }
    }

    pub(super) fn update(&mut self, event: &Value, turn: u64) {
        match event["type"].as_str() {
            Some("cityFounded") => {
                let city = event["cityId"].as_str().expect("city");
                let owner = event["ownerPlayerId"].as_str().expect("owner");
                self.cities.insert(city.to_owned(), owner.to_owned());
            }
            Some("cityCaptured") => {
                let city = event["target"]["cityId"].as_str().expect("city");
                let attacker = event["attackerUnitId"].as_str().expect("attacker");
                self.cities
                    .insert(city.to_owned(), self.units[attacker].owner.clone());
            }
            Some("cityDestroyed") => {
                self.cities
                    .remove(event["target"]["cityId"].as_str().expect("city"));
            }
            Some("cityProducedUnit") => {
                let city = event["cityId"].as_str().expect("city");
                let id = event["producedUnitId"].as_str().expect("recruit");
                let settler = (event["unitType"] == "settler").then(|| Settler {
                    production: Some((city.to_owned(), turn)),
                    moved: false,
                });
                self.units.insert(
                    id.to_owned(),
                    Unit {
                        kind: event["unitType"].as_str().expect("kind").to_owned(),
                        owner: self.cities[city].clone(),
                        settler,
                    },
                );
            }
            Some("troopDetached") => {
                let source = event["sourceUnitId"].as_str().expect("source");
                let id = event["detachedUnitId"].as_str().expect("detachment");
                let settler = (event["troopKind"] == "settler").then(Settler::default);
                self.units.insert(
                    id.to_owned(),
                    Unit {
                        kind: event["troopKind"].as_str().expect("kind").to_owned(),
                        owner: self.units[source].owner.clone(),
                        settler,
                    },
                );
            }
            // Queued movement can execute in another actor's submission.
            Some("unitMoved") if turn <= 30 => {
                let id = event["unitId"].as_str().expect("mover");
                if let Some(settler) = self
                    .units
                    .get_mut(id)
                    .and_then(|unit| unit.settler.as_mut())
                {
                    settler.moved = true;
                }
            }
            _ => {}
        }
    }

    pub(super) fn unit_owner(&self, unit: &str) -> Option<&str> {
        self.units.get(unit).map(|u| u.owner.as_str())
    }

    pub(super) fn kind(&self, unit: &str) -> Option<&str> {
        self.units.get(unit).map(|u| u.kind.as_str())
    }

    pub(super) fn settler_owner(&self, unit: &str) -> Option<&str> {
        self.units
            .get(unit)
            .filter(|u| u.settler.is_some())
            .map(|u| u.owner.as_str())
    }

    pub(super) fn city_owner(&self, city: &str) -> Option<&str> {
        self.cities.get(city).map(String::as_str)
    }

    pub(super) fn killed_settler(
        &mut self,
        victim: &str,
        event: &Value,
        turn: u64,
    ) -> Option<String> {
        let unit = self.units.remove(victim)?;
        let settler = unit.settler?;
        if turn <= 30 {
            self.losses.entry(unit.owner.clone()).or_insert_with(|| {
                let (city, finish) = settler.production.unzip();
                json!({
                    "unit": victim, "turn": turn, "attacker": event["attackerUnitId"],
                    "producingCity": city, "finishTurn": finish, "moved": settler.moved,
                })
            });
        }
        Some(unit.owner)
    }

    pub(super) fn early_settler_losses(&self) -> Value {
        json!(self.losses)
    }
}

#[cfg(test)]
mod tests {
    use serde_json::json;

    use super::super::{DuelEvents, produce, settle, window};

    #[test]
    fn a_recruits_production_and_queued_movement_survive_replay_windows() {
        let mut game = DuelEvents::default();
        let boundary = json!({"type":"allPlayersSubmitted"});
        game.record(&window(14, &[("second","a")], &json!([
            settle(&json!([boundary, produce("second", "settler")])),
            settle(&json!([boundary, {
                "type":"unitMoved", "unitId":"settler", "from":{"col":0,"row":1}, "to":{"col":1,"row":1}
            }]))
        ])));
        // A's recruit outlives the city and the actor who submitted its move was B.
        game.record(
            &json!({"segments":[{
                "initialState":{"turn":16,"cities":[],"units":[
                    {"id":"settler","kind":"settler","ownerPlayerId":"a"}
                ]},
                "entries":[settle(&json!([{
                    "type":"unitKilled","subjectUnitId":"settler","attackerUnitId":"warrior"
                }]))]
            }]})
            .to_string(),
        );
        assert_eq!(
            game.early_settler_losses(),
            json!({"a":{
                "unit":"settler","turn":16,"attacker":"warrior",
                "producingCity":"second","finishTurn":14,"moved":true
            }})
        );
    }

    #[test]
    fn a_reused_id_starts_a_fresh_history_and_the_first_loss_stays_recorded() {
        let mut game = DuelEvents::default();
        let kill = json!({"type":"unitKilled", "subjectUnitId":"settler"});
        let moved = json!({"type":"unitMoved", "unitId":"settler", "from":{"col":0,"row":0}, "to":{"col":1,"row":0}});
        let end = json!({"type":"allPlayersSubmitted"});
        game.record(&window(
            27,
            &[("a1", "a"), ("b1", "b")],
            &json!([
                settle(&json!([produce("a1","settler"), produce("b1","warrior"), end])),
                settle(&json!([moved, kill, {
                    "type":"cityCaptured", "target":{"cityId":"a1"}, "attackerUnitId":"warrior"
                }, produce("a1","settler"), end])),
                {"record":{"command":{"type":"moveUnit","unitId":"settler"}},
                    "result":{"accepted":true,"events":[]}},
                settle(&json!([kill, end])),
                settle(&json!([produce("b1","settler"), moved, kill]))
            ]),
        ));
        let losses = game.early_settler_losses();
        assert_eq!(losses["a"]["moved"], true);
        assert_eq!(losses["a"]["turn"], 28);
        assert_eq!(
            losses["b"],
            json!({
                "unit":"settler","turn":29,"attacker":null,
                "producingCity":"a1","finishTurn":28,"moved":false
            })
        );
    }

    #[test]
    fn an_untracked_start_has_no_production_and_the_cutoff_includes_turn_thirty() {
        let mut game = DuelEvents::default();
        let end = json!({"type":"allPlayersSubmitted"});
        game.record(&window(
            29,
            &[("a1", "a")],
            &json!([settle(&json!([produce("a1", "settler"), end]))]),
        ));
        game.record(
            &json!({"segments":[{
                "initialState":{"turn":30,"cities":[],"units":[
                    {"id":"settler","kind":"settler","ownerPlayerId":"b"},
                    {"id":"other","kind":"settler","ownerPlayerId":"a"}
                ]},
                "entries":[
                    settle(&json!([{"type":"unitKilled","subjectUnitId":"settler"}, end])),
                    settle(&json!([{"type":"unitKilled","subjectUnitId":"other"}]))
                ]
            }]})
            .to_string(),
        );
        assert_eq!(
            game.early_settler_losses(),
            json!({"b":{
                "unit":"settler","turn":30,"attacker":null,
                "producingCity":null,"finishTurn":null,"moved":false
            }})
        );
        assert_eq!(game.settler_loss_turns["a"], 31);
    }
}

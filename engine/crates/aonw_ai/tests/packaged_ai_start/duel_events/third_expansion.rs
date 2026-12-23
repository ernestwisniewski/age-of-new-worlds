use serde_json::{Value, json};

use super::DuelEvents;

// A spare settler can move before the next recruit finishes. Record each
// first milestone independently, without implying a single unit's itinerary.
#[derive(Default)]
pub(super) struct Milestones {
    second_city: String,
    pub(super) third_city: Option<String>,
    start: Option<Value>,
    finish: Option<Value>,
    pub(super) movement: Option<Value>,
    loss: Option<Value>,
    order: Option<Value>,
}

impl Milestones {
    pub(super) fn new(second_city: &str) -> Self {
        Self {
            second_city: second_city.to_owned(),
            ..Self::default()
        }
    }

    pub(super) fn report(&self) -> Value {
        json!({
            "secondCity": self.second_city, "thirdCity": self.third_city,
            "start": self.start, "finish": self.finish, "move": self.movement,
            "loss": self.loss, "order": self.order,
        })
    }
}

impl DuelEvents {
    pub(super) fn third_production(&mut self, data: &Value, turn: u64) {
        let city = data["cityId"].as_str().expect("city");
        let Some(owner) = self.roster.city_owner(city) else {
            return;
        };
        if let Some(milestones) = self.third.get_mut(owner).filter(|m| m.third_city.is_none()) {
            if data["unit"] == "settler" {
                milestones
                    .start
                    .get_or_insert_with(|| json!({"turn":turn,"city":city}));
            } else if data["unitType"] == "settler" {
                if milestones.finish.is_none() && turn <= 43 {
                    self.recruits
                        .insert(owner.to_owned(), super::departure::Recruit::new(data, turn));
                }
                milestones.finish.get_or_insert_with(|| {
                    json!({
                        "turn":turn,"city":city,"unit":data["producedUnitId"]
                    })
                });
            }
        }
    }

    pub(super) fn third_loss(&mut self, owner: &str, unit: &str, event: &Value, turn: u64) {
        if let Some(milestones) = self.third.get_mut(owner).filter(|m| m.third_city.is_none()) {
            milestones.loss.get_or_insert_with(|| {
                json!({
                    "turn":turn,"unit":unit,"attacker":event["attackerUnitId"]
                })
            });
        }
    }

    pub(super) fn third_order(&mut self, owner: &str, unit: &str, turn: u64) {
        if let Some(milestones) = self.third.get_mut(owner).filter(|m| m.third_city.is_none()) {
            milestones
                .order
                .get_or_insert_with(|| json!({"turn":turn,"unit":unit}));
        }
    }
}

#[cfg(test)]
mod tests {
    use serde_json::json;

    use super::super::{DuelEvents, first_round, produce, settle, start, window};

    #[test]
    fn third_expansion_attributes_queued_moves_and_distinct_settlers_across_saves() {
        let mut game = DuelEvents::default();
        let end = json!({"type":"allPlayersSubmitted"});
        let order = |unit, accepted| {
            json!({
                "context":{"actorPlayerId":"a"},
                "record":{"command":{"type":"foundCity","founderUnitId":unit}},
                "result":{"accepted":accepted,"events":[]}
            })
        };
        game.record(&window(
            1,
            &[],
            &json!([
                first_round(),
                start("a1", "settler", true),
                order("original", true),
                settle(&json!([
                    {"type":"cityFounded","cityId":"a2","ownerPlayerId":"a"},end
                ])),
                start("a1", "settler", false),
                start("b1", "settler", true),
                start("a2", "settler", true),
                start("a1", "settler", true),
                settle(&json!([end, produce("a2", "settler")]))
            ]),
        ));
        game.record(&json!({"segments":[{
            "initialState":{"turn":4,"cities":[],"units":[
                {"id":"spare","ownerPlayerId":"a","kind":"settler"},
                {"id":"settler","ownerPlayerId":"a","kind":"settler"},
                {"id":"guard","ownerPlayerId":"a","kind":"warrior"}
            ]},
            "entries":[
                order("spare",false),
                settle(&json!([
                    {"type":"unitMoved","unitId":"guard"},
                    {"type":"unitMoved","unitId":"spare","from":{"col":0,"row":1},"to":{"col":1,"row":1}},
                    {"type":"unitKilled","subjectUnitId":"settler","attackerUnitId":"foe"},end
                ])),
                order("spare",true),
                settle(&json!([{"type":"cityFounded","cityId":"a3","ownerPlayerId":"a"}]))
            ]
        }]}).to_string());
        assert_eq!(
            game.third_expansion(),
            json!({"a":{
                "secondCity":"a2","thirdCity":"a3",
                "start":{"turn":3,"city":"a2"}, "finish":{"turn":3,"city":"a2","unit":"settler"},
                "move":{"turn":4,"unit":"spare","from":{"col":0,"row":1},"to":{"col":1,"row":1}},
                "loss":{"turn":4,"unit":"settler","attacker":"foe"}, "order":{"turn":5,"unit":"spare"}
            }})
        );
    }

    #[test]
    fn third_expansion_closes_per_owner_in_event_order() {
        let mut game = DuelEvents::default();
        game.record(&window(
            1,
            &[],
            &json!([
                first_round(),
                settle(&json!([
                    produce("a1","settler"),
                    {"type":"cityFounded","cityId":"a2","ownerPlayerId":"a"},
                    {"type":"cityFounded","cityId":"b2","ownerPlayerId":"b"},
                    {"type":"cityFounded","cityId":"a3","ownerPlayerId":"a"},
                    {"type":"unitKilled","subjectUnitId":"settler"},
                    {"type":"allPlayersSubmitted"}
                ])),
                start("a2", "settler", true),
                start("b2", "settler", true)
            ]),
        ));
        let result = game.third_expansion();
        assert_eq!(
            result["a"],
            json!({
                "secondCity":"a2","thirdCity":"a3",
                "start":null,"finish":null,"move":null,"loss":null,"order":null
            })
        );
        assert_eq!(result["b"]["secondCity"], "b2");
        assert!(result["b"]["thirdCity"].is_null());
        assert_eq!(result["b"]["start"], json!({"turn":3,"city":"b2"}));
    }
}

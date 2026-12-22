//! Follow the first settler produced after the second city for two turns.
//! Earlier spare settlers and replacements can own the other expansion milestones.
use serde_json::{Value, json};

pub(super) struct Recruit {
    id: String,
    turn: u64,
    moves: Vec<Value>,
    attacked: Option<u64>,
    lost: Option<u64>,
}

impl Recruit {
    pub(super) fn new(data: &Value, turn: u64) -> Self {
        Self {
            id: data["producedUnitId"].as_str().expect("recruit").to_owned(),
            turn,
            moves: Vec::new(),
            attacked: None,
            lost: None,
        }
    }

    pub(super) fn observe(&mut self, event: &Value, turn: u64) {
        if self.lost.is_some() || turn > self.turn + 2 {
            return;
        }
        match event["type"].as_str() {
            Some("unitMoved") if self.attacked.is_none() && event["unitId"] == self.id => {
                self.moves
                    .push(json!({"turn":turn,"from":event["from"],"to":event["to"]}));
            }
            Some("unitAttacked") if event["target"]["unitId"] == self.id => {
                self.attacked.get_or_insert(turn);
            }
            Some("unitKilled") if event["subjectUnitId"] == self.id => self.lost = Some(turn),
            _ => {}
        }
    }

    pub(super) fn report(&self, stops: &Value) -> Value {
        let turns = stops
            .as_array()
            .into_iter()
            .flatten()
            .filter(|stop| {
                let turn = stop["turn"].as_u64().expect("turn");
                stop["unit"] == self.id
                    && turn > self.turn
                    && turn <= self.turn + 2
                    && self.lost.is_none_or(|end| turn <= end)
            })
            .collect::<Vec<_>>();
        // Production receipts have no coordinates. Keep the first view only
        // when it is on the very next turn. Never substitute a later position.
        let spawn = turns
            .first()
            .filter(|s| s["turn"] == self.turn + 1)
            .map(|s| &s["at"]);
        json!({
            "unit":self.id, "finish":self.turn, "spawn":spawn,
            "readyTurns": turns.iter().map(|s| &s["turn"]).collect::<Vec<_>>(),
            "movesBeforeAttack":self.moves, "firstAttack":self.attacked, "loss":self.lost,
        })
    }
}

#[test]
fn moves_stop_at_the_first_attack_and_a_reused_id_cannot_extend_the_trace() {
    let mut recruit = Recruit::new(&json!({"producedUnitId":"s"}), 29);
    let step =
        json!({"type":"unitMoved","unitId":"s","from":{"col":5,"row":2},"to":{"col":4,"row":1}});
    recruit.observe(&json!({"type":"unitMoved","unitId":"other"}), 30);
    recruit.observe(&step, 30);
    recruit.observe(&json!({"type":"unitAttacked","target":{"unitId":"s"}}), 30);
    recruit.observe(&step, 30);
    recruit.observe(&json!({"type":"unitKilled","subjectUnitId":"s"}), 30);
    recruit.observe(&step, 31);
    let result = recruit.report(&json!([
        {"unit":"other","turn":30,"at":[2,1]},
        {"unit":"s","turn":30,"at":[5,2]},
        {"unit":"s","turn":31,"at":[1,2]}
    ]));
    assert_eq!(result["spawn"], json!([5, 2]));
    assert_eq!(result["readyTurns"], json!([30]));
    assert_eq!(result["firstAttack"], 30);
    assert_eq!(result["loss"], 30);
    assert_eq!(result["movesBeforeAttack"].as_array().unwrap().len(), 1);
}

#[test]
fn late_observations_do_not_imply_a_spawn_or_an_early_loss() {
    let mut recruit = Recruit::new(&json!({"producedUnitId":"s"}), 29);
    recruit.observe(&json!({"type":"unitKilled","subjectUnitId":"s"}), 32);
    let result = recruit.report(&json!([{"unit":"s","turn":31,"at":[4,1]}]));
    assert!(result["spawn"].is_null());
    assert!(result["loss"].is_null());
    assert_eq!(result["readyTurns"], json!([31]));
}

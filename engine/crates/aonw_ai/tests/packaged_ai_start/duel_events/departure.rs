//! Follow the first settler produced after the second city for two turns.
//! Earlier spare settlers and replacements can own the other expansion milestones.
use serde_json::{Value, json};

pub(super) struct Recruit {
    id: String,
    city: String,
    turn: u64,
    moves: Vec<Value>,
    attacked: Option<u64>,
    attacker: Option<String>,
    lost: Option<u64>,
    owner_acted: bool,
    attack_before_owner: bool,
    opposing_orders: Vec<String>,
}

impl Recruit {
    pub(super) fn new(data: &Value, turn: u64) -> Self {
        Self {
            id: data["producedUnitId"].as_str().expect("recruit").to_owned(),
            city: data["cityId"].as_str().expect("producing city").to_owned(),
            turn,
            moves: Vec::new(),
            attacked: None,
            attacker: None,
            lost: None,
            owner_acted: false,
            attack_before_owner: false,
            opposing_orders: Vec::new(),
        }
    }

    // Count the order before processing its events. A submission alone
    // gives the owner a planning window, even if it resolves a casualty.
    pub(super) fn accepted_order(&mut self, owner: &str, entry: &Value, turn: u64) {
        if turn != self.turn + 1 || self.owner_acted || self.lost.is_some() {
            return;
        }
        let Some(actor) = entry["context"]["actorPlayerId"].as_str() else {
            return;
        };
        if actor == owner {
            self.owner_acted = true;
        } else if let Some(kind) = entry["record"]["command"]["type"].as_str() {
            self.opposing_orders.push(kind.to_owned());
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
            Some("unitAttacked")
                if self.attacked.is_none() && event["target"]["unitId"] == self.id =>
            {
                self.attacked = Some(turn);
                self.attacker = event["attackerUnitId"].as_str().map(str::to_owned);
                self.attack_before_owner = turn == self.turn + 1 && !self.owner_acted;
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
            "unit":self.id, "city":self.city, "finish":self.turn, "spawn":spawn,
            "initiative":{
                "ownerActed":self.owner_acted,
                "attackBeforeOwner":self.attack_before_owner,
                "lossBeforeOwner":self.lost == Some(self.turn + 1) && !self.owner_acted,
                "opposingOrders":self.opposing_orders, "attacker":self.attacker,
            },
            "readyTurns": turns.iter().map(|s| &s["turn"]).collect::<Vec<_>>(),
            "movesBeforeAttack":self.moves, "firstAttack":self.attacked, "loss":self.lost,
        })
    }
}

#[test]
fn moves_stop_at_the_first_attack_and_a_reused_id_cannot_extend_the_trace() {
    let mut recruit = Recruit::new(&json!({"cityId":"c","producedUnitId":"s"}), 29);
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
    let mut recruit = Recruit::new(&json!({"cityId":"c","producedUnitId":"s"}), 29);
    recruit.observe(&json!({"type":"unitKilled","subjectUnitId":"s"}), 32);
    let result = recruit.report(&json!([{"unit":"s","turn":31,"at":[4,1]}]));
    assert!(result["spawn"].is_null());
    assert!(result["loss"].is_null());
    assert_eq!(result["readyTurns"], json!([31]));
}

#[test]
fn the_first_accepted_owner_order_ends_the_opponents_initiative() {
    use super::{DuelEvents, first_round, produce, settle, window};

    let order = |actor, kind, accepted, events| {
        json!({
            "context":{"actorPlayerId":actor}, "record":{"command":{"type":kind}},
            "result":{"accepted":accepted,"events":events}
        })
    };
    let run = |entries: Value| {
        let mut game = DuelEvents::default();
        game.record(&window(
            1,
            &[],
            &json!([
                first_round(),
                settle(&json!([
                    {"type":"allPlayersSubmitted"},
                    {"type":"cityFounded","cityId":"a2","ownerPlayerId":"a"},
                    produce("a2","settler")
                ]))
            ]),
        ));
        game.record(
            &json!({"segments":[{
                "initialState":{"turn":3,"cities":[],"units":[
                    {"id":"settler","ownerPlayerId":"a","kind":"settler"}
                ]},
                "entries":entries
            }]})
            .to_string(),
        );
        let report = game.departures_after_second_city(&json!({}));
        assert_eq!(report["a"]["city"], "a2");
        assert_eq!(report["a"]["finish"], 2);
        report["a"]["initiative"].clone()
    };
    let attack =
        |id| json!({"type":"unitAttacked","attackerUnitId":id,"target":{"unitId":"settler"}});
    let hit = order("b", "attackHex", true, json!([attack("archer")]));
    let kill = order(
        "b",
        "attackHex",
        true,
        json!([
            attack("warrior"),
            {"type":"unitKilled","subjectUnitId":"settler","attackerUnitId":"warrior"}
        ]),
    );
    let submit = order("a", "submitTurn", true, json!([]));
    let movement = order("b", "moveUnit", true, json!([]));
    let rejected = order("a", "moveUnit", false, json!([]));
    assert_eq!(
        run(json!([rejected, movement, hit, kill, movement, submit])),
        json!({
            "ownerActed":false,"attackBeforeOwner":true,"lossBeforeOwner":true,
            "opposingOrders":["moveUnit","attackHex","attackHex"],"attacker":"archer"
        })
    );
    assert_eq!(
        run(json!([submit, movement, kill])),
        json!({
            "ownerActed":true,"attackBeforeOwner":false,"lossBeforeOwner":false,
            "opposingOrders":[],"attacker":"warrior"
        })
    );
    let next = order(
        "a",
        "submitTurn",
        true,
        json!([{"type":"allPlayersSubmitted"}]),
    );
    assert_eq!(
        run(json!([hit, next, kill])),
        json!({
            "ownerActed":true,"attackBeforeOwner":true,"lossBeforeOwner":false,
            "opposingOrders":["attackHex"],"attacker":"archer"
        })
    );
}

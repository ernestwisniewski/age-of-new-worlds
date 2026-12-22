//! Match threats visible at the start of planning to accepted combat receipts.
use std::collections::BTreeMap;

use aonw_domain::HexCoord;
use aonw_local_runtime::PlayerViewSnapshot;
use serde_json::{Value, json};

use super::{Opening, STARTER, expansion, starter_order};

#[test]
#[ignore = "compare city defense and civilian losses on eighty mirrored Starter worlds"]
fn compare_priorities() {
    for worlds in [3100..3140, 3200..3240] {
        starter_order::check_rotations(STARTER, worlds.clone());
        starter_order::compare_orders(STARTER, Opening::SwapSeats, worlds, &[false], true);
    }
}

type Target = (u64, String, String);

#[derive(Default)]
pub(super) struct Threats {
    // One enemy may threaten several centers. Count each strike just once.
    targets: BTreeMap<Target, Threat>,
}

struct Threat {
    immediate: bool,
    adjacent: bool,
}

impl Threats {
    pub(super) fn observe(&mut self, view: &PlayerViewSnapshot) {
        let actor = view.recipient_player_id();
        let centers = view
            .cities()
            .iter()
            .filter(|city| city.owner_player_id() == actor)
            .map(aonw_local_runtime::PlayerCityView::center);
        for enemy in view.units().iter().filter(|u| u.owner_player_id() != actor) {
            let at = HexCoord::new(enemy.col(), enemy.row());
            let immediate = centers
                .clone()
                .any(|c| enemy.threatened_hexes().contains(&c));
            let adjacent = expansion::military(enemy.kind())
                && centers.clone().any(|c| at.distance_to(c) == 1);
            if immediate || adjacent {
                self.targets.insert(
                    (
                        u64::from(view.turn()),
                        actor.as_str().to_owned(),
                        enemy.id().as_str().to_owned(),
                    ),
                    Threat {
                        immediate,
                        adjacent,
                    },
                );
            }
        }
    }
}

struct Worker {
    city: String,
    owner: String,
    finish: u64,
}

#[derive(Default)]
pub(super) struct Outcomes {
    waiting: BTreeMap<String, Worker>,
    lost_before_order: Vec<Value>,
    strikes: Vec<(Target, bool)>,
    civilians: BTreeMap<String, Vec<u64>>,
    captures: BTreeMap<String, Vec<u64>>,
}

impl Outcomes {
    pub(super) fn attack(&mut self, entry: &Value, turn: u64) {
        let events = entry["result"]["events"].as_array().expect("attack events");
        let Some(target) = events
            .iter()
            .find(|e| e["type"] == "unitAttacked")
            .and_then(|e| e["target"]["unitId"].as_str())
        else {
            return;
        };
        // A counterattack can kill the attacker instead of the target.
        let killed = events
            .iter()
            .any(|e| e["type"] == "unitKilled" && e["subjectUnitId"] == target);
        let actor = entry["context"]["actorPlayerId"].as_str().expect("actor");
        self.strikes
            .push(((turn, actor.to_owned(), target.to_owned()), killed));
    }

    pub(super) fn worker_produced(&mut self, id: &str, city: &str, owner: &str, finish: u64) {
        self.waiting.insert(
            id.to_owned(),
            Worker {
                city: city.to_owned(),
                owner: owner.to_owned(),
                finish,
            },
        );
    }

    // Clear the actor's window before processing the receipt. The submission
    // itself may complete another worker for either player at settlement.
    pub(super) fn accepted_order(&mut self, actor: &str) {
        self.waiting.retain(|_, worker| worker.owner != actor);
    }

    pub(super) fn casualty(&mut self, victim: &str, kind: &str, turn: u64) {
        if let Some(worker) = self.waiting.remove(victim)
            && kind == "worker"
        {
            self.lost_before_order.push(json!({
                "owner":worker.owner, "city":worker.city, "finish":worker.finish, "turn":turn,
            }));
        }
        if matches!(kind, "worker" | "settler" | "merchant") {
            self.civilians
                .entry(kind.to_owned())
                .or_default()
                .push(turn);
        }
    }

    pub(super) fn capture(&mut self, city: &str, turn: u64) {
        self.captures.entry(city.to_owned()).or_default().push(turn);
    }

    pub(super) fn report(&self, threats: &Threats) -> Value {
        let mut immediate = Vec::new();
        let mut adjacent = Vec::new();
        for (key, killed) in &self.strikes {
            if let Some(threat) = threats.targets.get(key) {
                let (turn, actor, target) = key;
                let strike = json!({"turn":turn,"actor":actor,"target":target,"killed":killed});
                if threat.immediate {
                    immediate.push(strike.clone());
                }
                if threat.adjacent {
                    adjacent.push(strike);
                }
            }
        }
        json!({"immediate":immediate, "adjacent":adjacent,
               "workersLostBeforeOrder":self.lost_before_order,
               "civilianLosses":self.civilians, "captures":self.captures})
    }
}

#[test]
fn separate_kills_from_retaliation_and_rejected_attacks() {
    let strike = |accepted: bool, victim: &str| {
        json!({
            "context": {"actorPlayerId":"owner"},
            "record": {"command":{"type":"attackHex"}},
            "result": {"accepted":accepted,"events":[
                {"type":"unitAttacked","target":{"unitId":"patrol"}},
                {"type":"unitKilled","subjectUnitId":victim}
            ]}
        })
    };
    let mut game = super::duel_events::DuelEvents::default();
    game.record(
        &json!({"segments":[{
            "initialState":{"turn":41,"cities":[],"units":[]},
            "entries":[strike(false,"patrol"), strike(true,"guard"), strike(true,"patrol")]
        }]})
        .to_string(),
    );
    let mut threats = Threats::default();
    threats.targets.insert(
        (41, "owner".into(), "patrol".into()),
        Threat {
            immediate: true,
            adjacent: true,
        },
    );
    let report = game.outcomes.report(&threats);
    assert_eq!(report["immediate"], report["adjacent"]);
    assert_eq!(report["immediate"].as_array().expect("strikes").len(), 2);
    assert_eq!(report["immediate"][0]["killed"], false);
    assert_eq!(report["immediate"][1]["killed"], true);
}

#[test]
fn a_replacement_worker_and_a_recapture_are_distinct_events() {
    let mut game = super::duel_events::DuelEvents::default();
    let loss = |turn, owner: &str, actor: &str| {
        json!({"segments":[{
            "initialState":{"turn":turn,"cities":[{"id":"city","ownerPlayerId":owner}],
                            "units":[{"id":"patrol","ownerPlayerId":actor,"kind":"warrior"}]},
            "entries":[{"result":{"accepted":true,"events":[
                {"type":"cityProducedUnit","cityId":"city","unitType":"worker","producedUnitId":"worker"},
                {"type":"unitKilled","subjectUnitId":"worker","attackerUnitId":"patrol"},
                {"type":"cityCaptured","target":{"cityId":"city"},"attackerUnitId":"patrol"}
            ]}}]
        }]})
    };
    game.record(&loss(42, "a", "b").to_string());
    game.record(&loss(45, "b", "a").to_string());
    let report = game.outcomes.report(&Threats::default());
    assert_eq!(report["civilianLosses"]["worker"], json!([42, 45]));
    assert_eq!(report["captures"]["city"], json!([42, 45]));
}

#[test]
fn the_guard_strikes_the_patrol_then_holds_the_older_city_at_settlement() {
    let (game, _) = super::settler_visibility::survey_duel(
        STARTER,
        627,
        super::full_matches::Series::Paired {
            opening: Opening::SwapSeats,
            swap_countries: false,
            reverse_order: true,
        },
        true,
    );
    let strikes = game.events.priorities["adjacent"]
        .as_array()
        .expect("strikes");
    assert!(
        strikes
            .iter()
            .any(|strike| strike["turn"] == 41 && strike["actor"] == "player-1")
    );
    let workers = game.events.priorities["civilianLosses"]["worker"]
        .as_array()
        .expect("casualties");
    // On turn 44 only the worker on the city center is killed.
    for turn in 42..=44 {
        assert_eq!(workers.iter().filter(|t| **t == turn).count(), 1);
    }
    let city = &game.consolidation["player-1"];
    assert_eq!(city["founded"], 44);
    let older = city["rounds"][0]["other"]
        .as_array()
        .expect("other cities")
        .iter()
        .find(|c| c["at"] == json!([1, 3]))
        .expect("older city");
    assert_eq!(older["centerGuardId"], "player-1-warrior");
    assert!(city["firstOtherLoss"].is_null());
}

#[test]
fn the_first_accepted_owner_order_ends_the_workers_exposure_across_saves() {
    let end = json!({"context":{"actorPlayerId":"owner"},"result":{"accepted":true,"events":[
        {"type":"allPlayersSubmitted"},
        {"type":"cityProducedUnit","cityId":"home","unitType":"worker","producedUnitId":"w"}
    ]}});
    let attack = json!({"context":{"actorPlayerId":"enemy"},"result":{"accepted":true,
        "events":[{"type":"unitKilled","subjectUnitId":"w","attackerUnitId":"patrol"}]}});
    let cities = json!([{"id":"home","ownerPlayerId":"owner"}]);
    for accepted in [false, true] {
        let mut game = super::duel_events::DuelEvents::default();
        game.record(
            &json!({"segments":[{
                "initialState":{"turn":43,"cities":cities,"units":[]},
                "entries":[end]
            }]})
            .to_string(),
        );
        game.record(&json!({"segments":[{
            "initialState":{"turn":44,"cities":cities,"units":[
                {"id":"w","ownerPlayerId":"owner","kind":"worker"}
            ]},
            "entries":[
                {"context":{"actorPlayerId":"owner"},"result":{"accepted":accepted,"events":[]}},
                attack
            ]
        }]}).to_string());
        let report = game.outcomes.report(&Threats::default());
        assert_eq!(report["civilianLosses"]["worker"], json!([44]));
        let expected = if accepted {
            json!([])
        } else {
            json!([{"owner":"owner","city":"home","finish":43,"turn":44}])
        };
        assert_eq!(report["workersLostBeforeOrder"], expected);
    }
}

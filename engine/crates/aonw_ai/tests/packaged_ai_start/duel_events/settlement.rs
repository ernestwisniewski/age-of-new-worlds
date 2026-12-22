use super::{DuelEvents, json, settle, window};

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

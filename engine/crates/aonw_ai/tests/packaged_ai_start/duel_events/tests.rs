//! Verified replay events across ownership changes and save boundaries.
use super::*;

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

#[test]
fn deliveries_count_units_by_owner_across_saves_and_skip_storage_transfers() {
    let mut events = DuelEvents::default();
    let delivery = json!({"type":"artifactStored","ownerPlayerId":"b","sourceUnitId":"guard"});
    let transfer = json!({"type":"artifactStored","ownerPlayerId":"a","sourceUnitId":null});
    events.record(&window(
        54,
        &[],
        &json!([settle(&json!([delivery, transfer]))]),
    ));
    events.record(&window(61, &[], &json!([settle(&json!([delivery]))])));
    assert_eq!(events.artifact_deliveries["b"], [54, 61]);
    assert!(!events.artifact_deliveries.contains_key("a"));
}

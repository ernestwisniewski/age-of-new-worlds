use super::*;
use aonw_local_runtime::{RuntimeQueryResult, UnitActionOptionsRequest};

fn options(runtime: &mut LocalRuntime, revision: u64) -> aonw_engine::UnitActionOptions {
    let result = runtime
        .query(&RuntimeQuery::UnitActionOptions(UnitActionOptionsRequest {
            include_supply_map: true,
            expected_revision: revision,
            unit_id: UnitId::new("unit-1").expect("unit"),
        }))
        .expect("routine query");
    let RuntimeQueryResult::UnitActionOptions { options, stamp } = result else {
        panic!("routine options result")
    };
    assert_eq!(stamp.revision.get(), revision);
    *options
}

#[test]
fn routine_query_tracks_reversible_skip_cancel_and_fortification() {
    let mut runtime = LocalRuntime::default();
    runtime.open(request()).expect("open");
    let ready = options(&mut runtime, 0);
    assert!(ready.can_fortify && ready.can_skip && ready.can_cancel);
    assert!(!ready.has_cancelable_order && !ready.is_turn_skipped);
    assert_eq!(ready.movement_units_per_point, 2);
    assert_eq!(ready.maximum_movement_units, Some(ready.movement_units));
    let unit_id = UnitId::new("unit-1").expect("unit");
    runtime
        .skip_unit_turn(&UnitActionRequest {
            expected_revision: 0,
            unit_id: unit_id.clone(),
        })
        .expect("skip");
    let skipped = options(&mut runtime, 1);
    assert!(skipped.is_turn_skipped && skipped.has_cancelable_order && skipped.can_cancel);
    assert_eq!(skipped.movement_units, 0);
    runtime
        .cancel_unit_action(&UnitActionRequest {
            expected_revision: 1,
            unit_id: unit_id.clone(),
        })
        .expect("cancel");
    let canceled = options(&mut runtime, 2);
    assert!(!canceled.is_turn_skipped && !canceled.has_cancelable_order);
    assert_eq!(canceled.movement_units, ready.movement_units);
    runtime
        .fortify_unit(&UnitActionRequest {
            expected_revision: 2,
            unit_id,
        })
        .expect("fortify");
    let fortified = options(&mut runtime, 3);
    assert!(!fortified.is_turn_skipped && fortified.has_cancelable_order && fortified.can_cancel);
    let replay = runtime.export_replay_json().expect("replay");
    let (map, ruleset) = content();
    LocalRuntime::verify_replay_json(map, ruleset, &replay).expect("verified replay");
}

#[test]
fn routine_query_rejects_stale_revision_and_does_not_mutate_the_snapshot() {
    let mut runtime = LocalRuntime::default();
    runtime.open(request()).expect("open");
    let before = runtime.snapshot().expect("before");
    options(&mut runtime, 0);
    let stale = runtime.query(&RuntimeQuery::UnitActionOptions(UnitActionOptionsRequest {
        include_supply_map: true,
        expected_revision: 1,
        unit_id: UnitId::new("unit-1").expect("unit"),
    }));
    assert!(
        matches!(stale, Err(aonw_local_runtime::RuntimeError::Query(error)) if error.code() == "stale_revision")
    );
    assert_eq!(runtime.snapshot().expect("after"), before);
}

#[test]
fn routine_query_cache_cannot_disclose_previous_recipient_unit_facts() {
    let (map, ruleset) = content();
    let first = PlayerId::new("player-1").expect("player");
    let second = PlayerId::new("player-2").expect("player");
    let scenario = ScenarioDefinition::try_new(
        "routine-recipient",
        &map,
        &ruleset,
        [
            ScenarioUnitDefinition::new(
                UnitId::new("unit-1").unwrap(),
                first.clone(),
                UnitKind::Commander,
                "One",
                HexCoord::new(0, 0),
            ),
            ScenarioUnitDefinition::new(
                UnitId::new("unit-2").unwrap(),
                second.clone(),
                UnitKind::Commander,
                "Two",
                HexCoord::new(2, 2),
            ),
        ],
    )
    .expect("scenario");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_scenario(map, ruleset, &scenario, first.clone()).expect("request"))
        .expect("open");
    let before = options(&mut runtime, 0);
    assert_eq!(options(&mut runtime, 0), before);
    assert_eq!(runtime.query_cache_stats().hits, 1);
    runtime.handoff_hot_seat_actor(second).expect("handoff");
    let foreign = runtime.query(&RuntimeQuery::UnitActionOptions(UnitActionOptionsRequest {
        include_supply_map: true,
        expected_revision: 0,
        unit_id: UnitId::new("unit-1").unwrap(),
    }));
    assert!(
        matches!(foreign, Err(aonw_local_runtime::RuntimeError::Query(error)) if error.code() == "unit_not_controlled")
    );
    runtime
        .handoff_hot_seat_actor(first)
        .expect("restore recipient");
    assert_eq!(options(&mut runtime, 0), before);
}

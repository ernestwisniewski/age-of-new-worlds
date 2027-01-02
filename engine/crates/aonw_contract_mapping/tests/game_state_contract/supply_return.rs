use aonw_contracts::{SupplyReturnStopDto, UnitActivityDto, UnitDto};
use aonw_domain::SupplyReturnStop;
use serde_json::json;

use super::{
    GameStateDto, UnitKindDto, UnitPostureDto, contract, decode_game_state, encode_game_state,
};

fn guard() -> GameStateDto {
    let mut save = contract();
    let mut guard = save.units[0].clone();
    "unit-2".clone_into(&mut guard.id);
    guard.kind = UnitKindDto::Warrior;
    guard.posture = UnitPostureDto::Active;
    guard.queued_path = None;
    guard.activity = UnitActivityDto::default();
    save.units.push(guard);
    save
}

#[test]
fn supply_return_stop_round_trips_all_reasons_and_omits_legacy_absence() {
    let mut save = guard();
    assert!(!save.to_json().unwrap().contains("supplyReturnStop"));
    for (wire, expected) in [
        ("lostSight", SupplyReturnStop::LostSight),
        ("occupied", SupplyReturnStop::Occupied),
        ("blockade", SupplyReturnStop::Blockade),
        ("threatenedRoad", SupplyReturnStop::ThreatenedRoad),
        ("enemyRange", SupplyReturnStop::EnemyRange),
        ("supplyLost", SupplyReturnStop::SupplyLost),
        ("routeUnavailable", SupplyReturnStop::RouteUnavailable),
    ] {
        save.units[1].supply_return_stop = Some(serde_json::from_value(json!(wire)).unwrap());
        let serialized = save.to_json().unwrap();
        let parsed = GameStateDto::from_json(&serialized, serialized.len()).unwrap();
        let restored = decode_game_state(parsed).unwrap();
        assert_eq!(restored.units()[1].supply_return_stop(), Some(expected));
        assert_eq!(encode_game_state(&restored), save);
    }
}

#[test]
fn supply_return_stop_rejects_malformed_values_and_conflicting_orders() {
    let mut save = guard();
    let mut value = serde_json::to_value(&save.units[1]).unwrap();
    for invalid in [
        json!(null),
        json!(false),
        json!("unknown"),
        json!({"enemyRange":null}),
    ] {
        value["supplyReturnStop"] = invalid;
        assert!(serde_json::from_value::<UnitDto>(value.clone()).is_err());
    }
    save.units[1].supply_return_stop = Some(SupplyReturnStopDto::Occupied);
    save.units[1].queued_path = save.units[0].queued_path.clone();
    assert!(decode_game_state(save.clone()).is_err());
    save.units[1].queued_path = None;
    save.units[1].posture = UnitPostureDto::Fortified;
    assert!(decode_game_state(save).is_err());
}

#[test]
fn queued_returns_preserve_the_reporting_choice_across_saves() {
    let mut save = guard();
    save.units[1].queued_path = save.units[0].queued_path.clone();
    save.units[1].queued_path.as_mut().unwrap().report_stop = true;
    assert_eq!(
        decode_game_state(save.clone()).unwrap_err().path(),
        "$.units[1].queuedPath.reportStop"
    );
    for reporting in [false, true] {
        let path = save.units[1].queued_path.as_mut().unwrap();
        path.supply_recovery = true;
        path.report_stop = reporting;
        let serialized = save.to_json().unwrap();
        assert_eq!(serialized.contains("reportStop"), reporting);
        let parsed = GameStateDto::from_json(&serialized, serialized.len()).unwrap();
        let state = decode_game_state(parsed).unwrap();
        let retained = state.units()[1].queued_path().unwrap();
        assert!(retained.is_supply_recovery());
        assert_eq!(retained.reports_supply_stop(), reporting);
        assert_eq!(encode_game_state(&state), save);
    }
}

#[test]
fn bypass_stop_preserves_each_reason_and_only_the_authorized_endpoint() {
    use aonw_domain::{BypassStop, BypassStopReason as Why, HexCoord};
    let mut save = guard();
    save.units[1].kind = UnitKindDto::Worker;
    assert!(!save.to_json().unwrap().contains("bypassStop"));
    for (wire, reason) in [
        ("lostSight", Why::LostSight),
        ("occupied", Why::Occupied),
        ("blockade", Why::Blockade),
        ("enemyRange", Why::EnemyRange),
        ("anchorLost", Why::AnchorLost),
        ("routeUnavailable", Why::RouteUnavailable),
        ("displaced", Why::Displaced),
    ] {
        let mut unit = serde_json::to_value(&save.units[1]).unwrap();
        unit["bypassStop"] = json!({"reason":wire,"endpoint":{"col":3,"row":2}});
        save.units[1] = serde_json::from_value(unit).unwrap();
        let serialized = save.to_json().unwrap();
        let parsed = GameStateDto::from_json(&serialized, serialized.len()).unwrap();
        let restored = decode_game_state(parsed).unwrap();
        assert_eq!(
            restored.units()[1].bypass_stop(),
            Some(BypassStop {
                reason,
                endpoint: HexCoord::new(3, 2),
            })
        );
        assert_eq!(encode_game_state(&restored), save);
    }
}

#[test]
fn reject_malformed_bypass_reports_wrong_workers_and_invalid_sites() {
    use aonw_contracts::{BypassStopDto, BypassStopReasonDto, CoordinateDto};
    let mut save = guard();
    let mut unit = serde_json::to_value(&save.units[1]).unwrap();
    let site = json!({"col":1,"row":1});
    for invalid in [
        json!(null),
        json!(["occupied", site]),
        json!({"reason":{"occupied":null},"endpoint":site}),
        json!({"reason":"occupied","endpoint":[1,1]}),
        json!({"reason":"occupied","endpoint":{"col":-1,"row":2}}),
        json!({"reason":"occupied","endpoint":site,"unitId":"foreign"}),
        json!({"reason":"unknown","endpoint":site}),
        json!({"reason":"occupied"}),
    ] {
        unit["bypassStop"] = invalid;
        assert!(serde_json::from_value::<UnitDto>(unit.clone()).is_err());
    }
    save.units[1].bypass_stop = Some(BypassStopDto {
        reason: BypassStopReasonDto::Occupied,
        endpoint: CoordinateDto { col: 1, row: 1 },
    });
    assert!(decode_game_state(save.clone()).is_err());
    save.units[1].kind = UnitKindDto::Worker;
    save.units[1].queued_path = save.units[0].queued_path.clone();
    assert!(decode_game_state(save.clone()).is_err());
    save.units[1].queued_path = None;
    save.units[1].bypass_stop.as_mut().unwrap().endpoint.row = 5;
    assert!(decode_game_state(save).is_err());
}

#[test]
fn repair_orders_preserve_the_remaining_route_and_reject_corrupt_progress() {
    use aonw_contracts::{CoordinateDto, WorkerJobDto};
    let mut save = guard();
    let worker = &mut save.units[1];
    worker.kind = UnitKindDto::Worker;
    worker.movement_units = 0;
    let start = CoordinateDto { col: 1, row: 1 };
    let next = CoordinateDto { col: 2, row: 1 };
    worker.activity.worker_job = Some(WorkerJobDto::RoadRepair {
        target: start,
        path: vec![start, next],
        remaining_turns: 2,
        total_turns: 3,
    });
    let wire = save.to_json().unwrap();
    let parsed = GameStateDto::from_json(&wire, wire.len()).unwrap();
    let state = decode_game_state(parsed).unwrap();
    assert_eq!(encode_game_state(&state), save);
    for (field, invalid) in [
        ("path", json!([next, start])),
        ("path", json!([start, start])),
        ("path", json!([start, CoordinateDto { col: 4, row: 4 }])),
        ("remainingTurns", json!(1)),
        ("totalTurns", json!(1)),
    ] {
        let mut bad = save.clone();
        let mut job = serde_json::to_value(&bad.units[1].activity.worker_job).unwrap();
        job[field] = invalid;
        bad.units[1].activity.worker_job = serde_json::from_value(job).unwrap();
        assert!(decode_game_state(bad).is_err());
    }
}

#[test]
fn repair_stops_remain_distinct_from_bypasses_and_forbid_anchor_loss() {
    use aonw_domain::BypassStopReason;
    let mut save = guard();
    save.units[1].kind = UnitKindDto::Worker;
    assert!(!save.to_json().unwrap().contains("repairStop"));
    let mut unit = serde_json::to_value(&save.units[1]).unwrap();
    unit["repairStop"] = json!({"reason":"occupied","endpoint":{"col":3,"row":2}});
    save.units[1] = serde_json::from_value(unit.clone()).unwrap();
    let restored = decode_game_state(save.clone()).unwrap();
    assert_eq!(
        restored.units()[1].repair_stop().unwrap().reason,
        BypassStopReason::Occupied
    );
    assert_eq!(encode_game_state(&restored), save);
    assert!(restored.units()[1].bypass_stop().is_none());
    save.units[1].bypass_stop = save.units[1].repair_stop;
    assert!(decode_game_state(save).is_err());
    unit["repairStop"]["reason"] = json!("anchorLost");
    assert!(serde_json::from_value::<UnitDto>(unit).is_err());
}

#[test]
fn improvement_repair_save_preserves_the_original_kind_route_and_private_stop() {
    use aonw_contracts::{
        BypassStopDto, BypassStopReasonDto, CoordinateDto, FieldImprovementKindDto, WorkerJobDto,
    };
    let mut save = guard();
    let worker = &mut save.units[1];
    worker.kind = UnitKindDto::Worker;
    worker.movement_units = 0;
    let start = CoordinateDto { col: 1, row: 1 };
    let next = CoordinateDto { col: 2, row: 1 };
    worker.activity.worker_job = Some(WorkerJobDto::ImprovementRepair {
        target: start,
        path: vec![start, next],
        improvement: FieldImprovementKindDto::OilWell,
        remaining_turns: 2,
        total_turns: 3,
    });
    let wire = save.to_json().unwrap();
    assert!(!wire.contains("improvementRepairStop"));
    let parsed = GameStateDto::from_json(&wire, wire.len()).unwrap();
    assert_eq!(encode_game_state(&decode_game_state(parsed).unwrap()), save);
    let mut invalid = save.clone();
    invalid.units[1].row = 2;
    assert!(decode_game_state(invalid).is_err());
    save.units[1].improvement_repair_stop = Some(BypassStopDto {
        reason: BypassStopReasonDto::Occupied,
        endpoint: next,
    });
    assert!(decode_game_state(save.clone()).is_err());
    save.units[1].activity.worker_job = None;
    let wire = save.to_json().unwrap();
    let parsed = GameStateDto::from_json(&wire, wire.len()).unwrap();
    let state = decode_game_state(parsed).unwrap();
    assert_eq!(encode_game_state(&state), save);
    assert!(state.units()[1].repair_stop().is_none());
    assert!(state.units()[1].bypass_stop().is_none());
    let mut unit = serde_json::to_value(&save.units[1]).unwrap();
    unit["improvementRepairStop"]["reason"] = json!("anchorLost");
    assert!(serde_json::from_value::<UnitDto>(unit).is_err());
    save.units[1].repair_stop = save.units[1].improvement_repair_stop;
    assert!(decode_game_state(save).is_err());
}

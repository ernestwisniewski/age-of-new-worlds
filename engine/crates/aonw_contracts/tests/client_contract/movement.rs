use aonw_contracts::client::{
    ClientQueryResultDto, ClientResponseBodyDto, MovementStepViewDto, ReachableTileViewDto,
};

use super::{coordinate, stamp};

pub(super) fn responses() -> Vec<ClientResponseBodyDto> {
    let query_stamp = stamp();
    vec![
        ClientResponseBodyDto::Query {
            result: ClientQueryResultDto::Reachable {
                stamp: query_stamp.clone(),
                unit_id: "unit-1".to_owned(),
                available_movement_units: 8,
                has_queued_path: false,
                tiles: vec![ReachableTileViewDto {
                    coordinate: coordinate(4, 4),
                    cost_units: 2,
                    exhausts_movement: false,
                }],
            },
        },
        ClientResponseBodyDto::Query {
            result: ClientQueryResultDto::RoutePlan {
                stamp: query_stamp,
                unit_id: "unit-1".to_owned(),
                target: coordinate(4, 4),
                destination: coordinate(4, 4),
                total_cost_units: 2,
                available_movement_units: 8,
                remaining_movement_units: 6,
                estimated_turns: 1,
                step_turns: vec![1],
                road_step_indices: vec![],
                steps: vec![MovementStepViewDto {
                    coordinate: coordinate(4, 4),
                    enter_cost_units: 2,
                    cumulative_cost_units: 2,
                }],
            },
        },
    ]
}

#[test]
fn return_to_supply_accepts_only_revision_unit_and_target() {
    use aonw_contracts::client::ClientCommandDto;
    use serde_json::json;

    let mut command = json!({
        "type":"returnToSupply", "expectedRevision":7, "unitId":"guard",
        "target":{"col":2,"row":0}
    });
    let decoded: ClientCommandDto = serde_json::from_value(command.clone()).unwrap();
    assert!(matches!(decoded, ClientCommandDto::ReturnToSupply { .. }));
    assert_eq!(serde_json::to_value(decoded).unwrap(), command);
    command["path"] = json!([]);
    assert!(serde_json::from_value::<ClientCommandDto>(command).is_err());
}

#[test]
fn persisted_and_owner_route_flags_must_be_true_or_absent() {
    use aonw_contracts::{QueuedMovePathDto, client::QueuedRouteViewDto};
    use serde_json::json;

    let legacy = json!({"targetCol":2,"targetRow":0,"steps":[]});
    let route = serde_json::from_value::<QueuedMovePathDto>(legacy.clone()).unwrap();
    assert!(!route.supply_recovery);
    assert_eq!(serde_json::to_value(route).unwrap(), legacy);
    for value in [json!(false), json!(null), json!(1), json!("true")] {
        let mut saved = legacy.clone();
        saved["supplyRecovery"] = value;
        assert!(serde_json::from_value::<QueuedMovePathDto>(saved.clone()).is_err());
        saved["stepTurns"] = json!([]);
        saved["roadStepIndices"] = json!([]);
        assert!(serde_json::from_value::<QueuedRouteViewDto>(saved).is_err());
    }
}

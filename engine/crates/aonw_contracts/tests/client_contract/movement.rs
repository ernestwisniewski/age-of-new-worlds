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
fn return_to_supply_preserves_legacy_commands_and_optional_stop_reporting() {
    use aonw_contracts::client::ClientCommandDto;
    use serde_json::json;

    let mut command = json!({
        "type":"returnToSupply", "expectedRevision":7, "unitId":"guard",
        "target":{"col":2,"row":0}
    });
    let decoded: ClientCommandDto = serde_json::from_value(command.clone()).unwrap();
    assert!(matches!(
        decoded,
        ClientCommandDto::ReturnToSupply {
            report_stop: false,
            ..
        }
    ));
    assert_eq!(serde_json::to_value(decoded).unwrap(), command);
    for value in [json!(false), json!(null), json!(1), json!("true")] {
        command["reportStop"] = value;
        assert!(serde_json::from_value::<ClientCommandDto>(command.clone()).is_err());
    }
    command["reportStop"] = json!(true);
    let decoded: ClientCommandDto = serde_json::from_value(command.clone()).unwrap();
    assert!(matches!(
        decoded,
        ClientCommandDto::ReturnToSupply {
            report_stop: true,
            ..
        }
    ));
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

#[test]
fn only_canonical_supply_routes_can_request_stop_reporting() {
    use aonw_contracts::{QueuedMovePathDto, client::QueuedRouteViewDto};
    use serde_json::json;

    let mut route = json!({"targetCol":2,"targetRow":0,"steps":[],"reportStop":true});
    assert!(serde_json::from_value::<QueuedMovePathDto>(route.clone()).is_err());
    route["supplyRecovery"] = json!(true);
    let parsed = serde_json::from_value::<QueuedMovePathDto>(route.clone()).unwrap();
    assert!(parsed.report_stop);
    assert_eq!(serde_json::to_value(parsed).unwrap(), route);
    for value in [json!(false), json!(null), json!(1), json!("true")] {
        let mut invalid = route.clone();
        invalid["reportStop"] = value;
        assert!(serde_json::from_value::<QueuedMovePathDto>(invalid).is_err());
    }
    route["stepTurns"] = json!([]);
    route["roadStepIndices"] = json!([]);
    assert!(serde_json::from_value::<QueuedRouteViewDto>(route).is_err());
}

#[test]
fn owner_supply_return_stop_requires_an_unsupplied_unit_without_orders() {
    use aonw_contracts::client::PlayerUnitViewDto;
    use serde_json::json;

    let mut unit = json!({
        "id":"guard","ownerPlayerId":"owner","kind":"warrior","name":"Guard",
        "coordinate":{"col":0,"row":1},"movementUnits":8,"posture":"active",
        "threatenedHexes":[],"ownedDetails":{
            "needsArmySupply":true,"supplyReturnStop":"enemyRange","army":[],
            "canOfferCityFounding":false,"canExcavateArtifact":false,"canStoreArtifact":false,
            "workerBuildCharges":0,"experiencePoints":0
        }
    });
    let decoded: PlayerUnitViewDto = serde_json::from_value(unit.clone()).unwrap();
    assert_eq!(
        serde_json::to_value(decoded).unwrap()["ownedDetails"]["supplyReturnStop"],
        "enemyRange"
    );
    for (key, value) in [
        ("hasArmySupply", json!(true)),
        ("workerAssignment", json!({"col":0,"row":1})),
        (
            "queuedPath",
            json!({"targetCol":2,"targetRow":1,"steps":[],"stepTurns":[],"roadStepIndices":[]}),
        ),
        ("supplyReturnStop", json!(null)),
        ("supplyReturnStop", json!("unknown")),
    ] {
        let mut invalid = unit.clone();
        invalid["ownedDetails"][key] = value;
        assert!(serde_json::from_value::<PlayerUnitViewDto>(invalid).is_err());
    }
    unit["ownedDetails"]
        .as_object_mut()
        .unwrap()
        .remove("needsArmySupply");
    assert!(serde_json::from_value::<PlayerUnitViewDto>(unit).is_err());
}

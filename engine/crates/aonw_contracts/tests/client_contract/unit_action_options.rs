use aonw_contracts::client::{ClientRequestDto, ClientResponseDto};
use serde_json::{Value, json};

const REQUEST: &str =
    include_str!("../../../../fixtures/client_protocol/unit_action_options_request.json");
const RESPONSE: &str =
    include_str!("../../../../fixtures/client_protocol/unit_action_options_response.json");

#[test]
fn routine_action_query_documents_round_trip_exactly() {
    let request = ClientRequestDto::from_json(REQUEST).expect("request");
    let response = ClientResponseDto::from_json(RESPONSE).expect("response");
    assert_eq!(
        serde_json::from_str::<Value>(&request.to_json().expect("request JSON")).unwrap(),
        serde_json::from_str::<Value>(REQUEST).unwrap()
    );
    assert_eq!(
        serde_json::from_str::<Value>(&response.to_json().expect("response JSON")).unwrap(),
        serde_json::from_str::<Value>(RESPONSE).unwrap()
    );
}

#[test]
fn routine_action_result_requires_every_fact_and_exact_wire_types() {
    for (field, invalid) in [
        ("canFortify", json!(1)),
        ("canSkip", json!(1)),
        ("canCancel", json!(1)),
        ("canHeal", json!(1)),
        ("activeOrder", json!(1)),
        ("queuedMove", json!(1)),
        ("fortifyRejectionCode", json!(1)),
        ("skipRejectionCode", json!(1)),
        ("cancelRejectionCode", json!(1)),
        ("isTurnSkipped", json!(1)),
        ("hasCancelableOrder", json!(1)),
        ("movementUnits", json!(-1)),
        ("maximumMovementUnits", json!(-1)),
        ("movementUnitsPerPoint", json!(-1)),
        ("attack", json!(null)),
    ] {
        let mut missing: Value = serde_json::from_str(RESPONSE).unwrap();
        missing["outcome"]["response"]["result"]
            .as_object_mut()
            .unwrap()
            .remove(field);
        assert!(
            ClientResponseDto::from_json(&missing.to_string()).is_err(),
            "missing {field}"
        );
        let mut value: Value = serde_json::from_str(RESPONSE).unwrap();
        value["outcome"]["response"]["result"][field] = invalid;
        assert!(
            ClientResponseDto::from_json(&value.to_string()).is_err(),
            "invalid {field}"
        );
    }
    let mut value: Value = serde_json::from_str(RESPONSE).unwrap();
    value["outcome"]["response"]["result"]["fortifyRejectionCode"] = json!("future_blocker");
    assert!(ClientResponseDto::from_json(&value.to_string()).is_err());
    value["outcome"]["response"]["result"]["fortifyRejectionCode"] = Value::Null;
    value["outcome"]["response"]["result"]["privateTarget"] = json!("hidden");
    assert!(ClientResponseDto::from_json(&value.to_string()).is_err());
}

#[test]
fn attack_options_require_closed_nested_capability_and_target_documents() {
    for (field, invalid) in [
        ("supportsAttack", json!(1)),
        ("canStartTargeting", json!(1)),
        ("rejectionCode", json!("private_future_blocker")),
        ("targets", json!(null)),
    ] {
        let mut missing: Value = serde_json::from_str(RESPONSE).unwrap();
        missing["outcome"]["response"]["result"]["attack"]
            .as_object_mut()
            .unwrap()
            .remove(field);
        assert!(
            ClientResponseDto::from_json(&missing.to_string()).is_err(),
            "missing attack {field}"
        );
        let mut invalid_document: Value = serde_json::from_str(RESPONSE).unwrap();
        invalid_document["outcome"]["response"]["result"]["attack"][field] = invalid;
        assert!(
            ClientResponseDto::from_json(&invalid_document.to_string()).is_err(),
            "invalid attack {field}"
        );
    }
    for target in [
        json!({"coordinate": {"col": 1, "row": 0}}),
        json!({"target": {"type": "unit", "unitId": "enemy-1"}}),
        json!({"coordinate": {"col": 1, "row": 0}, "target": {"type": "future", "unitId": "enemy-1"}}),
        json!({"coordinate": {"col": 1, "row": 0}, "target": {"type": "unit", "unitId": "enemy-1", "secret": "enemy-2"}}),
        json!({"coordinate": {"col": 1, "row": 0, "secret": true}, "target": {"type": "city", "cityId": "enemy-city-1"}}),
        json!({"coordinate": {"col": 1, "row": 0}, "target": {"type": "city", "cityId": "enemy-city-1"}, "secret": true}),
    ] {
        let mut value: Value = serde_json::from_str(RESPONSE).unwrap();
        value["outcome"]["response"]["result"]["attack"]["targets"] = json!([target]);
        assert!(ClientResponseDto::from_json(&value.to_string()).is_err());
    }
    let mut value: Value = serde_json::from_str(RESPONSE).unwrap();
    value["outcome"]["response"]["result"]["attack"]["secretTargets"] = json!(["enemy-2"]);
    assert!(ClientResponseDto::from_json(&value.to_string()).is_err());
}

#[test]
fn active_order_requires_closed_kinds_commands_and_explicit_nullable_blocker() {
    for (kind, command) in [
        ("founding", "unitCancel"),
        ("autoExplore", "unitCancel"),
        ("autoWork", "unitCancel"),
        ("workerJob", "workerJobCancel"),
        ("workerAssignment", "workerAssignmentCancel"),
        ("excavation", "unitCancel"),
        ("healing", "unitCancel"),
        ("fortification", "unitCancel"),
        ("other", "unitCancel"),
    ] {
        let mut value: Value = serde_json::from_str(RESPONSE).unwrap();
        value["outcome"]["response"]["result"]["activeOrder"] = json!({
            "kind": kind, "cancelCommand": command, "cancellationRejectionCode": null,
        });
        let parsed = ClientResponseDto::from_json(&value.to_string()).expect("closed mode");
        assert_eq!(
            serde_json::from_str::<Value>(&parsed.to_json().unwrap()).unwrap(),
            value
        );
        for (field, invalid) in [
            ("kind", json!("futureMode")),
            ("cancelCommand", json!("futureCancel")),
            ("cancellationRejectionCode", json!("private_future_blocker")),
        ] {
            let mut missing = value.clone();
            missing["outcome"]["response"]["result"]["activeOrder"]
                .as_object_mut()
                .unwrap()
                .remove(field);
            assert!(ClientResponseDto::from_json(&missing.to_string()).is_err());
            let mut wrong = value.clone();
            wrong["outcome"]["response"]["result"]["activeOrder"][field] = invalid;
            assert!(ClientResponseDto::from_json(&wrong.to_string()).is_err());
        }
        value["outcome"]["response"]["result"]["activeOrder"]["secret"] = json!(true);
        assert!(ClientResponseDto::from_json(&value.to_string()).is_err());
    }
}

#[test]
fn queued_move_requires_explicit_nullable_positive_future_turns() {
    for future in [Value::Null, json!(1), json!(u32::MAX)] {
        let mut value: Value = serde_json::from_str(RESPONSE).unwrap();
        value["outcome"]["response"]["result"]["queuedMove"] = json!({"futureTurns": future});
        assert!(ClientResponseDto::from_json(&value.to_string()).is_ok());
    }
    for movement in [
        json!({}),
        json!({"futureTurns": 0}),
        json!({"futureTurns": -1}),
        json!({"futureTurns": 1.0}),
        json!({"futureTurns": "1"}),
        json!({"futureTurns": false}),
        json!({"futureTurns": 1, "secret": true}),
    ] {
        let mut value: Value = serde_json::from_str(RESPONSE).unwrap();
        value["outcome"]["response"]["result"]["queuedMove"] = movement;
        assert!(ClientResponseDto::from_json(&value.to_string()).is_err());
    }
}

#[test]
fn previous_client_api_is_rejected_for_new_action_options_shape() {
    for document in [REQUEST, RESPONSE] {
        let mut value: Value = serde_json::from_str(document).unwrap();
        value["apiVersion"] = json!(46);
        if document == REQUEST {
            assert!(matches!(
                ClientRequestDto::from_json(&value.to_string()),
                Err(
                    aonw_contracts::client::ClientCodecError::UnsupportedVersion {
                        found: 46,
                        supported: 47
                    }
                )
            ));
        } else {
            assert!(matches!(
                ClientResponseDto::from_json(&value.to_string()),
                Err(
                    aonw_contracts::client::ClientCodecError::UnsupportedVersion {
                        found: 46,
                        supported: 47
                    }
                )
            ));
        }
    }
}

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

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

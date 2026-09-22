use aonw_contracts::client::{ClientRequestDto, ClientResponseDto};
use serde_json::{Value, json};

const REQUEST: &str =
    include_str!("../../../../fixtures/client_protocol/diplomacy_history_request.json");
const RESPONSE: &str =
    include_str!("../../../../fixtures/client_protocol/diplomacy_history_response.json");

#[test]
fn history_request_is_closed_and_requires_explicit_nullable_cursor() {
    let parsed = ClientRequestDto::from_json(REQUEST).unwrap();
    assert_eq!(
        serde_json::to_value(parsed).unwrap(),
        serde_json::from_str::<Value>(REQUEST).unwrap()
    );
    for field in ["expectedRevision", "counterpartPlayerId", "beforeOrdinal"] {
        let mut value: Value = serde_json::from_str(REQUEST).unwrap();
        value["request"]["query"]
            .as_object_mut()
            .unwrap()
            .remove(field);
        assert!(ClientRequestDto::from_json(&value.to_string()).is_err());
    }
    let mut value: Value = serde_json::from_str(REQUEST).unwrap();
    value["request"]["query"]["actorPlayerId"] = json!("foreign");
    assert!(ClientRequestDto::from_json(&value.to_string()).is_err());
}

#[test]
fn history_response_rejects_missing_fields_unknown_fields_and_private_source_ids() {
    let parsed = ClientResponseDto::from_json(RESPONSE).unwrap();
    assert_eq!(
        serde_json::to_value(parsed).unwrap(),
        serde_json::from_str::<Value>(RESPONSE).unwrap()
    );
    let original: Value = serde_json::from_str(RESPONSE).unwrap();
    for pointer in [
        "/outcome/response/result",
        "/outcome/response/result/points/0",
    ] {
        for field in original
            .pointer(pointer)
            .unwrap()
            .as_object()
            .unwrap()
            .keys()
        {
            let mut value = original.clone();
            value
                .pointer_mut(pointer)
                .unwrap()
                .as_object_mut()
                .unwrap()
                .remove(field);
            assert!(
                ClientResponseDto::from_json(&value.to_string()).is_err(),
                "{pointer}/{field}"
            );
        }
        let mut value = original.clone();
        value.pointer_mut(pointer).unwrap()["sourceId"] = json!("canonical-secret");
        assert!(ClientResponseDto::from_json(&value.to_string()).is_err());
    }
}

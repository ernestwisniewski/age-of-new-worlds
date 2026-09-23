use aonw_contracts::client::{ClientRequestDto, ClientResponseDto};
use serde_json::{Value, json};

const REQUEST: &str =
    include_str!("../../../../fixtures/client_protocol/resource_trade_offers_request.json");
const RESPONSE: &str =
    include_str!("../../../../fixtures/client_protocol/resource_trade_offers_response.json");

#[test]
fn trade_request_requires_revision_and_contact_without_actor_override() {
    let parsed = ClientRequestDto::from_json(REQUEST).unwrap();
    assert_eq!(
        serde_json::to_value(parsed).unwrap(),
        serde_json::from_str::<Value>(REQUEST).unwrap()
    );
    for field in ["expectedRevision", "counterpartPlayerId"] {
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
fn trade_response_requires_closed_recipient_offer_terms() {
    let parsed = ClientResponseDto::from_json(RESPONSE).unwrap();
    assert_eq!(
        serde_json::to_value(parsed).unwrap(),
        serde_json::from_str::<Value>(RESPONSE).unwrap()
    );
    let original: Value = serde_json::from_str(RESPONSE).unwrap();
    for pointer in [
        "/outcome/response/result",
        "/outcome/response/result/exchanges/0",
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
        value.pointer_mut(pointer).unwrap()["foreignInventory"] = json!("canonical-secret");
        assert!(ClientResponseDto::from_json(&value.to_string()).is_err());
    }
}

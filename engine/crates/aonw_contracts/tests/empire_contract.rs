//! Closed empire query with fixtures shared by Rust and Dart.
use aonw_contracts::client::{CLIENT_API_VERSION, ClientRequestDto, ClientResponseDto};
use serde_json::{Value, json};
const RESPONSE: &str =
    include_str!("../../../fixtures/client_protocol/empire_overview_response.json");
const REQUEST: &str =
    include_str!("../../../fixtures/client_protocol/empire_overview_request.json");
#[test]
fn shared_empire_fixtures_round_trip() {
    let response = ClientResponseDto::from_json(RESPONSE).unwrap();
    assert_eq!(serde_json::to_value(response).unwrap(), fixture());
    let request = ClientRequestDto::from_json(REQUEST).unwrap();
    assert_eq!(
        serde_json::to_value(request).unwrap(),
        serde_json::from_str::<Value>(REQUEST).unwrap()
    );
}
#[test]
fn empire_objects_reject_missing_and_unknown_fields() {
    for pointer in [
        "/outcome/response/result",
        "/outcome/response/result/stamp",
        "/outcome/response/result/statistics",
        "/outcome/response/result/units/0",
        "/outcome/response/result/cities/0",
    ] {
        let original = fixture();
        for key in original
            .pointer(pointer)
            .unwrap()
            .as_object()
            .unwrap()
            .keys()
        {
            let mut missing = original.clone();
            missing
                .pointer_mut(pointer)
                .unwrap()
                .as_object_mut()
                .unwrap()
                .remove(key);
            invalid(&missing);
        }
        let mut unknown = original;
        unknown
            .pointer_mut(pointer)
            .unwrap()
            .as_object_mut()
            .unwrap()
            .insert("foreignSecret".into(), json!(1));
        invalid(&unknown);
    }
}
#[test]
fn empire_scalars_versions_and_actor_override_fail_closed() {
    for (pointer, value) in [
        ("/outcome/response/result/units/0/work", json!("sleeping")),
        ("/outcome/response/result/statistics/units", json!(-1)),
        ("/outcome/response/result/cities/0/gold", json!(0.5)),
        ("/apiVersion", json!(CLIENT_API_VERSION - 1)),
    ] {
        let mut original = fixture();
        *original.pointer_mut(pointer).unwrap() = value;
        invalid(&original);
    }
    for query in [
        json!({"type":"empireOverview"}),
        json!({"type":"empireOverview","expectedRevision":-1}),
        json!({"type":"empireOverview","expectedRevision":8,"actorPlayerId":"other"}),
    ] {
        assert!(
            ClientRequestDto::from_json(
                &json!({"apiVersion":CLIENT_API_VERSION,"request":{"type":"query","query":query}})
                    .to_string()
            )
            .is_err()
        );
    }
}
fn fixture() -> Value {
    serde_json::from_str(RESPONSE).unwrap()
}
fn invalid(value: &Value) {
    assert!(
        ClientResponseDto::from_json(&value.to_string()).is_err(),
        "{value}"
    );
}

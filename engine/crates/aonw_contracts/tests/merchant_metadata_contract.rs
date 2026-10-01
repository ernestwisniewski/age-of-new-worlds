//! Strict transport metadata for native merchant action availability and timing.
use aonw_contracts::client::{CLIENT_API_VERSION, ClientResponseDto};
use serde_json::{Value, json};

const RESPONSE: &str =
    include_str!("../../../fixtures/client_protocol/unit_logistics_options_response.json");

#[test]
fn merchant_metadata_fixture_round_trips_without_loss() {
    let response = ClientResponseDto::from_json(RESPONSE).expect("current fixture");
    assert_eq!(serde_json::to_value(response).expect("encode"), fixture());
}

#[test]
fn merchant_availability_and_scale_are_required_and_closed() {
    for field in [
        "movementUnitsPerPoint",
        "merchantRouteAvailability",
        "merchantTravelAvailability",
    ] {
        let mut missing = fixture();
        missing["outcome"]["response"]["result"]
            .as_object_mut()
            .expect("result")
            .remove(field);
        assert!(
            ClientResponseDto::from_json(&missing.to_string()).is_err(),
            "{field}"
        );
    }
    for field in ["merchantRouteAvailability", "merchantTravelAvailability"] {
        for invalid in [Value::Null, json!(1), json!("guessedReason")] {
            let mut source = fixture();
            source["outcome"]["response"]["result"][field] = invalid;
            assert!(ClientResponseDto::from_json(&source.to_string()).is_err());
        }
    }
    for version in [CLIENT_API_VERSION - 1, CLIENT_API_VERSION + 1] {
        let mut source = fixture();
        source["apiVersion"] = json!(version);
        assert!(ClientResponseDto::from_json(&source.to_string()).is_err());
    }
}

#[test]
fn merchant_eta_is_required_and_strictly_unsigned() {
    for list in ["merchantRouteDestinations", "merchantTravelDestinations"] {
        let mut missing = fixture();
        missing["outcome"]["response"]["result"][list][0]
            .as_object_mut()
            .expect("candidate")
            .remove("estimatedTurns");
        assert!(ClientResponseDto::from_json(&missing.to_string()).is_err());
        for invalid in [
            Value::Null,
            json!(-1),
            json!(1.5),
            json!("2"),
            json!(u64::from(u32::MAX) + 1),
        ] {
            let mut source = fixture();
            source["outcome"]["response"]["result"][list][0]["estimatedTurns"] = invalid;
            assert!(ClientResponseDto::from_json(&source.to_string()).is_err());
        }
    }
}

fn fixture() -> Value {
    serde_json::from_str(RESPONSE).expect("JSON")
}

use aonw_contracts::client::{ClientRequestDto, ClientResponseDto};
use serde_json::{Value, json};

const REQUESTS: [&str; 2] = [
    include_str!("../../../../fixtures/client_protocol/activity_history_request.json"),
    include_str!("../../../../fixtures/client_protocol/activity_timeline_request.json"),
];
const RESPONSES: [&str; 2] = [
    include_str!("../../../../fixtures/client_protocol/activity_history_response.json"),
    include_str!("../../../../fixtures/client_protocol/activity_timeline_response.json"),
];

#[test]
fn activity_queries_are_closed_and_never_accept_a_recipient_override() {
    for document in REQUESTS {
        let original: Value = serde_json::from_str(document).unwrap();
        assert_eq!(
            serde_json::to_value(ClientRequestDto::from_json(document).unwrap()).unwrap(),
            original
        );
        for field in original["request"]["query"].as_object().unwrap().keys() {
            let mut value = original.clone();
            value["request"]["query"]
                .as_object_mut()
                .unwrap()
                .remove(field);
            assert!(
                ClientRequestDto::from_json(&value.to_string()).is_err(),
                "{field}"
            );
        }
        for field in ["recipientPlayerId", "actorPlayerId", "activityHistory"] {
            let mut value = original.clone();
            value["request"]["query"][field] = json!("foreign");
            assert!(ClientRequestDto::from_json(&value.to_string()).is_err());
        }
    }
    for (field, invalid) in [("category", json!("secret")), ("beforeSequence", json!(-1))] {
        let mut value: Value = serde_json::from_str(REQUESTS[0]).unwrap();
        value["request"]["query"][field] = invalid;
        assert!(ClientRequestDto::from_json(&value.to_string()).is_err());
    }
}

#[test]
fn activity_responses_require_all_public_metadata_and_reject_extra_context() {
    for (document, nested) in RESPONSES.into_iter().zip(["entries", "points"]) {
        let original: Value = serde_json::from_str(document).unwrap();
        assert_eq!(
            serde_json::to_value(ClientResponseDto::from_json(document).unwrap()).unwrap(),
            original
        );
        let paths = [
            "/outcome/response/result".to_owned(),
            format!("/outcome/response/result/{nested}/0"),
        ];
        for path in paths {
            for field in original.pointer(&path).unwrap().as_object().unwrap().keys() {
                let mut value = original.clone();
                value
                    .pointer_mut(&path)
                    .unwrap()
                    .as_object_mut()
                    .unwrap()
                    .remove(field);
                assert!(
                    ClientResponseDto::from_json(&value.to_string()).is_err(),
                    "{path}/{field}"
                );
            }
            let mut value = original.clone();
            value.pointer_mut(&path).unwrap()["canonicalState"] = json!("hidden");
            assert!(ClientResponseDto::from_json(&value.to_string()).is_err());
        }
    }
}

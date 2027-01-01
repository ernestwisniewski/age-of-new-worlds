use aonw_contracts::client::{CLIENT_API_VERSION, ClientRequestDto, ClientResponseDto};
use serde_json::{Value, json};

const REQUEST: &str =
    include_str!("../../../../fixtures/client_protocol/unit_action_options_request.json");
const RESPONSE: &str =
    include_str!("../../../../fixtures/client_protocol/unit_action_options_response.json");

#[test]
fn road_impact_is_bounded_and_present_for_exactly_one_available_action() {
    for action in ["canPillageRoad", "canRepairRoad"] {
        let mut document: Value = serde_json::from_str(RESPONSE).unwrap();
        document["outcome"]["response"]["result"][action] = json!(true);
        assert!(ClientResponseDto::from_json(&document.to_string()).is_err());
        for invalid in [
            Value::Null,
            json!([1, 2]),
            json!({"cities": 1}),
            json!({"cities": -1, "units": 2}),
            json!({"cities": u64::from(u32::MAX) + 1, "units": 0}),
            json!({"cities": 1, "units": 4097}),
            json!({"cities": 1, "units": 1, "owner": "secret"}),
        ] {
            document["outcome"]["response"]["result"]["roadImpact"] = invalid;
            assert!(ClientResponseDto::from_json(&document.to_string()).is_err());
        }
        for valid in [
            json!({"cities": 0, "units": 0}),
            json!({"cities": 2, "units": 3}),
            json!({"cities": u32::MAX, "units": 4096}),
        ] {
            document["outcome"]["response"]["result"]["roadImpact"] = valid;
            let parsed = ClientResponseDto::from_json(&document.to_string()).unwrap();
            assert_eq!(serde_json::to_value(parsed).unwrap(), document);
        }
        for enabled in [false, true] {
            let result = &mut document["outcome"]["response"]["result"];
            result["canPillageRoad"] = json!(enabled);
            result["canRepairRoad"] = json!(enabled);
            assert!(ClientResponseDto::from_json(&document.to_string()).is_err());
        }
    }
}

#[test]
fn only_pillaged_roads_accept_the_sparse_private_damage_marker() {
    use aonw_contracts::client::RoadViewDto;
    let mut road = json!({"coordinate":{"col":3,"row":1},"condition":"pillaged"});
    let other: RoadViewDto = serde_json::from_value(road.clone()).unwrap();
    assert!(!other.owned_damage);
    assert_eq!(serde_json::to_value(other).unwrap(), road);
    for invalid in [Value::Null, json!(false), json!(1)] {
        road["ownedDamage"] = invalid;
        assert!(serde_json::from_value::<RoadViewDto>(road.clone()).is_err());
    }
    road["ownedDamage"] = json!(true);
    let own: RoadViewDto = serde_json::from_value(road.clone()).unwrap();
    assert!(own.owned_damage);
    assert_eq!(serde_json::to_value(own).unwrap(), road);
    road["network"] = json!("isolated");
    assert!(serde_json::from_value::<RoadViewDto>(road.clone()).is_err());
    road["condition"] = json!("operational");
    assert!(serde_json::from_value::<RoadViewDto>(road).is_err());
}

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
fn road_actions_bind_only_the_unit_and_revision() {
    for name in ["pillageRoad", "repairRoad"] {
        let request = json!({
            "apiVersion": CLIENT_API_VERSION,
            "request": {
                "type": "dispatch",
                "command": {"type": name, "expectedRevision": 7, "unitId": "unit-1"}
            }
        });
        let parsed = ClientRequestDto::from_json(&request.to_string()).unwrap();
        assert_eq!(
            serde_json::from_str::<Value>(&parsed.to_json().unwrap()).unwrap(),
            request
        );
        for field in ["unitId", "expectedRevision"] {
            let mut missing = request.clone();
            missing["request"]["command"]
                .as_object_mut()
                .unwrap()
                .remove(field);
            assert!(ClientRequestDto::from_json(&missing.to_string()).is_err());
        }
        let mut remote = request;
        remote["request"]["command"]["target"] = json!({"col": 9, "row": 8});
        assert!(ClientRequestDto::from_json(&remote.to_string()).is_err());
    }
}

#[test]
fn routine_action_result_requires_every_fact_and_exact_wire_types() {
    for (field, invalid) in [
        ("canFortify", json!(1)),
        ("canPillageRoad", json!(1)),
        ("canRepairRoad", json!("true")),
        ("canSkip", json!(1)),
        ("canCancel", json!(1)),
        ("canHeal", json!(1)),
        ("hitPoints", json!(-1)),
        ("maximumHitPoints", json!(true)),
        ("queuedMove", json!(1)),
        ("fortifyRejectionCode", json!(1)),
        ("skipRejectionCode", json!(1)),
        ("cancelRejectionCode", json!(1)),
        ("workerJobCancelRejectionCode", json!(1)),
        ("workerAssignmentCancelRejectionCode", json!(false)),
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
    let mut legacy: Value = serde_json::from_str(RESPONSE).unwrap();
    legacy["outcome"]["response"]["result"]["attack"]["canStartTargeting"] = json!(true);
    assert!(ClientResponseDto::from_json(&legacy.to_string()).is_err());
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
fn worker_cancellation_codes_are_independent_and_explicitly_nullable() {
    for (job, assignment) in [
        (Value::Null, Value::Null),
        (json!("worker_job_not_active"), Value::Null),
        (Value::Null, json!("worker_assignment_not_active")),
        (
            json!("turn_player_not_active"),
            json!("turn_player_not_active"),
        ),
    ] {
        let mut value: Value = serde_json::from_str(RESPONSE).unwrap();
        let result = &mut value["outcome"]["response"]["result"];
        result["workerJobCancelRejectionCode"] = job;
        result["workerAssignmentCancelRejectionCode"] = assignment;
        let parsed = ClientResponseDto::from_json(&value.to_string()).expect("worker blockers");
        assert_eq!(
            serde_json::from_str::<Value>(&parsed.to_json().unwrap()).unwrap(),
            value
        );
    }
}

#[test]
fn action_options_reject_unknown_blockers_and_presentation_fields() {
    for (field, invalid) in [
        ("workerJobCancelRejectionCode", json!("future_blocker")),
        (
            "workerAssignmentCancelRejectionCode",
            json!("future_blocker"),
        ),
        ("activeOrder", Value::Null),
        ("orderFacts", json!({})),
        ("cancelCommand", json!("unitCancel")),
        ("pendingSelection", json!("attackTargeting")),
        ("hasFoundingDraft", json!(true)),
    ] {
        let mut value: Value = serde_json::from_str(RESPONSE).unwrap();
        value["outcome"]["response"]["result"][field] = invalid;
        assert!(
            ClientResponseDto::from_json(&value.to_string()).is_err(),
            "unexpected {field}"
        );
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
fn previous_client_api_is_rejected_for_action_options() {
    const PREVIOUS: u16 = CLIENT_API_VERSION - 1;
    for document in [REQUEST, RESPONSE] {
        let mut value: Value = serde_json::from_str(document).unwrap();
        value["apiVersion"] = json!(PREVIOUS);
        if document == REQUEST {
            assert!(matches!(
                ClientRequestDto::from_json(&value.to_string()),
                Err(
                    aonw_contracts::client::ClientCodecError::UnsupportedVersion {
                        found: PREVIOUS,
                        supported: CLIENT_API_VERSION
                    }
                )
            ));
        } else {
            assert!(matches!(
                ClientResponseDto::from_json(&value.to_string()),
                Err(
                    aonw_contracts::client::ClientCodecError::UnsupportedVersion {
                        found: PREVIOUS,
                        supported: CLIENT_API_VERSION
                    }
                )
            ));
        }
    }
}

#[test]
fn army_supply_is_optional_but_must_be_a_coherent_closed_report_when_present() {
    let mut value: Value = serde_json::from_str(RESPONSE).unwrap();
    let result = &mut value["outcome"]["response"]["result"];
    let road = result.as_object_mut().unwrap().remove("supply").unwrap();
    let mut layer = result.as_object_mut().unwrap().remove("supplyMap").unwrap();
    assert!(ClientResponseDto::from_json(&value.to_string()).is_ok());

    assert!(ClientResponseDto::from_json(RESPONSE).is_ok());
    layer["path"] = json!([]);
    value["outcome"]["response"]["result"]["supplyMap"] = layer;
    let mut check = |report: Value, valid: bool| {
        value["outcome"]["response"]["result"]["supply"] = report;
        assert_eq!(
            ClientResponseDto::from_json(&value.to_string()).is_ok(),
            valid,
            "{value}"
        );
    };
    check(Value::Null, false);
    for status in ["cut", "noRoad", "outOfRange"] {
        check(
            json!({
                "status":status, "source":null, "distance":null, "range":null, "recoveryPerTurn":1
            }),
            true,
        );
    }
    for (field, invalid) in [
        ("source", Value::Null),
        ("distance", json!(2)),
        ("range", json!(2)),
        ("status", json!("cut")),
        ("status", json!("unknown")),
        ("recoveryPerTurn", json!(1)),
        ("blockader", json!("hidden-unit")),
    ] {
        let mut bad = road.clone();
        bad[field] = invalid;
        check(bad, false);
    }
    for field in road.as_object().unwrap().keys() {
        let mut bad = road.clone();
        bad.as_object_mut().unwrap().remove(field);
        check(bad, false);
    }
}

#[test]
fn supply_layer_requires_a_matching_report_unique_areas_and_connected_delivery() {
    let document: Value = serde_json::from_str(RESPONSE).unwrap();
    let invalid = |field: &str, data: Value| {
        let mut bad = document.clone();
        bad["outcome"]["response"]["result"]["supplyMap"][field] = data;
        assert!(
            ClientResponseDto::from_json(&bad.to_string()).is_err(),
            "{field}"
        );
    };
    invalid("city", json!([{"col":0,"row":0}]));
    invalid("road", json!([{"col":-1,"row":0}]));
    invalid(
        "path",
        json!([{"col":3,"row":0},{"col":1,"row":0},{"col":0,"row":0}]),
    );
    invalid("path", json!([{"col":3,"row":0},{"col":2,"row":0}]));
    invalid("blockades", json!([{"col":1,"row":0}]));
    invalid("privateRoute", json!([]));
    for field in ["supply", "supplyMap"] {
        let mut bad = document.clone();
        bad["outcome"]["response"]["result"]
            .as_object_mut()
            .unwrap()
            .remove(field);
        assert!(ClientResponseDto::from_json(&bad.to_string()).is_err());
    }
}

#[test]
fn return_recommendations_must_reach_coverage_without_crossing_disclosed_hazards() {
    let mut document: Value = serde_json::from_str(RESPONSE).unwrap();
    let result = &mut document["outcome"]["response"]["result"];
    result["supply"] = json!({
        "status":"outOfRange", "source":null, "distance":null, "range":null, "recoveryPerTurn":1
    });
    let origin = json!({"col":0, "row":0});
    let via = json!({"col":1, "row":0});
    let target = json!({"col":2, "row":0});
    let route = json!({
        "path":[origin, via, target], "estimatedTurns":2, "totalCostUnits":6, "recoveryPerTurn":2
    });
    result["supplyMap"] = json!({
        "city":[], "road":[target], "path":[], "blockades":[], "threatened":[],
        "recovery":route
    });
    assert!(ClientResponseDto::from_json(&document.to_string()).is_ok());
    let check = |field: &str, value: Value| {
        let mut bad = document.clone();
        bad["outcome"]["response"]["result"]["supplyMap"][field] = value;
        assert!(
            ClientResponseDto::from_json(&bad.to_string()).is_err(),
            "{bad}"
        );
    };
    check("recovery", Value::Null);
    check("road", json!([]));
    check("blockades", json!([via]));
    check("threatened", json!([target]));
    for (field, invalid) in [
        ("path", json!([origin, target])),
        ("path", json!([origin, via, origin, via, target])),
        ("estimatedTurns", json!(0)),
        ("totalCostUnits", json!(0)),
        ("recoveryPerTurn", json!(1)),
        ("extra", json!(true)),
    ] {
        let mut bad = route.clone();
        bad[field] = invalid;
        check("recovery", bad);
    }
}

#[test]
fn disruptions_are_owner_scoped_and_follow_the_selected_restoration_path() {
    let mut document: Value = serde_json::from_str(RESPONSE).unwrap();
    let result = &mut document["outcome"]["response"]["result"];
    let city = json!({"col":0, "row":0});
    let dispatch = json!({"col":0, "row":1});
    let via = json!({"col":1, "row":0});
    let end = json!({"col":2, "row":0});
    let far = json!({"col":7, "row":0});
    result["supply"] = json!({
        "status":"cut", "source":null, "distance":null, "range":null, "recoveryPerTurn":1
    });
    result["supplyMap"] = json!({
        "city":[], "road":[], "path":[city, via, end],
        "blockades":[dispatch, via, far], "threatened":[{"col":3,"row":0}],
        "pathBlockades":[dispatch, via], "disconnectedRoads":[dispatch, far],
        "cutUnitIds":["unit-1", "unit-2"]
    });
    let wire = ClientResponseDto::from_json(&document.to_string()).unwrap();
    assert_eq!(
        serde_json::from_str::<Value>(&wire.to_json().unwrap()).unwrap(),
        document
    );
    let invalid = |field: &str, data: Value| {
        let mut bad = document.clone();
        bad["outcome"]["response"]["result"]["supplyMap"][field] = data;
        assert!(
            ClientResponseDto::from_json(&bad.to_string()).is_err(),
            "{field}"
        );
    };
    for field in ["cutUnitIds", "disconnectedRoads", "pathBlockades"] {
        invalid(field, Value::Null);
    }
    for ids in [
        json!([" "]),
        json!([5]),
        json!(["unit-2"]),
        json!(["unit-1", "unit-1"]),
        json!(["unit-1", "ą".repeat(65)]),
    ] {
        invalid("cutUnitIds", ids);
    }
    invalid("disconnectedRoads", json!([{"col":3,"row":0}]));
    invalid("disconnectedRoads", json!([{"col":-1,"row":0}]));
    invalid("disconnectedRoads", json!([via, via]));
    invalid("pathBlockades", json!([dispatch, dispatch]));
    invalid("pathBlockades", json!([end]));
    invalid("pathBlockades", json!([far]));
    invalid("pathBlockades", json!([via, dispatch]));
    invalid("path", json!([]));
}

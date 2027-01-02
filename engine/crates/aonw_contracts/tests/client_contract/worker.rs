use aonw_contracts::FieldImprovementKindDto;
use aonw_contracts::client::{
    BlockedWorkerImprovementDto, ClientCommandDto, ClientQueryDto, ClientQueryResultDto,
    ClientRequestBodyDto, ClientResponseBodyDto, RoadPlanDto, WorkerAutomationActionDto,
    WorkerAutomationMetricsDto, WorkerAutomationOptionDto, WorkerImprovementBlockerDto,
    WorkerImprovementOptionDto, YieldValueDto,
};

use super::{coordinate, stamp};

pub(super) fn requests() -> [ClientRequestBodyDto; 9] {
    [
        ClientRequestBodyDto::Query {
            query: ClientQueryDto::WorkerOptions {
                expected_revision: 8,
                unit_id: "worker-1".to_owned(),
            },
        },
        ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::SelectWorkerImprovement {
                expected_revision: 8,
                unit_id: "worker-1".to_owned(),
                improvement: FieldImprovementKindDto::Farm,
            },
        },
        ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::ConfirmWorkerImprovement {
                expected_revision: 8,
                unit_id: "worker-1".to_owned(),
                improvement: Some(FieldImprovementKindDto::Farm),
            },
        },
        ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::CancelWorkerJob {
                expected_revision: 8,
                unit_id: "worker-1".to_owned(),
            },
        },
        ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::AssignWorkerToHex {
                expected_revision: 8,
                unit_id: "worker-1".to_owned(),
            },
        },
        ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::CancelWorkerAssignment {
                expected_revision: 8,
                unit_id: "worker-1".to_owned(),
            },
        },
        ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::BuildRoad {
                repair: None,
                report_stop: false,
                bypass: None,
                destination: None,
                expected_revision: 8,
                unit_id: "worker-1".to_owned(),
            },
        },
        ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::BuildRoad {
                repair: None,
                report_stop: false,
                bypass: None,
                destination: Some("port".to_owned()),
                expected_revision: 8,
                unit_id: "worker-1".to_owned(),
            },
        },
        ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::AutomateWorker {
                expected_revision: 8,
                unit_id: "worker-1".to_owned(),
            },
        },
    ]
}

pub(super) fn response() -> ClientResponseBodyDto {
    ClientResponseBodyDto::Query {
        result: ClientQueryResultDto::WorkerOptions {
            bypass_review: None,
            repair_plans: vec![],
            improvement_repair_plans: vec![],
            road_plans: vec![RoadPlanDto {
                bypass: None,
                restored_units: None,
                destination: "port".to_owned(),
                path: vec![coordinate(1, 1), coordinate(2, 1)],
                build_hexes: vec![coordinate(1, 1)],
                turns: 1,
                gold: 2,
                supply: 2,
            }],
            stamp: stamp(),
            unit_id: "worker-1".to_owned(),
            coordinate: coordinate(1, 1),
            improvements: vec![WorkerImprovementOptionDto {
                improvement: FieldImprovementKindDto::Farm,
                build_turns: 3,
                yield_delta: YieldValueDto {
                    food: 1,
                    ..YieldValueDto::default()
                },
                recommended: true,
            }],
            blocked_improvements: vec![BlockedWorkerImprovementDto {
                reason: WorkerImprovementBlockerDto::RequiresTerrain,
                improvements: vec![
                    FieldImprovementKindDto::Mine,
                    FieldImprovementKindDto::LumberMill,
                ],
            }],
            can_assign: false,
            can_build_road: true,
            road_build_turns: Some(1),
            road_rejection_code: None,
            automation: Some(WorkerAutomationOptionDto {
                target: coordinate(1, 1),
                action: WorkerAutomationActionDto::Improve {
                    improvement: FieldImprovementKindDto::Farm,
                },
                movement_cost_units: 0,
                metrics: WorkerAutomationMetricsDto {
                    tiles_examined: 3,
                    legality_evaluations: 57,
                    routes_planned: 2,
                },
            }),
        },
    }
}

#[test]
fn worker_previews_require_typed_bonuses_and_closed_blockers() {
    let source = serde_json::to_value(response()).expect("worker response");
    assert_eq!(source["result"]["improvements"][0]["yieldDelta"]["food"], 1);
    assert_eq!(source["result"]["roadBuildTurns"], 1);
    assert!(source["result"]["roadRejectionCode"].is_null());
    assert_eq!(
        source["result"]["blockedImprovements"][0],
        serde_json::json!({"reason":"requiresTerrain","improvements":["mine","lumberMill"]})
    );
    for (pointer, invalid) in [
        (
            "/result/blockedImprovements/0/improvements",
            serde_json::json!("mine"),
        ),
        ("/result/roadPlans/0/turns", serde_json::json!(-1)),
        ("/result/roadPlans/0/buildHexes", serde_json::json!(true)),
        ("/result/roadBuildTurns", serde_json::json!(-1)),
        ("/result/roadRejectionCode", serde_json::json!("unlisted")),
        ("/result/improvements/0/recommended", serde_json::json!(1)),
        (
            "/result/improvements/0/yieldDelta/defense",
            serde_json::json!(null),
        ),
        (
            "/result/blockedImprovements/0/reason",
            serde_json::json!("unlisted"),
        ),
    ] {
        let mut document = source.clone();
        *document.pointer_mut(pointer).expect("worker field") = invalid;
        assert!(serde_json::from_value::<ClientResponseBodyDto>(document).is_err());
    }
    for key in ["blockedImprovements", "roadBuildTurns", "roadRejectionCode"] {
        let mut missing = source.clone();
        missing["result"]
            .as_object_mut()
            .expect("query")
            .remove(key);
        assert!(serde_json::from_value::<ClientResponseBodyDto>(missing).is_err());
    }
}

#[test]
fn road_proposals_are_optional_and_commands_never_accept_paths() {
    let mut empty = serde_json::to_value(response()).expect("worker response");
    empty["result"]
        .as_object_mut()
        .expect("query")
        .remove("roadPlans");
    let parsed = serde_json::from_value::<ClientResponseBodyDto>(empty.clone())
        .expect("worker with no destinations");
    assert_eq!(serde_json::to_value(parsed).expect("no plans"), empty);

    let mut order = serde_json::to_value(ClientCommandDto::BuildRoad {
        repair: None,
        report_stop: false,
        bypass: None,
        expected_revision: 8,
        unit_id: "worker-1".to_owned(),
        destination: None,
    })
    .expect("single segment");
    assert!(order.get("destination").is_none());
    assert!(order.get("bypass").is_none());
    order["destination"] = serde_json::json!("port");
    assert!(serde_json::from_value::<ClientCommandDto>(order.clone()).is_ok());
    order["path"] = serde_json::json!([{"col":1,"row":1}]);
    assert!(serde_json::from_value::<ClientCommandDto>(order).is_err());
}

#[test]
fn bypass_commands_require_only_the_city_and_a_non_null_site() {
    use serde_json::{from_value, json, to_value};
    let order = ClientCommandDto::BuildRoad {
        repair: None,
        report_stop: false,
        expected_revision: 8,
        unit_id: "worker-1".to_owned(),
        destination: Some("home".to_owned()),
        bypass: Some(coordinate(3, 1)),
    };
    let wire = to_value(&order).unwrap();
    assert_eq!(wire["bypass"], json!({"col":3,"row":1}));
    assert!(wire.get("reportStop").is_none());
    let mut tracked = wire.clone();
    tracked["reportStop"] = json!(true);
    let parsed = from_value::<ClientCommandDto>(tracked.clone()).unwrap();
    assert_eq!(to_value(parsed).unwrap(), tracked);
    tracked.as_object_mut().unwrap().remove("bypass");
    assert!(from_value::<ClientCommandDto>(tracked.clone()).is_err());
    tracked.as_object_mut().unwrap().remove("destination");
    assert!(from_value::<ClientCommandDto>(tracked).is_err());
    for invalid in [json!(false), json!(null), json!("true"), json!(1)] {
        let mut malformed = wire.clone();
        malformed["reportStop"] = invalid;
        assert!(from_value::<ClientCommandDto>(malformed).is_err());
    }
    assert_eq!(from_value::<ClientCommandDto>(wire.clone()).unwrap(), order);
    for invalid in [
        json!(null),
        json!([3, 1]),
        json!({"col":3}),
        json!({"col":3,"row":1,"extra":false}),
        json!({"col":3,"row":-1}),
        json!({"col":2_147_483_648_u64,"row":1}),
    ] {
        let mut malformed = wire.clone();
        malformed["bypass"] = invalid;
        assert!(from_value::<ClientCommandDto>(malformed).is_err());
    }
    let mut missing = wire.clone();
    missing.as_object_mut().unwrap().remove("destination");
    assert!(from_value::<ClientCommandDto>(missing).is_err());
    for (field, invalid) in [("destination", json!(null)), ("restoredUnits", json!(1))] {
        let mut malformed = wire.clone();
        malformed[field] = invalid;
        assert!(from_value::<ClientCommandDto>(malformed).is_err());
    }
}

#[test]
fn bypass_previews_require_the_last_build_site_and_bounded_restore_count() {
    use serde_json::{from_value, json, to_value};
    let mut wire = to_value(response()).unwrap();
    let plan = &mut wire["result"]["roadPlans"][0];
    assert!(plan.get("bypass").is_none());
    assert!(plan.get("restoredUnits").is_none());
    let site = json!({"col":2,"row":1});
    plan["bypass"] = site.clone();
    plan["buildHexes"] = json!([site]);
    plan["restoredUnits"] = json!(0);
    let response = from_value::<ClientResponseBodyDto>(wire.clone()).unwrap();
    assert_eq!(to_value(response).unwrap(), wire);
    for (key, invalid) in [
        ("restoredUnits", json!(null)),
        ("restoredUnits", json!(4097)),
        ("restoredUnits", json!(-1)),
        ("bypass", json!(null)),
        ("bypass", json!({"col":1,"row":1})),
        ("buildHexes", json!([])),
        ("path", json!([{"col":1,"row":1}])),
    ] {
        let mut malformed = wire.clone();
        malformed["result"]["roadPlans"][0][key] = invalid;
        assert!(from_value::<ClientResponseBodyDto>(malformed).is_err());
    }
    for key in ["bypass", "restoredUnits"] {
        let mut missing = wire.clone();
        missing["result"]["roadPlans"][0]
            .as_object_mut()
            .unwrap()
            .remove(key);
        assert!(from_value::<ClientResponseBodyDto>(missing).is_err());
    }
}

#[test]
fn bypass_reviews_omit_inactive_work_and_require_bounded_forecasts() {
    use aonw_contracts::client::BypassReviewReasonDto as Reason;
    use serde_json::{from_value, json, to_value};

    let mut wire = to_value(response()).unwrap();
    let result = wire["result"].as_object_mut().unwrap();
    assert!(!result.contains_key("bypassReview"));
    result.remove("roadPlans");
    result.insert("canBuildRoad".into(), json!(false));
    result.insert("roadBuildTurns".into(), json!(null));
    result.insert("roadRejectionCode".into(), json!("worker_road_unavailable"));
    result.insert("automation".into(), json!(null));
    result.insert("improvements".into(), json!([]));
    for reason in [
        Reason::OnTrack,
        Reason::Unsafe,
        Reason::Unneeded,
        Reason::BetterRoute,
    ] {
        let mut sample = wire.clone();
        let body = &mut sample["result"];
        body["bypassReview"] = json!({
            "reason":reason, "turns":2, "restoredUnits":0, "segments":1
        });
        if reason == Reason::BetterRoute {
            let site = json!({"col":2,"row":1});
            body["roadPlans"] = json!([{
                "destination":"port", "bypass":site, "restoredUnits":1,
                "path":[{"col":1,"row":1},site], "buildHexes":[site],
                "turns":1, "gold":0, "supply":0
            }]);
        }
        let decoded = from_value::<ClientResponseBodyDto>(sample.clone()).unwrap();
        assert_eq!(to_value(decoded).unwrap(), sample);
    }
    let review = json!({
        "reason":"onTrack", "turns":2, "restoredUnits":0, "segments":0
    });
    let field = "bypassReview";
    for malformed in [json!(null), json!(["onTrack", 2, 0, 0])] {
        wire["result"][field] = malformed;
        assert!(from_value::<ClientResponseBodyDto>(wire.clone()).is_err());
    }
    for key in ["reason", "turns", "restoredUnits", "segments"] {
        let mut missing = review.clone();
        missing.as_object_mut().unwrap().remove(key);
        wire["result"][field] = missing;
        assert!(from_value::<ClientResponseBodyDto>(wire.clone()).is_err());
    }
    for (key, invalid) in [
        ("reason", json!("unknown")),
        ("turns", json!(0)),
        ("turns", json!(4_294_967_296_u64)),
        ("segments", json!(1201)),
        ("restoredUnits", json!(4097)),
        ("blocker", json!("undisclosed")),
    ] {
        wire["result"][field] = review.clone();
        wire["result"][field][key] = invalid;
        assert!(from_value::<ClientResponseBodyDto>(wire.clone()).is_err());
    }
}

#[test]
fn repair_orders_use_one_explicit_site_and_never_accept_client_routes() {
    use serde_json::{from_value, json, to_value};
    let order = ClientCommandDto::BuildRoad {
        expected_revision: 8,
        unit_id: "worker-1".to_owned(),
        repair: Some(coordinate(2, 1)),
        destination: None,
        bypass: None,
        report_stop: false,
    };
    let wire = to_value(&order).unwrap();
    assert_eq!(wire["repair"], json!({"col":2,"row":1}));
    for field in ["destination", "reportStop", "bypass"] {
        assert!(wire.get(field).is_none());
    }
    assert_eq!(from_value::<ClientCommandDto>(wire.clone()).unwrap(), order);
    for (field, value) in [
        ("repair", json!(null)),
        ("repair", json!([2, 1])),
        ("repair", json!({"col":-1,"row":1})),
        ("repair", json!({"col":2,"row":1,"turns":2})),
        ("destination", json!("home")),
        ("bypass", json!({"col":2,"row":1})),
        ("reportStop", json!(true)),
        ("path", json!([])),
    ] {
        let mut malformed = wire.clone();
        malformed[field] = value;
        assert!(from_value::<ClientCommandDto>(malformed).is_err());
    }
}

#[test]
fn repair_previews_require_bounded_unique_sites_and_exact_travel_times() {
    use serde_json::{from_value, json, to_value};
    let mut wire = to_value(response()).unwrap();
    assert!(wire["result"].get("repairPlans").is_none());
    let start = coordinate(1, 1);
    let next = coordinate(2, 1);
    let plan = json!({"path":[start,next],"turns":1,"cities":2,"units":1});
    wire["result"]["repairPlans"] = json!([plan,{"path":[start],"turns":0,"cities":0,"units":0}]);
    let parsed = from_value::<ClientResponseBodyDto>(wire.clone()).unwrap();
    assert_eq!(to_value(parsed).unwrap(), wire);
    for invalid in [json!([]), json!(null), json!([plan, plan])] {
        let mut malformed = wire.clone();
        malformed["result"]["repairPlans"] = invalid;
        assert!(from_value::<ClientResponseBodyDto>(malformed).is_err());
    }
    for (field, value) in [
        ("path", json!([[1, 1], next])),
        ("path", json!([start, start])),
        ("path", json!([start, coordinate(3, 1)])),
        ("path", json!([])),
        ("turns", json!(2)),
        ("cities", json!(-1)),
        ("units", json!(4097)),
        ("owner", json!("hidden")),
    ] {
        let mut malformed = wire.clone();
        malformed["result"]["repairPlans"][0][field] = value;
        assert!(from_value::<ClientResponseBodyDto>(malformed).is_err());
    }
}

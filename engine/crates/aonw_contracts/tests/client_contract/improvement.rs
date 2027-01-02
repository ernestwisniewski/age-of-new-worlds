use aonw_contracts::{
    FieldImprovementDto,
    client::{ClientCommandDto, ClientResponseDto, FieldImprovementViewDto},
};
use serde_json::{Value, json};

const RESPONSE: &str =
    include_str!("../../../../fixtures/client_protocol/unit_action_options_response.json");

#[test]
fn improvement_commands_never_trust_client_targets_or_rewards() {
    for name in ["pillageImprovement", "repairImprovement"] {
        let wire = json!({"type":name, "expectedRevision":4, "unitId":"unit-1"});
        let decoded: ClientCommandDto = serde_json::from_value(wire.clone()).unwrap();
        assert_eq!(serde_json::to_value(decoded).unwrap(), wire);
        for extra in ["coordinate", "target", "resource", "improvement", "owner"] {
            let mut invalid = wire.clone();
            invalid[extra] = json!("foreign");
            assert!(serde_json::from_value::<ClientCommandDto>(invalid).is_err());
        }
    }
}

#[test]
fn sparse_damage_requires_a_supported_kind_in_saves_and_views() {
    let coordinate = json!({"col":3,"row":1});
    let save = json!({"coordinate":coordinate,"kind":"farm","builtByCityId":null});
    let view = json!({"coordinate":coordinate,"improvement":"farm","ownedByRecipient":true});
    for (mut field, name) in [(save, "kind"), (view, "improvement")] {
        let decode = |raw: &Value| {
            if name == "kind" {
                serde_json::from_value::<FieldImprovementDto>(raw.clone())
                    .and_then(serde_json::to_value)
            } else {
                serde_json::from_value::<FieldImprovementViewDto>(raw.clone())
                    .and_then(serde_json::to_value)
            }
        };
        assert_eq!(decode(&field).unwrap(), field);
        for invalid in [json!(false), Value::Null, json!(1), json!("true")] {
            field["pillaged"] = invalid;
            assert!(decode(&field).is_err());
        }
        field["pillaged"] = json!(true);
        for kind in [
            "farm",
            "riverFarm",
            "mine",
            "coalShaft",
            "uraniumMine",
            "bauxiteMine",
            "oilWell",
        ] {
            field[name] = json!(kind);
            assert_eq!(decode(&field).unwrap(), field);
        }
        field[name] = json!("orchard");
        assert!(decode(&field).is_err());
    }
}

fn preview(impact: &Value) -> Result<Value, aonw_contracts::client::ClientCodecError> {
    let mut document: Value = serde_json::from_str(RESPONSE).unwrap();
    document["outcome"]["response"]["result"]["improvementImpact"] = impact.clone();
    let parsed = ClientResponseDto::from_json(&document.to_string())?;
    let encoded = serde_json::to_value(parsed).unwrap();
    assert_eq!(encoded, document);
    Ok(encoded)
}

#[test]
fn previews_are_unsigned_and_never_report_enemy_extraction() {
    let mut impact = json!({"action":"pillage","improvement":"farm",
        "yields":{"food":2,"production":0,"gold":0,"defense":0},"amountPerTurn":0});
    preview(&impact).unwrap();
    for (key, value) in [
        ("action", json!("build")),
        ("improvement", json!("orchard")),
        ("resource", Value::Null),
        ("resource", json!("oil")),
        ("yields", json!([1, 0, 0, 0])),
        ("amountPerTurn", json!(1)),
        ("ownerId", json!("private")),
    ] {
        let mut bad = impact.clone();
        bad[key] = value;
        assert!(preview(&bad).is_err());
    }
    for bad in [Value::Null, json!([1]), json!({})] {
        assert!(preview(&bad).is_err());
    }
    for amount in [json!(-1), json!(u64::from(u32::MAX) + 1)] {
        let mut bad = impact.clone();
        bad["yields"]["food"] = amount;
        assert!(preview(&bad).is_err());
    }
    impact["action"] = json!("repair");
    preview(&impact).unwrap();
    for (kind, resource) in [("oilWell", "oil"), ("bauxiteMine", "aluminium")] {
        impact["improvement"] = json!(kind);
        impact["resource"] = json!(resource);
        impact["amountPerTurn"] = json!(1);
        preview(&impact).unwrap();
        for (key, value) in [
            ("amountPerTurn", json!(0)),
            ("amountPerTurn", json!(2)),
            ("improvement", json!("mine")),
            ("action", json!("pillage")),
            ("resource", json!("iron")),
        ] {
            let mut bad = impact.clone();
            bad[key] = value;
            assert!(preview(&bad).is_err());
        }
    }
}

#[test]
fn shared_road_and_field_offers_require_the_same_ready_unit() {
    for (action, compatible, conflicting) in [
        ("pillage", "canPillageRoad", "canRepairRoad"),
        ("repair", "canRepairRoad", "canPillageRoad"),
    ] {
        let mut document: Value = serde_json::from_str(RESPONSE).unwrap();
        let options = &mut document["outcome"]["response"]["result"];
        options["improvementImpact"] = json!({"action":action,"improvement":"farm",
            "yields":{"food":2,"production":0,"gold":0,"defense":0},"amountPerTurn":0});
        options[compatible] = json!(true);
        options["roadImpact"] = json!({"cities":0,"units":1});
        ClientResponseDto::from_json(&document.to_string()).unwrap();
        for (field, invalid) in [
            ("movementUnits", json!(0)),
            ("hasCancelableOrder", json!(true)),
            ("cancelRejectionCode", json!("turn_player_not_active")),
            ("cancelRejectionCode", json!("match_finished")),
            (conflicting, json!(true)),
        ] {
            let mut bad = document.clone();
            let offer = &mut bad["outcome"]["response"]["result"];
            offer[compatible] = json!(false);
            if field != conflicting {
                offer.as_object_mut().unwrap().remove("roadImpact");
            }
            offer[field] = invalid;
            assert!(ClientResponseDto::from_json(&bad.to_string()).is_err());
        }
    }
}

#[test]
fn planned_repair_selects_only_a_site_without_client_route_or_rewards() {
    let order = json!({"type":"planImprovementRepair","expectedRevision":4,"unitId":"worker-1",
        "target":{"col":3,"row":1}});
    let decoded: ClientCommandDto = serde_json::from_value(order.clone()).unwrap();
    assert_eq!(serde_json::to_value(decoded).unwrap(), order);
    for (field, invalid) in [
        ("path", json!([])),
        ("improvement", json!("farm")),
        ("turns", json!(1)),
        ("shortage", json!(false)),
        ("target", Value::Null),
        ("target", json!([3, 1])),
        ("target", json!({"col":-1,"row":1})),
        ("target", json!({"col":3,"row":1,"reward":1})),
    ] {
        let mut bad = order.clone();
        bad[field] = invalid;
        assert!(serde_json::from_value::<ClientCommandDto>(bad).is_err());
    }
}

fn repair_preview(plans: &Value) -> Result<(), aonw_contracts::client::ClientCodecError> {
    let mut document: Value = serde_json::from_str(RESPONSE).unwrap();
    document["outcome"]["response"] =
        serde_json::to_value(super::worker_contract::response()).unwrap();
    document["outcome"]["response"]["result"]["improvementRepairPlans"] = plans.clone();
    let decoded = ClientResponseDto::from_json(&document.to_string())?;
    let encoded: Value = serde_json::from_str(&decoded.to_json()?).unwrap();
    assert_eq!(encoded, document);
    Ok(())
}

#[test]
fn improvement_repair_plans_bind_sites_travel_time_and_extraction_to_this_worker() {
    let start = json!({"col":1,"row":1});
    let next = json!({"col":2,"row":1});
    let plan = json!({"path":[start,next],"turns":1,"shortage":true,
        "impact":{"action":"repair","improvement":"oilWell","resource":"oil",
            "amountPerTurn":1,"yields":{"food":0,"production":1,"gold":0,"defense":0}}});
    let local = json!({"path":[start],"turns":0,"shortage":false,
        "impact":{"action":"repair","improvement":"farm","amountPerTurn":0,
            "yields":{"food":2,"production":0,"gold":0,"defense":0}}});
    repair_preview(&json!([plan, local])).unwrap();
    for invalid in [
        Value::Null,
        json!([]),
        json!([plan, plan]),
        json!([[[], 1, {}, false]]),
    ] {
        assert!(repair_preview(&invalid).is_err());
    }
    for (field, invalid) in [
        ("path", json!([])),
        ("path", json!([start, start])),
        ("path", json!([next, start])),
        ("path", json!([start, [2, 1]])),
        ("path", json!([start,{"col":8,"row":8}])),
        ("turns", json!(0)),
        ("shortage", Value::Null),
        ("impact", local["impact"].clone()),
        ("owner", json!("rival")),
    ] {
        let mut bad = plan.clone();
        bad[field] = invalid;
        assert!(repair_preview(&json!([bad])).is_err());
    }
    let mut pillage = local.clone();
    pillage["impact"]["action"] = json!("pillage");
    assert!(repair_preview(&json!([pillage])).is_err());
    let mut plans = Vec::new();
    for turns in 0..=8 {
        let mut next = local.clone();
        next["turns"] = json!(turns);
        next["path"] = Value::Array(
            (1..=turns + 1)
                .map(|row| json!({"col":1,"row":row}))
                .collect(),
        );
        plans.push(next);
        assert_eq!(repair_preview(&json!(plans)).is_ok(), turns < 8);
    }
}

#[test]
fn improvement_repair_job_and_stop_cannot_disagree_with_current_work() {
    use aonw_contracts::client::PlayerUnitViewDto;
    let start = json!({"col":1,"row":1});
    let unit = json!({"id":"worker-1","ownerPlayerId":"owner","kind":"worker","name":"Worker",
        "coordinate":start,"movementUnits":0,"posture":"active","threatenedHexes":[],
        "ownedDetails":{"army":[],"workerBuildCharges":1,"experiencePoints":0,
            "canOfferCityFounding":false,"canExcavateArtifact":false,"canStoreArtifact":false}});
    let stop = json!({"endpoint":{"col":3,"row":1},"reason":"occupied"});
    let job = json!({"type":"improvementRepair","improvement":"oilWell","target":start,
        "path":[start,{"col":2,"row":1}],"remainingTurns":2,"totalTurns":3});
    let mut working = unit.clone();
    working["ownedDetails"]["workerJob"] = job.clone();
    let decoded: PlayerUnitViewDto = serde_json::from_value(working.clone()).unwrap();
    assert_eq!(
        serde_json::to_value(decoded).unwrap()["ownedDetails"]["workerJob"],
        job
    );
    for (field, invalid) in [
        ("path", json!([])),
        ("target", json!({"col":2,"row":1})),
        ("remainingTurns", json!(1)),
        ("totalTurns", json!(1)),
        ("totalTurns", json!(1200)),
        ("improvement", json!("orchard")),
    ] {
        let mut bad = working.clone();
        bad["ownedDetails"]["workerJob"][field] = invalid;
        assert!(serde_json::from_value::<PlayerUnitViewDto>(bad).is_err());
    }
    let mut interrupted = unit;
    interrupted["ownedDetails"]["improvementRepairStop"] = stop.clone();
    let decoded: PlayerUnitViewDto = serde_json::from_value(interrupted.clone()).unwrap();
    assert_eq!(
        serde_json::to_value(decoded).unwrap()["ownedDetails"]["improvementRepairStop"],
        stop
    );
    for (field, invalid) in [
        ("improvementRepairStop", Value::Null),
        ("repairStop", stop.clone()),
        ("bypassStop", stop),
        ("workerJob", job),
        ("needsArmySupply", json!(true)),
    ] {
        let mut bad = interrupted.clone();
        bad["ownedDetails"][field] = invalid;
        assert!(serde_json::from_value::<PlayerUnitViewDto>(bad).is_err());
    }
}

#[test]
fn active_bypass_review_excludes_both_repair_layers() {
    let mut document: Value = serde_json::from_str(RESPONSE).unwrap();
    document["outcome"]["response"] =
        serde_json::to_value(super::worker_contract::response()).unwrap();
    let start = json!({"col":1,"row":1});
    let review = json!({"reason":"onTrack","turns":2,"restoredUnits":0,"segments":1});
    for (field, plan) in [
        (
            "repairPlans",
            json!({"path":[start],"turns":0,"cities":0,"units":0}),
        ),
        (
            "improvementRepairPlans",
            json!({"path":[start],"turns":0,"shortage":false,
            "impact":{"action":"repair","improvement":"farm","amountPerTurn":0,
                "yields":{"food":2,"production":0,"gold":0,"defense":0}}}),
        ),
    ] {
        let mut wire = document.clone();
        wire["outcome"]["response"]["result"][field] = json!([plan]);
        ClientResponseDto::from_json(&wire.to_string()).unwrap();
        wire["outcome"]["response"]["result"]["bypassReview"] = review.clone();
        assert!(matches!(
            ClientResponseDto::from_json(&wire.to_string()),
            Err(aonw_contracts::client::ClientCodecError::InvalidRepairPlan)
        ));
    }
}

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

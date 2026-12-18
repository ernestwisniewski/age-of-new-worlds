use std::collections::BTreeMap;

use aonw_contracts::TechnologyIdDto;
use aonw_contracts::client::{
    ClientCommandDto, ClientQueryDto, ClientQueryResultDto, ClientRequestBodyDto,
    ClientResponseBodyDto, ResearchOptionDto, ScienceYieldBreakdownDto, ScienceYieldSourceDto,
    ScienceYieldSourceKindDto, TechnologyAvailabilityDto, TechnologyEraDto,
};

use super::stamp;

#[test]
fn cancellation_accepts_only_a_revision_bound_actor_free_payload() {
    let command = serde_json::json!({
        "type": "cancelResearchSelection",
        "expectedRevision": 8,
    });
    assert!(serde_json::from_value::<ClientCommandDto>(command.clone()).is_ok());
    for field in ["actorPlayerId", "playerId", "technologyId", "unexpected"] {
        let mut invalid = command.clone();
        invalid[field] = serde_json::json!("player-1");
        assert!(serde_json::from_value::<ClientCommandDto>(invalid).is_err());
    }
    for revision in [
        serde_json::Value::Null,
        serde_json::json!(-1),
        serde_json::json!("8"),
    ] {
        let mut invalid = command.clone();
        invalid["expectedRevision"] = revision;
        assert!(serde_json::from_value::<ClientCommandDto>(invalid).is_err());
    }
    assert!(
        serde_json::from_str::<ClientCommandDto>(r#"{"type":"cancelResearchSelection"}"#,).is_err()
    );
    assert!(
        serde_json::from_str::<ClientCommandDto>(
            r#"{"type":"cancelResearchSelection","expectedRevision":8,"expectedRevision":8}"#,
        )
        .is_err()
    );
}

pub(super) fn requests() -> [ClientRequestBodyDto; 3] {
    [
        ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::CancelResearchSelection {
                expected_revision: 8,
            },
        },
        ClientRequestBodyDto::Query {
            query: ClientQueryDto::ResearchOptions {
                expected_revision: 8,
            },
        },
        ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::SelectTechnology {
                expected_revision: 8,
                technology_id: TechnologyIdDto::Agriculture,
            },
        },
    ]
}

pub(super) fn response() -> ClientResponseBodyDto {
    ClientResponseBodyDto::Query {
        result: ClientQueryResultDto::ResearchOptions {
            stamp: stamp(),
            player_id: "player-1".to_owned(),
            active_technology_id: None,
            science_overflow: 3,
            science_yield: ScienceYieldBreakdownDto {
                total: 2,
                by_city_id: BTreeMap::from([("capital".to_owned(), 2)]),
                sources: vec![ScienceYieldSourceDto {
                    city_id: "capital".to_owned(),
                    amount: 2,
                    kind: ScienceYieldSourceKindDto::CityScience,
                }],
            },
            recommendations: Vec::new(),
            options: vec![ResearchOptionDto {
                technology_id: TechnologyIdDto::Agriculture,
                era: TechnologyEraDto::Foundation,
                availability: TechnologyAvailabilityDto::Available,
                effective_cost: 10,
                progress: 2,
                turns_remaining: Some(3),
                boost_discount_basis_points: 2_500,
                prerequisites: Vec::new(),
                blocked_by: Vec::new(),
                unlocks: Vec::new(),
                effects: Vec::new(),
                boosts: Vec::new(),
            }],
        },
    }
}

#[test]
fn recommendations_require_explicit_nullable_estimates_and_closed_fields() {
    use aonw_contracts::client::ResearchRecommendationDto;
    let source = serde_json::json!({"technologyId": "agriculture", "score": 100,
        "catalogColumn": 0, "catalogRow": 0,
        "turnsRemaining": null, "reasons": ["boost", "workerYields"]});
    let value: ResearchRecommendationDto =
        serde_json::from_value(source.clone()).expect("recommendation");
    assert_eq!(serde_json::to_value(value).expect("wire"), source);
    for field in [
        "technologyId",
        "catalogColumn",
        "catalogRow",
        "score",
        "turnsRemaining",
        "reasons",
    ] {
        let mut missing = source.clone();
        missing.as_object_mut().expect("object").remove(field);
        assert!(
            serde_json::from_value::<ResearchRecommendationDto>(missing).is_err(),
            "missing {field}"
        );
    }
    for (field, invalid) in [
        ("extra", serde_json::json!(true)),
        ("reasons", serde_json::json!(["future"])),
        ("catalogColumn", serde_json::json!(-1)),
        ("catalogRow", serde_json::json!(256)),
        ("turnsRemaining", serde_json::json!(0)),
        ("turnsRemaining", serde_json::json!(-1)),
        ("turnsRemaining", serde_json::json!(u64::from(u32::MAX) + 1)),
    ] {
        let mut changed = source.clone();
        changed[field] = invalid;
        assert!(serde_json::from_value::<ResearchRecommendationDto>(changed).is_err());
    }
}

#[test]
fn research_options_require_explicit_nullable_current_rate_forecasts() {
    let source = serde_json::json!({
        "technologyId": "agriculture", "era": "foundation", "availability": "available",
        "effects": [], "boosts": [],
        "effectiveCost": 10, "progress": 2, "turnsRemaining": 3,
        "boostDiscountBasisPoints": 0, "prerequisites": [], "blockedBy": [], "unlocks": [],
    });
    for estimate in [
        serde_json::json!(1),
        serde_json::json!(u32::MAX),
        serde_json::Value::Null,
    ] {
        let mut json = source.clone();
        json["turnsRemaining"] = estimate;
        let option: ResearchOptionDto = serde_json::from_value(json.clone()).expect("option");
        assert_eq!(serde_json::to_value(option).expect("wire"), json);
    }
    let mut missing = source.clone();
    missing
        .as_object_mut()
        .expect("object")
        .remove("turnsRemaining");
    assert!(serde_json::from_value::<ResearchOptionDto>(missing).is_err());
    for invalid in [
        serde_json::json!("3"),
        serde_json::json!(3.5),
        serde_json::json!(true),
        serde_json::json!(0),
        serde_json::json!(-1),
        serde_json::json!(u64::from(u32::MAX) + 1),
    ] {
        let mut json = source.clone();
        json["turnsRemaining"] = invalid;
        assert!(serde_json::from_value::<ResearchOptionDto>(json).is_err());
    }
}

#[test]
fn research_options_require_typed_effects_and_boost_conditions() {
    use serde_json::{from_value, json, to_value};
    let source = json!({
        "technologyId": "logistics", "era": "specialization", "availability": "lockedByPrerequisites",
        "effectiveCost": 19, "progress": 0, "turnsRemaining": null,
        "boostDiscountBasisPoints": 0, "prerequisites": ["militaryOrganization"], "blockedBy": [], "unlocks": [],
        "effects": [{"kind": "armyProductionMultiplier", "basisPoints": 1500}],
        "boosts": [{"condition": {"kind": "improvementCount", "improvement": "farm", "count": 2}, "discountBasisPoints": 2500}],
    });
    let option: ResearchOptionDto = from_value(source.clone()).expect("option");
    assert_eq!(to_value(option).expect("wire"), source);
    for field in ["era", "effects", "boosts"] {
        let mut missing = source.clone();
        missing.as_object_mut().expect("object").remove(field);
        assert!(
            from_value::<ResearchOptionDto>(missing).is_err(),
            "missing {field}"
        );
    }
    for (path, replacement) in [
        ("/era", json!("future")),
        ("/effects/0/kind", json!("unknown")),
        ("/effects/0/basisPoints", json!(-1)),
        (
            "/effects/0",
            json!({"kind": "cityScienceBonus", "amount": 1, "extra": 0}),
        ),
        ("/boosts/0/discountBasisPoints", json!(1.5)),
        (
            "/boosts/0/condition",
            json!({"kind": "controlsAnyResource", "resources": ["unknown"]}),
        ),
        (
            "/boosts/0/condition",
            json!({"kind": "improvementCount", "improvement": "farm"}),
        ),
        (
            "/boosts/0/condition",
            json!({"kind": "controlsAnyResource", "resources": ["wheat"], "extra": 0}),
        ),
    ] {
        let mut invalid = source.clone();
        *invalid.pointer_mut(path).expect("field") = replacement;
        assert!(from_value::<ResearchOptionDto>(invalid).is_err(), "{path}");
    }
}

#[test]
fn projections_require_completed_technologies_and_improvement_ownership() {
    use aonw_contracts::client::{FieldImprovementViewDto, PlayerResearchViewDto};
    use serde_json::{Value, from_value, json, to_value};

    let mut research = to_value(super::research()).expect("research");
    research["completedTechnologies"] = json!([{"technologyId":"radio","catalogColumn":9}]);
    let parsed: PlayerResearchViewDto = from_value(research.clone()).expect("completed research");
    assert_eq!(
        parsed.completed_technologies[0].technology_id,
        TechnologyIdDto::Radio
    );
    assert_eq!(parsed.completed_technologies[0].catalog_column, 9);
    for invalid in [
        Value::Null,
        json!([{"technologyId":"radio"}]),
        json!([{"technologyId":"radio","catalogColumn":256}]),
    ] {
        let mut bad = research.clone();
        bad["completedTechnologies"] = invalid;
        assert!(from_value::<PlayerResearchViewDto>(bad).is_err());
    }
    research["cityArchitecture"] = json!("growthCivic");
    assert!(from_value::<PlayerResearchViewDto>(research).is_err());

    let mut field = to_value(super::player_snapshot().field_improvements[0]).expect("field");
    assert_eq!(field["ownedByRecipient"], true);
    field["eraColumn"] = json!(0);
    assert!(from_value::<FieldImprovementViewDto>(field).is_err());
}

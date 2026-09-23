use aonw_contracts::client::{
    DominationThreatDto, DominationThreatLevelDto, VictoryGoalDto, VictoryGuidanceDto,
};

#[test]
fn guidance_round_trips_all_goals_and_keeps_public_threat_terms() {
    for goal in [
        VictoryGoalDto::None,
        VictoryGoalDto::Conquest,
        VictoryGoalDto::ExpandTerritory,
        VictoryGoalDto::HoldTerritory,
        VictoryGoalDto::CollectArtifacts,
        VictoryGoalDto::HoldArtifacts,
        VictoryGoalDto::AwaitScore,
        VictoryGoalDto::Ready,
    ] {
        for level in [
            DominationThreatLevelDto::Approaching,
            DominationThreatLevelDto::Holding,
            DominationThreatLevelDto::Imminent,
        ] {
            let dto = VictoryGuidanceDto {
                goal,
                remaining: match goal {
                    VictoryGoalDto::None | VictoryGoalDto::Conquest | VictoryGoalDto::Ready => 0,
                    _ => 17,
                },
                threat: Some(DominationThreatDto {
                    player_id: "rival".into(),
                    level,
                    missing_control_hexes: if level == DominationThreatLevelDto::Approaching {
                        3
                    } else {
                        0
                    },
                    remaining_hold_turns: 2,
                }),
            };
            let json = serde_json::to_string(&dto).unwrap();
            assert_eq!(
                serde_json::from_str::<VictoryGuidanceDto>(&json).unwrap(),
                dto
            );
        }
    }
}

#[test]
fn guidance_requires_every_field_and_rejects_unknown_private_values() {
    let valid = serde_json::json!({"goal":"holdTerritory", "remaining":2, "threat":null});
    for key in ["goal", "remaining", "threat"] {
        let mut missing = valid.clone();
        missing.as_object_mut().unwrap().remove(key);
        assert!(serde_json::from_value::<VictoryGuidanceDto>(missing).is_err());
    }
    let mut private = valid.clone();
    private["foreignArtifacts"] = serde_json::json!(6);
    assert!(serde_json::from_value::<VictoryGuidanceDto>(private).is_err());
    let mut unknown = valid.clone();
    unknown["goal"] = serde_json::json!("predictWinner");
    assert!(serde_json::from_value::<VictoryGuidanceDto>(unknown).is_err());
    let mut missing = serde_json::to_value(super::victory()).unwrap();
    missing.as_object_mut().unwrap().remove("guidance");
    assert!(
        serde_json::from_value::<aonw_contracts::client::PlayerVictoryViewDto>(missing).is_err()
    );
}

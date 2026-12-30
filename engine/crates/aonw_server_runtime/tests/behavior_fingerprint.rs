//! Persisted checkpoints must retain the behavior identity that created them.

use aonw_contract_mapping::encode_game_state;
use aonw_contracts::server::{
    PlayerCommandServerRequestDto, PlayerQueryServerRequestDto, PrepareTurnTimeoutRequestDto,
    ProjectServerStateRequestDto, SERVER_HOST_API_VERSION, ServerHostCodecError,
    ServerHostErrorCodeDto, ServerPlayerQueryOutcomeDto, SubmitTurnServerRequestDto,
    SystemCommandServerRequestDto,
};
use aonw_engine::{ENGINE_BEHAVIOR_FINGERPRINT, GameEngine};
use aonw_server_runtime::{
    ServerBoundaryError, apply_player_command_dto, apply_submit_turn_dto, apply_system_command_dto,
    prepare_turn_timeout_dto, project_server_state_dto, query_player_dto,
};
use serde_json::{Value, json};

#[path = "submit_turn/support.rs"]
#[allow(dead_code)]
mod support;
use support::{Fixture, fixture, player};

#[derive(Clone, Copy, Debug)]
enum Boundary {
    PlayerCommand,
    SubmitTurn,
    SystemCommand,
    TimeoutPreparation,
    PlayerQuery,
    Projection,
}

const BOUNDARIES: [Boundary; 6] = [
    Boundary::PlayerCommand,
    Boundary::SubmitTurn,
    Boundary::SystemCommand,
    Boundary::TimeoutPreparation,
    Boundary::PlayerQuery,
    Boundary::Projection,
];

impl Boundary {
    fn document(self, fixture: &Fixture) -> Value {
        let mut document = json!({
            "apiVersion": SERVER_HOST_API_VERSION,
            "behaviorFingerprint": ENGINE_BEHAVIOR_FINGERPRINT,
            "mapHash": fixture.world.map_hash().to_string(),
            "rulesetHash": fixture.world.ruleset_hash().to_string(),
            "state": encode_game_state(&fixture.state),
        });
        let fields = match self {
            Self::PlayerCommand => json!({
                "authenticatedActorPlayerId": "player-1",
                "command": {"type": "fortifyUnit", "expectedRevision": 7, "unitId": "unit-1"},
                "initialEventOffset": 23, "activityHistories": [],
            }),
            Self::SubmitTurn => json!({
                "authenticatedActorPlayerId": "player-1", "expectedRevision": 7,
                "initialEventOffset": 23, "activityHistories": [],
            }),
            Self::SystemCommand => json!({
                "command": {"type": "resignParticipant", "expectedRevision": 7, "playerId": "player-2"},
                "initialEventOffset": 23, "activityHistories": [],
            }),
            Self::TimeoutPreparation => json!({
                "expectedRevision": 7, "nextTurnStartedAt": "2026-10-01T12:00:00Z",
            }),
            Self::PlayerQuery => json!({
                "authenticatedActorPlayerId": "player-1",
                "query": {"type": "researchOptions", "expectedRevision": 7},
                "activityHistory": null,
            }),
            Self::Projection => json!({}),
        };
        document
            .as_object_mut()
            .expect("request object")
            .extend(fields.as_object().expect("fields").clone());
        document
    }

    fn parse(self, document: &Value) -> Result<(), ServerHostCodecError> {
        let input = document.to_string();
        match self {
            Self::PlayerCommand => PlayerCommandServerRequestDto::from_json(&input).map(|_| ()),
            Self::SubmitTurn => SubmitTurnServerRequestDto::from_json(&input).map(|_| ()),
            Self::SystemCommand => SystemCommandServerRequestDto::from_json(&input).map(|_| ()),
            Self::TimeoutPreparation => PrepareTurnTimeoutRequestDto::from_json(&input).map(|_| ()),
            Self::PlayerQuery => PlayerQueryServerRequestDto::from_json(&input).map(|_| ()),
            Self::Projection => ProjectServerStateRequestDto::from_json(&input).map(|_| ()),
        }
    }

    fn execute(self, fixture: &Fixture, document: &Value) -> Result<(), ServerBoundaryError> {
        let input = document.to_string();
        match self {
            Self::PlayerCommand => apply_player_command_dto(
                fixture.world.clone(),
                PlayerCommandServerRequestDto::from_json(&input).expect("request"),
            )
            .map(|result| {
                assert_eq!(result.rejection, None);
                assert_eq!(result.stamp.revision, 8);
            }),
            Self::SubmitTurn => apply_submit_turn_dto(
                fixture.world.clone(),
                SubmitTurnServerRequestDto::from_json(&input).expect("request"),
            )
            .map(|result| {
                assert_eq!(result.rejection, None);
                assert_eq!(result.stamp.revision, 8);
            }),
            Self::SystemCommand => apply_system_command_dto(
                fixture.world.clone(),
                SystemCommandServerRequestDto::from_json(&input).expect("request"),
            )
            .map(|result| {
                assert_eq!(result.rejection, None);
                assert_eq!(result.stamp.revision, 8);
            }),
            Self::TimeoutPreparation => prepare_turn_timeout_dto(
                &fixture.world,
                PrepareTurnTimeoutRequestDto::from_json(&input).expect("request"),
            )
            .map(|command| assert!(command.is_some())),
            Self::PlayerQuery => query_player_dto(
                fixture.world.clone(),
                PlayerQueryServerRequestDto::from_json(&input).expect("request"),
            )
            .map(|outcome| {
                assert!(matches!(
                    outcome,
                    ServerPlayerQueryOutcomeDto::Success { .. }
                ));
            }),
            Self::Projection => project_server_state_dto(
                &fixture.world,
                ProjectServerStateRequestDto::from_json(&input).expect("request"),
            )
            .map(|result| {
                assert_eq!(result.stamp.revision, 7);
                assert_eq!(
                    result.stamp.state_digest,
                    GameEngine::state_digest(&fixture.state).to_string()
                );
            }),
        }
    }
}

#[test]
fn current_behavior_is_accepted_on_every_persisted_state_boundary() {
    let fixture = fixture([]);
    for boundary in BOUNDARIES {
        boundary
            .execute(&fixture, &boundary.document(&fixture))
            .unwrap_or_else(|error| panic!("{boundary:?}: {error}"));
    }
}

#[test]
fn unknown_old_and_empty_behavior_fail_without_an_applied_result_or_checkpoint_mutation() {
    let fixture = fixture([]);
    let checkpoint = encode_game_state(&fixture.state);
    let digest = GameEngine::state_digest(&fixture.state);
    for boundary in BOUNDARIES {
        for fingerprint in [
            Value::Null,
            json!("aonw-engine/0.1.0/behavior-4"),
            json!("aonw-engine/0.1.0/behavior-5"),
            json!("aonw-engine/0.1.0/behavior-11"),
            json!("aonw-engine/0.1.0/behavior-10"),
            json!("aonw-engine/0.1.0/behavior-9"),
            json!("aonw-engine/0.1.0/behavior-8"),
            json!("aonw-engine/0.1.0/behavior-7"),
            json!("aonw-engine/0.1.0/behavior-6"),
            json!(""),
        ] {
            let mut document = boundary.document(&fixture);
            document["behaviorFingerprint"] = fingerprint;
            assert!(boundary.parse(&document).is_ok(), "{boundary:?}");
            let error = boundary
                .execute(&fixture, &document)
                .expect_err("incompatible behavior");
            assert_eq!(error, ServerBoundaryError::BehaviorFingerprintMismatch);
            assert_eq!(
                error.code(),
                ServerHostErrorCodeDto::BehaviorFingerprintMismatch
            );
            assert_eq!(encode_game_state(&fixture.state), checkpoint);
            assert_eq!(GameEngine::state_digest(&fixture.state), digest);
        }
    }
}

#[test]
fn fingerprint_key_is_required_nullable_and_strictly_typed_on_all_six_dtos() {
    let fixture = fixture([]);
    for boundary in BOUNDARIES {
        let mut missing = boundary.document(&fixture);
        missing
            .as_object_mut()
            .unwrap()
            .remove("behaviorFingerprint");
        assert!(boundary.parse(&missing).is_err(), "{boundary:?}");
        for wrong in [json!(5), json!(false), json!([]), json!({})] {
            let mut document = boundary.document(&fixture);
            document["behaviorFingerprint"] = wrong;
            assert!(boundary.parse(&document).is_err(), "{boundary:?}");
        }
    }
}

#[test]
fn previous_host_api_is_rejected_on_all_six_boundaries() {
    let fixture = fixture([]);
    for boundary in BOUNDARIES {
        let mut document = boundary.document(&fixture);
        document["apiVersion"] = json!(15);
        assert_eq!(
            boundary.execute(&fixture, &document),
            Err(ServerBoundaryError::UnsupportedApiVersion { actual: 15 })
        );
    }
}

#[test]
fn incompatible_behavior_is_rejected_before_canonical_domain_decoding() {
    let fixture = fixture([]);
    for boundary in BOUNDARIES {
        let mut document = boundary.document(&fixture);
        document["state"]["units"][0]["id"] = json!("   ");
        assert!(matches!(
            boundary.execute(&fixture, &document),
            Err(ServerBoundaryError::InvalidCanonicalState(_))
        ));
        document["behaviorFingerprint"] = Value::Null;
        assert_eq!(
            boundary.execute(&fixture, &document),
            Err(ServerBoundaryError::BehaviorFingerprintMismatch)
        );
    }
}

#[test]
fn activity_query_early_return_requires_current_behavior() {
    let fixture = fixture([]);
    let mut document = Boundary::PlayerQuery.document(&fixture);
    document["query"] = json!({
        "type": "activityHistory", "expectedRevision": 7, "beforeSequence": null,
        "category": null,
    });
    Boundary::PlayerQuery
        .execute(&fixture, &document)
        .expect("current activity query");
    document["behaviorFingerprint"] = Value::Null;
    assert_eq!(
        Boundary::PlayerQuery.execute(&fixture, &document),
        Err(ServerBoundaryError::BehaviorFingerprintMismatch)
    );
}

#[test]
fn timeout_no_scope_early_return_and_timestamp_validation_require_current_behavior() {
    let fixture = fixture([player("player-1"), player("player-2")]);
    let mut document = Boundary::TimeoutPreparation.document(&fixture);
    let request = PrepareTurnTimeoutRequestDto::from_json(&document.to_string()).unwrap();
    assert_eq!(prepare_turn_timeout_dto(&fixture.world, request), Ok(None));
    document["behaviorFingerprint"] = Value::Null;
    let request = PrepareTurnTimeoutRequestDto::from_json(&document.to_string()).unwrap();
    assert_eq!(
        prepare_turn_timeout_dto(&fixture.world, request),
        Err(ServerBoundaryError::BehaviorFingerprintMismatch)
    );
    document["nextTurnStartedAt"] = json!("invalid timestamp");
    let request = PrepareTurnTimeoutRequestDto::from_json(&document.to_string()).unwrap();
    assert_eq!(
        prepare_turn_timeout_dto(&fixture.world, request),
        Err(ServerBoundaryError::BehaviorFingerprintMismatch)
    );
}

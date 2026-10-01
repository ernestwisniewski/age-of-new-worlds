//! Timeout preparation is a strict read-only host operation with canonical scope.
use aonw_contract_mapping::encode_game_state;
use aonw_contracts::ReplaySystemCommandDto;
use aonw_contracts::server::{PrepareTurnTimeoutRequestDto, SERVER_HOST_API_VERSION};
use aonw_server_runtime::{ServerBoundaryError, prepare_turn_timeout_dto};

#[path = "submit_turn/support.rs"]
#[allow(dead_code)]
mod support;
use support::{fixture, player};

fn request(fixture: &support::Fixture) -> PrepareTurnTimeoutRequestDto {
    PrepareTurnTimeoutRequestDto {
        api_version: SERVER_HOST_API_VERSION,
        behavior_fingerprint: Some(aonw_engine::ENGINE_BEHAVIOR_FINGERPRINT.to_owned()),
        map_hash: fixture.world.map_hash().to_string(),
        ruleset_hash: fixture.world.ruleset_hash().to_string(),
        state: encode_game_state(&fixture.state),
        expected_revision: 7,
        next_turn_started_at: "2026-09-27T12:00:00Z".to_owned(),
    }
}

#[test]
fn preparation_returns_the_existing_replay_command_with_only_unsubmitted_timeouts() {
    let fixture = fixture([player("player-1")]);
    let command = prepare_turn_timeout_dto(&fixture.world, request(&fixture)).expect("prepare");
    assert_eq!(
        command,
        Some(ReplaySystemCommandDto::FinalizeTimedOutTurn {
            expected_revision: 7,
            player_ids: vec!["player-1".to_owned(), "player-2".to_owned()],
            skipped_player_ids: vec!["player-2".to_owned()],
            next_turn_started_at: Some("2026-09-27T12:00:00Z".to_owned()),
        })
    );
    let submitted = support::fixture([player("player-1"), player("player-2")]);
    assert_eq!(
        prepare_turn_timeout_dto(&submitted.world, request(&submitted)),
        Ok(None)
    );
}

#[test]
fn preparation_rejects_foreign_content_stale_revision_time_and_caller_scope() {
    let fixture = fixture([]);
    let mut stale = request(&fixture);
    stale.expected_revision = 6;
    assert!(matches!(
        prepare_turn_timeout_dto(&fixture.world, stale),
        Err(ServerBoundaryError::InvalidSystemCommand(_))
    ));
    let mut foreign = request(&fixture);
    foreign.map_hash = "0".repeat(64);
    assert_eq!(
        prepare_turn_timeout_dto(&fixture.world, foreign),
        Err(ServerBoundaryError::ContentIdentityMismatch)
    );
    let mut time = request(&fixture);
    time.next_turn_started_at = "not a timestamp".to_owned();
    assert!(matches!(
        prepare_turn_timeout_dto(&fixture.world, time),
        Err(ServerBoundaryError::InvalidSystemCommand(_))
    ));
    let mut version = request(&fixture);
    version.api_version = SERVER_HOST_API_VERSION - 1;
    assert!(matches!(
        prepare_turn_timeout_dto(&fixture.world, version),
        Err(ServerBoundaryError::UnsupportedApiVersion { .. })
    ));
    let mut document = serde_json::to_value(request(&fixture)).expect("JSON");
    document["playerIds"] = serde_json::json!(["player-1"]);
    assert!(PrepareTurnTimeoutRequestDto::from_json(&document.to_string()).is_err());
}

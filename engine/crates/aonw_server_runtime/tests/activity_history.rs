//! Server-owned auxiliary history must survive stateless calls and reject corrupt checkpoints.

use aonw_contract_mapping::encode_game_state;
use aonw_contracts::ReplaySystemCommandDto;
use aonw_contracts::activity::ActivityHistoryDto;
use aonw_contracts::client::{ClientCommandDto, ClientEventDto};
use aonw_contracts::server::{
    PlayerCommandServerRequestDto, SERVER_HOST_API_VERSION, SystemCommandServerRequestDto,
};
use aonw_server_runtime::{
    ServerBoundaryError, apply_player_command_dto, apply_system_command_dto,
};

#[allow(dead_code)]
#[path = "submit_turn/support.rs"]
mod support;

#[test]
fn stateless_commands_preserve_the_recording_boundary_and_rejections_append_nothing() {
    let fixture = support::fixture([]);
    let moved = apply_player_command_dto(
        fixture.world.clone(),
        PlayerCommandServerRequestDto {
            api_version: SERVER_HOST_API_VERSION,
            behavior_fingerprint: Some(aonw_engine::ENGINE_BEHAVIOR_FINGERPRINT.to_owned()),
            authenticated_actor_player_id: "player-1".into(),
            command: ClientCommandDto::FortifyUnit {
                expected_revision: 7,
                unit_id: "unit-1".into(),
            },
            initial_event_offset: 0,
            map_hash: fixture.world.map_hash().to_string(),
            ruleset_hash: fixture.world.ruleset_hash().to_string(),
            state: encode_game_state(&fixture.state),
            activity_histories: Vec::new(),
        },
    )
    .expect("fortification");
    assert!(
        moved
            .recipients
            .iter()
            .all(|r| r.activity_history.entries.is_empty())
    );
    let request = SystemCommandServerRequestDto {
        api_version: SERVER_HOST_API_VERSION,
        behavior_fingerprint: Some(aonw_engine::ENGINE_BEHAVIOR_FINGERPRINT.to_owned()),
        command: ReplaySystemCommandDto::ResignParticipant {
            expected_revision: 8,
            player_id: "player-2".into(),
        },
        initial_event_offset: moved.final_event_offset,
        map_hash: moved.stamp.map_hash,
        ruleset_hash: moved.stamp.ruleset_hash,
        state: moved.state,
        activity_histories: moved
            .recipients
            .into_iter()
            .map(|r| r.activity_history)
            .collect(),
    };
    let applied = apply_system_command_dto(fixture.world.clone(), request.clone()).expect("resign");
    assert!(applied.rejection.is_none());
    for recipient in &applied.recipients {
        let history = &recipient.activity_history;
        assert_eq!(history.started_at_revision, 7);
        assert_eq!(history.stamp, applied.stamp);
        assert_eq!(history.recipient_player_id, recipient.recipient_player_id);
        assert_eq!(history.entries[0].sequence, 1);
        assert!(history.entries.iter().any(|r| matches!(&r.event,
            ClientEventDto::PlayerResigned { player_id, .. } if player_id == "player-2")));
        assert_eq!(
            ActivityHistoryDto::from_json(&history.to_json().expect("encode")).expect("decode"),
            *history
        );
    }
    let mut stale = request;
    stale.state = applied.state.clone();
    stale.initial_event_offset = applied.final_event_offset;
    stale.activity_histories = applied
        .recipients
        .iter()
        .map(|r| r.activity_history.clone())
        .collect();
    let rejected = apply_system_command_dto(fixture.world, stale.clone()).expect("stale rejection");
    assert!(rejected.rejection.is_some());
    assert_eq!(rejected.state, applied.state);
    assert_eq!(
        rejected
            .recipients
            .into_iter()
            .map(|r| r.activity_history)
            .collect::<Vec<_>>(),
        stale.activity_histories
    );
}

#[test]
fn corrupt_or_partial_server_journals_fail_before_a_command_result_exists() {
    let fixture = support::fixture([]);
    let mut request = SystemCommandServerRequestDto {
        api_version: SERVER_HOST_API_VERSION,
        behavior_fingerprint: Some(aonw_engine::ENGINE_BEHAVIOR_FINGERPRINT.to_owned()),
        command: ReplaySystemCommandDto::ResignParticipant {
            expected_revision: 7,
            player_id: "player-2".into(),
        },
        initial_event_offset: 0,
        map_hash: fixture.world.map_hash().to_string(),
        ruleset_hash: fixture.world.ruleset_hash().to_string(),
        state: encode_game_state(&fixture.state),
        activity_histories: Vec::new(),
    };
    let mut value = serde_json::to_value(&request).expect("request JSON");
    value
        .as_object_mut()
        .expect("object")
        .remove("activityHistories");
    assert!(SystemCommandServerRequestDto::from_json(&value.to_string()).is_err());
    let applied = apply_system_command_dto(fixture.world.clone(), request.clone()).expect("resign");
    request.state = applied.state;
    request.initial_event_offset = applied.final_event_offset;
    request.activity_histories = applied
        .recipients
        .into_iter()
        .map(|r| r.activity_history)
        .collect();
    let mut stale = request.clone();
    stale.activity_histories[0].stamp.revision -= 1;
    let mut partial = request.clone();
    partial.activity_histories.pop();
    let mut repeated = request;
    repeated.activity_histories[1] = repeated.activity_histories[0].clone();
    for invalid in [stale, partial, repeated] {
        assert!(matches!(
            apply_system_command_dto(fixture.world.clone(), invalid),
            Err(ServerBoundaryError::Activity(_))
        ));
    }
}

use super::*;
use aonw_contracts::activity::ActivityCategoryDto;
use aonw_contracts::client::{ClientCommandDto, ClientQueryResultDto};
use aonw_contracts::server::PlayerCommandServerRequestDto;
use aonw_server_runtime::apply_player_command_dto;

fn history(
    revision: u64,
    cursor: Option<u64>,
    category: Option<ActivityCategoryDto>,
) -> ClientQueryDto {
    ClientQueryDto::ActivityHistory {
        expected_revision: revision,
        before_sequence: cursor,
        category,
    }
}

#[test]
fn durable_queries_match_across_hosts_and_never_reconstruct_private_events() {
    let mut fixture = diplomacy_history::history_fixture();
    let mut local = diplomacy_history::opened(&fixture, "player-1");
    let command = ClientCommandDto::SendDiplomaticProposal {
        expected_revision: 7,
        target_player_id: "player-2".into(),
        kind: aonw_contracts::DiplomaticProposalKindDto::Friendship,
        proposal_id: Some("history-parity".into()),
        gold_payment: 0,
    };
    let applied = apply_player_command_dto(
        fixture.world.clone(),
        PlayerCommandServerRequestDto {
            api_version: SERVER_HOST_API_VERSION,
            behavior_fingerprint: Some(aonw_engine::ENGINE_BEHAVIOR_FINGERPRINT.to_owned()),
            authenticated_actor_player_id: "player-1".into(),
            command: command.clone(),
            initial_event_offset: 0,
            map_hash: fixture.world.map_hash().to_string(),
            ruleset_hash: fixture.world.ruleset_hash().to_string(),
            state: encode_game_state(&fixture.state),
            activity_histories: Vec::new(),
        },
    )
    .unwrap();
    assert!(applied.rejection.is_none());
    let response = ClientProtocol::dispatch(
        &mut local,
        ClientRequestDto {
            api_version: CLIENT_API_VERSION,
            request: ClientRequestBodyDto::Dispatch { command },
        },
    );
    assert!(matches!(response.outcome, ClientOutcomeDto::Success { .. }));
    fixture.state = aonw_contract_mapping::decode_game_state(applied.state).unwrap();
    for recipient in applied.recipients {
        let actor = recipient.recipient_player_id.as_str();
        if actor != "player-1" {
            local.handoff_hot_seat_actor(player(actor)).unwrap();
        }
        let save = local.export_save_json().unwrap();
        let replay = local.export_replay_json().unwrap();
        for query in [
            history(8, None, None),
            history(8, None, Some(ActivityCategoryDto::Diplomacy)),
            history(8, None, Some(ActivityCategoryDto::Combat)),
            history(8, Some(0), None),
            history(8, Some(u64::MAX), None),
            history(7, None, None),
            ClientQueryDto::ActivityTimeline {
                expected_revision: 8,
            },
            ClientQueryDto::ActivityTimeline {
                expected_revision: 7,
            },
        ] {
            let mut server_request = request(&fixture, actor, query.clone());
            server_request.activity_history = Some(recipient.activity_history.clone());
            assert_eq!(
                query_player_dto(fixture.world.clone(), server_request).unwrap(),
                local_query(&mut local, query)
            );
        }
        let ServerPlayerQueryOutcomeDto::Success { result } =
            local_query(&mut local, history(8, None, None))
        else {
            panic!("page")
        };
        let ClientQueryResultDto::ActivityHistory {
            entries,
            started_at_revision,
            recipient_player_id,
            ..
        } = *result
        else {
            panic!("page")
        };
        assert_eq!(recipient_player_id, actor);
        assert_eq!(started_at_revision, 7);
        assert_eq!(entries.len(), usize::from(actor != "player-3"));
        assert_eq!(local.export_save_json().unwrap(), save);
        assert_eq!(local.export_replay_json().unwrap(), replay);
    }
}

#[test]
fn query_checkpoint_is_authenticated_and_missing_archives_have_an_explicit_boundary() {
    let fixture = diplomacy_history::history_fixture();
    let local = diplomacy_history::opened(&fixture, "player-1");
    let archive =
        aonw_contract_mapping::encode_activity_history(local.activity_history(7).unwrap());
    let mut query = request(&fixture, "player-2", history(7, None, None));
    query.activity_history = Some(archive.clone());
    assert!(matches!(
        query_player_dto(fixture.world.clone(), query.clone()),
        Err(ServerBoundaryError::Activity(_))
    ));
    query.authenticated_actor_player_id = "player-1".into();
    query.activity_history.as_mut().unwrap().stamp.revision += 1;
    assert!(matches!(
        query_player_dto(fixture.world.clone(), query.clone()),
        Err(ServerBoundaryError::Activity(_))
    ));
    query.activity_history = None;
    let ServerPlayerQueryOutcomeDto::Success { result } =
        query_player_dto(fixture.world.clone(), query.clone()).unwrap()
    else {
        panic!("checkpoint")
    };
    let ClientQueryResultDto::ActivityHistory {
        entries,
        started_at_revision,
        ..
    } = *result
    else {
        panic!("page")
    };
    assert!(entries.is_empty());
    assert_eq!(started_at_revision, 7);
    let mut json = serde_json::to_value(query).unwrap();
    json.as_object_mut().unwrap().remove("activityHistory");
    assert!(PlayerQueryServerRequestDto::from_json(&json.to_string()).is_err());
}

use super::*;
use aonw_contracts::client::{ClientCommandDto, ClientQueryResultDto};
use aonw_domain::{
    DiplomacyState, DiplomaticRelation, DiplomaticRelationStatus, DiplomaticScoreChangeReason,
    DiplomaticScoreEntry, GameMode, GameState, MatchIdentity, MatchLifecycle, MatchRules,
    Participant, PlayerCountry, PlayerKind, PlayerPair, PlayerTurnState, TurnLifecycle,
};
use std::collections::BTreeMap;

#[test]
fn history_pages_and_rejections_match_local_and_authenticated_server_queries() {
    let f = history_fixture();
    for actor in ["player-1", "player-2", "player-3"] {
        let mut local = opened(&f, actor);
        let snapshot = local.snapshot().unwrap();
        let save = local.export_save_json().unwrap();
        let replay = local.export_replay_json().unwrap();
        for (target, revision, cursor) in [
            ("player-2", 7, None),
            ("player-2", 7, Some(132)),
            ("player-2", 7, Some(4)),
            ("player-2", 7, Some(0)),
            ("player-2", 7, Some(u64::MAX)),
            ("player-2", 6, None),
            ("player-1", 7, None),
            ("player-3", 7, None),
            ("outsider", 7, None),
            ("  ", 7, None),
        ] {
            let q = query(target, revision, cursor);
            assert_eq!(
                local_query(&mut local, q.clone()),
                query_player_dto(f.world.clone(), request(&f, actor, q)).unwrap()
            );
        }
        assert_eq!(local.snapshot().unwrap(), snapshot);
        assert_eq!(local.export_save_json().unwrap(), save);
        assert_eq!(local.export_replay_json().unwrap(), replay);
    }
}

#[test]
fn cache_separates_pages_contacts_and_hot_seat_recipients() {
    let f = history_fixture();
    let mut local = opened(&f, "player-1");
    let latest = local_query(&mut local, query("player-2", 7, None));
    let ServerPlayerQueryOutcomeDto::Success { result } = &latest else {
        panic!("history expected")
    };
    let ClientQueryResultDto::DiplomacyHistory {
        current_score,
        earlier_cursor,
        points,
        ..
    } = result.as_ref()
    else {
        panic!("history expected")
    };
    assert_eq!(*current_score, 19);
    assert_eq!(*earlier_cursor, Some(132));
    assert_eq!(points.len(), 128);
    assert_eq!(points[0].delta, 132);
    assert_eq!(local_query(&mut local, query("player-2", 7, None)), latest);
    assert_eq!(local.query_cache_stats().hits, 1);
    let earlier = local_query(&mut local, query("player-2", 7, Some(132)));
    assert_ne!(earlier, latest);
    assert_eq!(
        local_query(&mut local, query("player-2", 7, Some(132))),
        earlier
    );
    let invalid = local_query(&mut local, query("player-2", 7, Some(u64::MAX)));
    assert_failure(invalid, "diplomacy_history_invalid_cursor");
    assert_failure(
        local_query(&mut local, query("player-3", 7, None)),
        "diplomacy_history_contact_unavailable",
    );
    local.handoff_hot_seat_actor(player("player-3")).unwrap();
    let other = local_query(&mut local, query("player-2", 7, None));
    let ServerPlayerQueryOutcomeDto::Success { result } = other else {
        panic!("other contact history")
    };
    let ClientQueryResultDto::DiplomacyHistory {
        points,
        earlier_cursor,
        ..
    } = *result
    else {
        panic!("history")
    };
    assert_eq!(earlier_cursor, None);
    assert_eq!(points.len(), 1);
    assert_eq!(points[0].delta, -17);
    assert_eq!(local.query_cache_stats().hits, 2);
    assert_eq!(local.query_cache_stats().misses, 5);
}

#[test]
fn commands_invalidate_cached_history_and_stale_queries_cannot_reuse_it() {
    let f = history_fixture();
    let mut local = opened(&f, "player-1");
    local_query(&mut local, query("player-2", 7, None));
    let response = ClientProtocol::dispatch(
        &mut local,
        ClientRequestDto {
            api_version: CLIENT_API_VERSION,
            request: ClientRequestBodyDto::Dispatch {
                command: ClientCommandDto::SkipUnitTurn {
                    expected_revision: 7,
                    unit_id: "unit-1".into(),
                },
            },
        },
    );
    let ClientOutcomeDto::Success { response } = response.outcome else {
        panic!("command")
    };
    let ClientResponseBodyDto::Command { result } = *response else {
        panic!("command")
    };
    assert_eq!(
        result.outcome,
        aonw_contracts::client::ClientCommandOutcomeDto::Accepted
    );
    assert_failure(
        local_query(&mut local, query("player-2", 7, None)),
        "stale_revision",
    );
    assert!(matches!(
        local_query(&mut local, query("player-2", 8, None)),
        ServerPlayerQueryOutcomeDto::Success { .. }
    ));
    assert_eq!(local.query_cache_stats().hits, 0);
}

fn query(target: &str, revision: u64, cursor: Option<u64>) -> ClientQueryDto {
    ClientQueryDto::DiplomacyHistory {
        expected_revision: revision,
        counterpart_player_id: target.into(),
        before_ordinal: cursor,
    }
}

fn assert_failure(outcome: ServerPlayerQueryOutcomeDto, code: &str) {
    let ServerPlayerQueryOutcomeDto::Failure { error } = outcome else {
        panic!("failure")
    };
    assert_eq!(error.code, code);
}

pub(super) fn opened(f: &support::Fixture, actor: &str) -> LocalRuntime {
    let mut local = LocalRuntime::default();
    local
        .open(OpenSession::from_state(
            map(2),
            RulesetDefinition::standard().clone(),
            f.state.clone(),
            player(actor),
        ))
        .unwrap();
    local
}

pub(super) fn history_fixture() -> support::Fixture {
    let f = fixture([]);
    let ids = [player("player-1"), player("player-2"), player("player-3")];
    let identity = MatchIdentity::try_new(
        MatchRules::default(),
        ids.iter().map(|id| {
            Participant::try_new(
                id.clone(),
                id.as_str(),
                0xff00_0000,
                PlayerCountry::Poland,
                PlayerKind::Human,
                None,
            )
            .unwrap()
        }),
        GameMode::HotSeat,
    )
    .unwrap();
    let turn = TurnLifecycle::try_new(
        &identity,
        ids.iter()
            .map(|id| (id.clone(), PlayerTurnState::Active))
            .collect(),
        ids.clone(),
        [],
        BTreeMap::new(),
        [],
        [],
        None,
    )
    .unwrap();
    let pair = PlayerPair::new(ids[0].clone(), ids[1].clone()).unwrap();
    let other = PlayerPair::new(ids[1].clone(), ids[2].clone()).unwrap();
    let mut entries = (0..260)
        .map(|ordinal| {
            DiplomaticScoreEntry::try_new(
                pair.clone(),
                1,
                ordinal,
                ordinal % 201 - 100,
                DiplomaticScoreChangeReason::Manual,
                Some(format!("private-{ordinal:04}")),
            )
            .unwrap()
        })
        .collect::<Vec<_>>();
    entries.push(
        DiplomaticScoreEntry::try_new(
            other.clone(),
            2,
            -17,
            -17,
            DiplomaticScoreChangeReason::UnitAttack,
            Some("other-private".into()),
        )
        .unwrap(),
    );
    let relation = DiplomaticRelation::try_new(
        pair.clone(),
        DiplomaticRelationStatus::Neutral,
        19,
        None,
        None,
        None,
    )
    .unwrap();
    let diplomacy =
        DiplomacyState::try_new(&identity, [pair, other], [relation], [], [], entries, []).unwrap();
    let state = GameState::builder(
        f.state.revision(),
        7,
        map(2).bounds(),
        RulesetDefinition::standard().occupancy_policy(),
        f.state.units().iter().cloned(),
    )
    .with_match_lifecycle(MatchLifecycle::new(identity, turn))
    .with_diplomacy(diplomacy)
    .try_build()
    .unwrap();
    support::Fixture {
        state,
        world: f.world,
    }
}

use super::*;
use aonw_contracts::ResourceTypeDto;
use aonw_contracts::client::{ClientCommandDto, ClientQueryResultDto};
use aonw_domain::DiplomaticRelationStatus;

#[path = "resource_trade_offers_fixture.rs"]
mod fixture;
use fixture::{opened, trade_fixture};

#[test]
fn purchases_exchanges_and_rejections_match_authenticated_server_queries() {
    for war in [false, true] {
        let f = trade_fixture(war);
        for actor in ["player-1", "player-2", "player-3"] {
            let mut local = opened(&f, actor);
            let before = (
                local.export_save_json().unwrap(),
                local.export_replay_json().unwrap(),
            );
            for (target, revision) in [
                ("player-2", 7),
                ("player-1", 7),
                ("player-3", 7),
                ("player-2", 6),
                ("outsider", 7),
                (" ", 7),
            ] {
                let q = query(target, revision);
                assert_eq!(
                    local_query(&mut local, q.clone()),
                    query_player_dto(f.world.clone(), request(&f, actor, q)).unwrap()
                );
            }
            assert_eq!(
                (
                    local.export_save_json().unwrap(),
                    local.export_replay_json().unwrap()
                ),
                before
            );
        }
    }
}

#[test]
fn cache_keeps_trade_contacts_and_hot_seat_recipients_separate() {
    let f = trade_fixture(false);
    let mut local = opened(&f, "player-1");
    let first = local_query(&mut local, query("player-2", 7));
    assert_purchases(&first, &[ResourceTypeDto::Marble], Some(19));
    assert_eq!(local_query(&mut local, query("player-2", 7)), first);
    assert_eq!(local.query_cache_stats().hits, 1);
    assert_failure(
        local_query(&mut local, query("player-3", 7)),
        "resource_trade_offers_contact_unavailable",
    );
    local.handoff_hot_seat_actor(player("player-3")).unwrap();
    let other = local_query(&mut local, query("player-2", 7));
    assert_purchases(&other, &[], Some(5));
    assert_eq!(local.query_cache_stats().hits, 1);
}

#[test]
fn accepted_trade_invalidates_offers_and_stale_revision_cannot_reuse_them() {
    let f = trade_fixture(false);
    let mut local = opened(&f, "player-1");
    let first = local_query(&mut local, query("player-2", 7));
    assert_purchases(&first, &[ResourceTypeDto::Marble], Some(19));
    let response = ClientProtocol::dispatch(
        &mut local,
        ClientRequestDto {
            api_version: CLIENT_API_VERSION,
            request: ClientRequestBodyDto::Dispatch {
                command: ClientCommandDto::OpenResourceTrade {
                    expected_revision: 7,
                    target_player_id: "player-2".into(),
                    resource: ResourceTypeDto::Marble,
                    gold_per_turn: 1,
                    duration_turns: 5,
                    agreement_id: None,
                },
            },
        },
    );
    let ClientOutcomeDto::Success { response } = response.outcome else {
        panic!("command response")
    };
    let ClientResponseBodyDto::Command { result } = *response else {
        panic!("command")
    };
    assert_eq!(
        result.outcome,
        aonw_contracts::client::ClientCommandOutcomeDto::Accepted
    );
    assert_failure(
        local_query(&mut local, query("player-2", 7)),
        "stale_revision",
    );
    assert_purchases(
        &local_query(&mut local, query("player-2", 8)),
        &[],
        Some(19),
    );
    assert_eq!(local.query_cache_stats().hits, 0);
}

fn query(target: &str, revision: u64) -> ClientQueryDto {
    ClientQueryDto::ResourceTradeOffers {
        expected_revision: revision,
        counterpart_player_id: target.into(),
    }
}
fn assert_failure(outcome: ServerPlayerQueryOutcomeDto, code: &str) {
    let ServerPlayerQueryOutcomeDto::Failure { error } = outcome else {
        panic!("failure")
    };
    assert_eq!(error.code, code);
}
fn assert_purchases(
    value: &ServerPlayerQueryOutcomeDto,
    expected: &[ResourceTypeDto],
    cap: Option<i64>,
) {
    let ServerPlayerQueryOutcomeDto::Success { result } = value else {
        panic!("offers")
    };
    let ClientQueryResultDto::ResourceTradeOffers {
        purchases,
        maximum_gold_per_turn,
        ..
    } = result.as_ref()
    else {
        panic!("offers")
    };
    assert_eq!(purchases, expected);
    assert_eq!(*maximum_gold_per_turn, cap);
}

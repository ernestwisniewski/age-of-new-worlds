use super::*;
use aonw_contracts::{BypassStopDto, BypassStopReasonDto, client::PlayerViewSnapshotDto};

fn submit(fixture: &support::Fixture) -> ClientCommandDto {
    ClientCommandDto::SubmitTurn {
        expected_revision: fixture.state.revision().get(),
    }
}

fn reported_order(expected_revision: u64) -> ClientCommandDto {
    ClientCommandDto::BuildRoad {
        repair: None,
        expected_revision,
        unit_id: "worker".into(),
        destination: Some("home".into()),
        bypass: Some(SITE),
        report_stop: true,
    }
}

fn notice(snapshot: &PlayerViewSnapshotDto) -> Option<BypassStopDto> {
    snapshot
        .units
        .iter()
        .find(|unit| unit.id == "worker")
        .and_then(|unit| unit.owned_details.as_ref())
        .and_then(|details| details.bypass_stop)
}

#[test]
fn opting_in_on_a_new_or_replaced_bypass_survives_save_and_replay() {
    for (fixture, map) in [
        blocked_road(),
        active(&[START, HexCoord::new(1, 2), LINK, END]),
    ] {
        let rules = RulesetDefinition::standard();
        let mut local = open(&fixture, &map, "player-1");
        let order = reported_order(fixture.state.revision().get());
        verify_command_shape("reporting bypass", &fixture, &map, order.clone());
        let result = dispatch_local(&mut local, order);
        assert_eq!(result.outcome, ClientCommandOutcomeDto::Accepted);
        let snapshot = local_snapshot(&mut local);
        assert_eq!(notice(&snapshot), None);
        let save = local.export_save_json().unwrap();
        let replay = local.export_replay_json().unwrap();
        assert!(save.contains(r#""reportStop":true"#));
        assert!(replay.contains(r#""reportStop":true"#));
        let verification =
            LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &replay).unwrap();
        assert_eq!(&verification.final_stamp, local.snapshot().unwrap().stamp());
        let mut restored = LocalRuntime::default();
        restored
            .open_save_json(map.clone(), rules.clone(), &save)
            .unwrap();
        assert_eq!(local_snapshot(&mut restored), snapshot);
        let mut state = SaveGameDto::from_json(&save).unwrap().state;
        let worker = state
            .units
            .iter_mut()
            .find(|unit| unit.id == "worker")
            .unwrap();
        let Some(WorkerJobDto::RoadPlan {
            report_stop,
            bypass,
            ..
        }) = &mut worker.activity.worker_job
        else {
            panic!("missing tracked bypass")
        };
        assert!(*report_stop);
        assert_eq!(*bypass, Some(SITE));
        *bypass = None;
        assert!(decode_game_state(state).is_err());
    }
}

#[test]
fn stopped_bypass_reaches_owner_patch_save_replay_and_new_session_only_when_requested() {
    for report_stop in [false, true] {
        let (mut fixture, map) = active_order(&[START, HexCoord::new(2, 1), END], report_stop);
        let rival_turn = submit(&fixture);
        advance(&mut fixture, &map, "player-2", rival_turn, &mut 0);
        let expected = report_stop.then_some(BypassStopDto {
            reason: BypassStopReasonDto::EnemyRange,
            endpoint: SITE,
        });
        let owner_turn = submit(&fixture);
        let deliveries =
            verify_command_shape("threatened bypass", &fixture, &map, owner_turn.clone());
        assert_eq!(deliveries.len(), 2);
        for delivery in deliveries {
            let owner = delivery.recipient_player_id == "player-1";
            assert_eq!(
                notice(&delivery.snapshot),
                if owner { expected } else { None }
            );
            assert_eq!(
                serde_json::to_string(&delivery.patch)
                    .unwrap()
                    .contains("bypassStop"),
                owner && report_stop,
            );
        }
        let mut local = open(&fixture, &map, "player-1");
        let result = dispatch_local(&mut local, owner_turn);
        assert_eq!(result.outcome, ClientCommandOutcomeDto::Accepted);
        verify_checkpoint(&mut local, &map, expected);
    }
}

fn verify_checkpoint(
    local: &mut LocalRuntime,
    map: &MapDefinition,
    expected: Option<BypassStopDto>,
) {
    let rules = RulesetDefinition::standard();
    let snapshot = local_snapshot(local);
    assert_eq!(notice(&snapshot), expected);
    let save = local.export_save_json().unwrap();
    let checkpoint = SaveGameDto::from_json(&save).unwrap();
    let worker = checkpoint
        .state
        .units
        .iter()
        .find(|unit| unit.id == "worker")
        .unwrap();
    assert!(worker.activity.worker_job.is_none());
    assert_eq!(worker.bypass_stop, expected);
    let mut restored = LocalRuntime::default();
    restored
        .open_save_json(map.clone(), rules.clone(), &save)
        .unwrap();
    assert_eq!(local_snapshot(&mut restored), snapshot);

    let replay = local.export_replay_json().unwrap();
    // Projection-2 receipts keep their older shape. Playback derives the
    // private reason from the original command and authoritative settlement.
    assert!(!replay.contains("bypassStop"));
    let verification =
        LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &replay).unwrap();
    assert_eq!(&verification.final_stamp, local.snapshot().unwrap().stamp());

    if expected.is_some() {
        for tampered in [
            save.replace(r#""reason":"enemyRange""#, r#""reason":"occupied""#),
            save.replace(
                r#""endpoint":{"col":3,"row":1}"#,
                r#""endpoint":{"col":2,"row":1}"#,
            ),
        ] {
            assert_ne!(save, tampered);
            assert!(
                restored
                    .open_save_json(map.clone(), rules.clone(), &tampered)
                    .is_err()
            );
            assert_eq!(local_snapshot(&mut restored), snapshot);
        }
        let retry = reported_order(checkpoint.state.revision);
        let result = dispatch_local(&mut restored, retry);
        assert_eq!(result.outcome, ClientCommandOutcomeDto::Accepted);
        assert_eq!(notice(&local_snapshot(&mut restored)), None);
    }
}

#[test]
fn hot_seat_playback_rebuilds_the_private_interruption_for_the_correct_recipient() {
    let (mut fixture, map) = active_order(&[START, HexCoord::new(2, 1), END], true);
    let rival_turn = submit(&fixture);
    advance(&mut fixture, &map, "player-2", rival_turn, &mut 0);

    // Online journals can be verified, but interactive replay requires a
    // local hot-seat game. Preserve the same simultaneous turn mode.
    let mut state = encode_game_state(&fixture.state);
    state.match_identity.game_mode = aonw_contracts::GameModeDto::HotSeat;
    state.match_identity.turn_mode = Some(aonw_contracts::TurnModeDto::Simultaneous);
    fixture.state = decode_game_state(state).unwrap();
    let mut local = open(&fixture, &map, "player-1");
    assert_eq!(
        dispatch_local(&mut local, submit(&fixture)).outcome,
        ClientCommandOutcomeDto::Accepted
    );
    let snapshot = local_snapshot(&mut local);
    assert_eq!(
        notice(&snapshot).unwrap().reason,
        BypassStopReasonDto::EnemyRange
    );
    let replay = local.export_replay_json().unwrap();
    let rules = RulesetDefinition::standard();
    let mut playback = LocalRuntime::default();
    playback
        .open_replay_json(map.clone(), rules.clone(), &replay, player("player-1"))
        .unwrap();
    playback.seek_replay(1).unwrap();
    assert_eq!(local_snapshot(&mut playback), snapshot);
    playback
        .open_replay_json(map, rules.clone(), &replay, player("player-2"))
        .unwrap();
    playback.seek_replay(1).unwrap();
    assert_eq!(notice(&local_snapshot(&mut playback)), None);
}

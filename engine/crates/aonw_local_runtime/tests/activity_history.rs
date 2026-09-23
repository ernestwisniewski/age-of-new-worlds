//! Durable recipient journals across save, handoff, simulation and replay checkpoints.

use aonw_content::RulesetDefinition;
use aonw_contracts::client::{ClientCommandDto, ClientCommandOutcomeDto, ClientEventDto};
use aonw_contracts::{
    DiplomaticProposalKindDto, MAX_REPLAY_ENTRY_COUNT, ReplayLogDto, SaveGameDto,
};
use aonw_local_runtime::{LocalRuntime, PersistenceError, RuntimeError};

#[allow(dead_code)]
#[path = "diplomacy_runtime/fixture.rs"]
mod fixture;
use fixture::{dispatch, map, open_runtime, player, state};

fn local_state() -> aonw_contracts::GameStateDto {
    let mut value = aonw_contract_mapping::encode_game_state(&state(None));
    value.match_identity.game_mode = aonw_contracts::GameModeDto::HotSeat;
    value.match_identity.turn_mode = Some(aonw_contracts::TurnModeDto::Sequential);
    value
}

fn runtime() -> LocalRuntime {
    open_runtime(
        &map(),
        RulesetDefinition::standard(),
        aonw_contract_mapping::decode_game_state(local_state()).expect("local state"),
        player("player-1"),
    )
}

fn proposal(runtime: &mut LocalRuntime, expected_revision: u64) -> ClientCommandOutcomeDto {
    dispatch(
        runtime,
        ClientCommandDto::SendDiplomaticProposal {
            expected_revision,
            target_player_id: "player-2".into(),
            kind: DiplomaticProposalKindDto::Friendship,
            proposal_id: Some("friendship".into()),
            gold_payment: 0,
        },
    )
    .outcome
}

#[test]
fn history_records_each_recipient_once_and_survives_save_and_handoff() {
    let mut runtime = runtime();
    assert_eq!(
        proposal(&mut runtime, 11),
        ClientCommandOutcomeDto::Accepted
    );
    let sender = runtime
        .activity_history(12)
        .expect("sender history")
        .clone();
    assert_eq!(sender.next_sequence(), 2);
    assert!(matches!(
        sender.entries().next().expect("entry").data.event,
        ClientEventDto::DiplomaticProposalSent { .. }
    ));
    assert!(runtime.activity_history(11).is_err());
    assert_ne!(
        proposal(&mut runtime, 11),
        ClientCommandOutcomeDto::Accepted
    );
    assert_eq!(
        *runtime.activity_history(12).expect("after rejection"),
        sender
    );
    runtime
        .handoff_hot_seat_actor(player("player-2"))
        .expect("handoff");
    let recipient = runtime.activity_history(12).expect("recipient").clone();
    assert_eq!(recipient.recipient(), &player("player-2"));
    assert_eq!(
        recipient.entries().collect::<Vec<_>>(),
        sender.entries().collect::<Vec<_>>()
    );
    let save = runtime.export_save_json().expect("save");
    let mut restored = LocalRuntime::default();
    restored
        .open_save_json(map(), RulesetDefinition::standard().clone(), &save)
        .expect("restore");
    assert_eq!(restored.activity_history(12).expect("restored"), &recipient);
    restored
        .handoff_hot_seat_actor(player("player-1"))
        .expect("sender handoff");
    assert_eq!(
        restored.activity_history(12).expect("sender restored"),
        &sender
    );
}

#[test]
fn planner_simulations_do_not_record_or_modify_live_history() {
    let live = runtime();
    let before = live.export_save_json().expect("save");
    let mut simulation = live.simulation_clone();
    assert_eq!(
        proposal(&mut simulation, 11),
        ClientCommandOutcomeDto::Accepted
    );
    assert!(matches!(
        simulation.activity_history(12),
        Err(RuntimeError::ActivityUnavailable)
    ));
    assert_eq!(live.export_save_json().expect("unchanged save"), before);
}

#[test]
fn private_diplomacy_never_enters_a_third_participants_journal_or_timeline() {
    let mut value = local_state();
    let mut participant = value.match_identity.participants[0].clone();
    participant.id = "player-3".into();
    participant.name = "Observer".into();
    value.match_identity.participants.push(participant);
    value.turn_lifecycle.turn_states_by_player_id.insert(
        "player-3".into(),
        aonw_contracts::PlayerTurnStateDto::Active,
    );
    value
        .turn_lifecycle
        .required_submission_player_ids
        .push("player-3".into());
    let state = aonw_contract_mapping::decode_game_state(value).expect("three participants");
    let mut live = open_runtime(
        &map(),
        RulesetDefinition::standard(),
        state,
        player("player-1"),
    );
    assert_eq!(proposal(&mut live, 11), ClientCommandOutcomeDto::Accepted);
    live.handoff_hot_seat_actor(player("player-3"))
        .expect("observer");
    let history = live.activity_history(12).expect("observer journal");
    assert_eq!(history.next_sequence(), 1);
    assert_eq!(history.entries().len(), 0);
    assert!(
        history
            .timeline(&player("player-3"), history.stamp())
            .expect("timeline")
            .is_empty()
    );
    assert!(
        history
            .page(&player("player-2"), history.stamp(), None, None)
            .is_err()
    );
}

#[test]
fn old_saves_start_explicit_history_at_the_checkpoint_and_corrupt_histories_are_atomic() {
    let mut live = runtime();
    assert_eq!(proposal(&mut live, 11), ClientCommandOutcomeDto::Accepted);
    let original = live.export_save_json().expect("save");
    let base = SaveGameDto::from_json(&original).expect("DTO");
    let mut old = base.clone();
    old.format_version = 2;
    old.activity_histories.clear();
    let mut restored = LocalRuntime::default();
    restored
        .open_save_json(
            map(),
            RulesetDefinition::standard().clone(),
            &old.to_json().expect("old JSON"),
        )
        .expect("compatible restore");
    assert_eq!(
        restored
            .activity_history(12)
            .expect("new journal")
            .started_at_revision(),
        12
    );
    assert_eq!(
        restored
            .activity_history(12)
            .expect("empty journal")
            .entries()
            .len(),
        0
    );
    let corruptions: &[fn(&mut SaveGameDto)] = &[
        |v| {
            v.activity_histories.pop();
        },
        |v| v.activity_histories[1] = v.activity_histories[0].clone(),
        |v| v.activity_histories[0].stamp.revision += 1,
        |v| v.activity_histories[0].entries[0].sequence += 1,
    ];
    for corrupt in corruptions {
        let mut value = base.clone();
        corrupt(&mut value);
        assert!(
            live.open_save_json(
                map(),
                RulesetDefinition::standard().clone(),
                &value.to_json().expect("corrupt JSON")
            )
            .is_err()
        );
        assert_eq!(live.export_save_json().expect("preserved"), original);
    }
}

#[test]
fn replay_random_seek_and_rollover_restore_the_same_recipient_history() {
    let mut live = runtime();
    assert_eq!(proposal(&mut live, 11), ClientCommandOutcomeDto::Accepted);
    // Rejected inputs fill the segment without inventing events or advancing the journal.
    for _ in 1..=MAX_REPLAY_ENTRY_COUNT {
        assert_ne!(proposal(&mut live, 11), ClientCommandOutcomeDto::Accepted);
    }
    let expected = live.activity_history(12).expect("history").clone();
    let json = live.export_replay_json().expect("archive");
    let archive = ReplayLogDto::from_json(&json).expect("DTO");
    assert_eq!(archive.segments.len(), 2);
    assert_eq!(
        archive.segments[1].initial_activity_histories[0]
            .entries
            .len(),
        1
    );
    let mut replay = LocalRuntime::default();
    replay
        .open_replay_json(
            map(),
            RulesetDefinition::standard().clone(),
            &json,
            player("player-1"),
        )
        .expect("replay open");
    assert_eq!(
        replay
            .activity_history(11)
            .expect("initial history")
            .entries()
            .len(),
        0
    );
    replay.seek_replay(513).expect("seek across checkpoint");
    assert_eq!(
        replay.activity_history(12).expect("last history"),
        &expected
    );
    replay.seek_replay(0).expect("backward seek");
    replay.seek_replay(1).expect("sequential advance");
    assert_eq!(replay.activity_history(12).expect("first event"), &expected);
    let mut corrupt = archive;
    corrupt.segments[1].initial_activity_histories[0].entries[0].turn -= 1;
    assert!(matches!(
        LocalRuntime::verify_replay_json(
            map(),
            RulesetDefinition::standard().clone(),
            &corrupt.to_json().expect("corrupt archive")
        ),
        Err(PersistenceError::ReplayActivityMismatch { segment: 1 })
    ));
}

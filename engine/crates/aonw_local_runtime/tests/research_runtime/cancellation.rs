use aonw_contracts::client::{
    ClientCommandDto, ClientCommandOutcomeDto, ClientRequestBodyDto, ClientResponseBodyDto,
};
use aonw_domain::{PendingInteraction, ResearchStateUpdate};
use aonw_local_runtime::{LocalRuntime, OpenSession};

use super::{dispatch, fixture};

#[test]
fn pending_research_cancellation_survives_save_and_verified_replay() {
    let (map, ruleset, state, actor) = fixture();
    let state = state
        .clone()
        .into_after_research(ResearchStateUpdate {
            revision: state.revision(),
            knowledge: state.knowledge().clone(),
            interaction: state.interaction().clone().with_pending(Some(
                PendingInteraction::ResearchSelection {
                    owner_player_id: actor.clone(),
                },
            )),
        })
        .expect("pending research state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            map.clone(),
            ruleset.clone(),
            state,
            actor,
        ))
        .expect("open pending selection");
    let initial = runtime.snapshot().expect("initial snapshot");
    assert!(initial.pending_action().is_some());
    assert!(initial.turn_lifecycle().can_end_turn());
    let pending_save = runtime.export_save_json().unwrap();
    runtime
        .open_save_json(map.clone(), ruleset.clone(), &pending_save)
        .unwrap();
    assert_eq!(runtime.snapshot().unwrap(), initial);

    let cancelled = cancel(&mut runtime, 0);
    assert_eq!(cancelled.outcome, ClientCommandOutcomeDto::Accepted);
    assert_eq!(cancelled.stamp.revision, 1);
    assert!(cancelled.events.is_empty());
    assert!(cancelled.evidence.is_none());
    assert!(cancelled.view_patch.pending_action.is_none());
    assert!(cancelled.view_patch.turn_lifecycle.is_none());
    assert!(cancelled.view_patch.research.is_none());
    let expected = runtime.snapshot().expect("cancelled snapshot");
    assert!(expected.pending_action().is_none());
    assert_eq!(expected.research(), initial.research());

    let repeated = cancel(&mut runtime, 1);
    assert_eq!(repeated.outcome, ClientCommandOutcomeDto::Accepted);
    assert_eq!(repeated.stamp, cancelled.stamp);
    assert_eq!(runtime.snapshot().expect("unchanged snapshot"), expected);

    let rejected = cancel(&mut runtime, 0);
    assert!(matches!(
        rejected.outcome,
        ClientCommandOutcomeDto::Rejected { .. }
    ));
    assert_eq!(rejected.stamp, cancelled.stamp);

    let save = runtime.export_save_json().expect("save after cancellation");
    let mut reopened = LocalRuntime::default();
    reopened
        .open_save_json(map.clone(), ruleset.clone(), &save)
        .expect("reopen save");
    assert_eq!(reopened.snapshot().expect("restored snapshot"), expected);
    let replay = runtime.export_replay_json().expect("cancellation replay");
    assert!(replay.contains("cancelResearchSelection"));
    super::historical_receipts::check(
        &map,
        &ruleset,
        &replay,
        &expected,
        &[
            "fcfc7d385b9df68884491b78031fe4f633843f18ff0a2769b54a73d83b4271d4",
            "317d7685c6c012e65809631116840d16840029b18137232a2381d6240b5a92bb",
            "9b1e99a3613f07d99b8a6c25a741cae973ec0746197ff035c732c9703bf24b93",
        ],
    );
    verify_imported_selection_receipt(&map, &ruleset, &replay);
    let verified =
        LocalRuntime::verify_replay_json(map, ruleset, &replay).expect("verified replay");
    assert_eq!(verified.entry_count, 3);
    assert_eq!(verified.final_stamp.revision.get(), 1);
    assert_eq!(
        verified.final_stamp.state_digest.to_string(),
        cancelled.stamp.state_digest
    );
}

fn verify_imported_selection_receipt(
    map: &aonw_content::MapDefinition,
    ruleset: &aonw_content::RulesetDefinition,
    replay: &str,
) {
    // Captured before lifecycle eligibility was separated from pending choices.
    let old_hash = "d67bea64f17a902ffae80c68b7fd16fe804a57679ff4249be7af11b4ef041b71";
    let mut archive = aonw_contracts::ReplayLogDto::from_json(replay).unwrap();
    let result = &mut archive.segments[0].entries[0].result;
    assert_ne!(result.recipient_result_hash, old_hash);
    old_hash.clone_into(&mut result.recipient_result_hash);
    let verify = |log: &aonw_contracts::ReplayLogDto| {
        LocalRuntime::verify_replay_json(map.clone(), ruleset.clone(), &log.to_json().unwrap())
    };
    assert_eq!(
        verify(&archive)
            .expect("exact archived receipt")
            .entry_count,
        3
    );

    archive.segments[0].entries[0]
        .result
        .recipient_result_hash
        .replace_range(0..1, "e");
    assert!(matches!(
        verify(&archive),
        Err(aonw_local_runtime::PersistenceError::ReplayResultMismatch { entry: 0, .. })
    ));
    let result = &mut archive.segments[0].entries[0].result;
    old_hash.clone_into(&mut result.recipient_result_hash);
    result.accepted = false;
    assert!(matches!(
        verify(&archive),
        Err(aonw_local_runtime::PersistenceError::ReplayResultMismatch { entry: 0, .. })
    ));
}

fn cancel(
    runtime: &mut LocalRuntime,
    expected_revision: u64,
) -> aonw_contracts::client::ClientCommandResultDto {
    let ClientResponseBodyDto::Command { result } = dispatch(
        runtime,
        ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::CancelResearchSelection { expected_revision },
        },
    ) else {
        panic!("cancellation response")
    };
    *result
}

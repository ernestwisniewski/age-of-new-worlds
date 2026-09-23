use aonw_content::RulesetDefinition;
use aonw_domain::StateRevision;
use aonw_engine::GameEngine;

use super::*;
use crate::activity::tests::support::{Fixture, player};

fn stamp(revision: u64) -> SessionStamp {
    let f = Fixture::new();
    SessionStamp {
        revision: StateRevision::new(revision),
        state_digest: GameEngine::state_digest(&f.state),
        map_hash: f.map.content_hash().expect("map hash"),
        ruleset_hash: RulesetDefinition::standard()
            .content_hash()
            .expect("rules hash"),
    }
}

fn data(turn: u32, category: ActivityCategory) -> ActivityRecordData<&'static str> {
    ActivityRecordData {
        turn,
        category,
        subjects: ActivitySubjectsView::default(),
        event: "disclosed event",
    }
}

fn batch(
    before: u64,
    entries: Vec<ActivityRecordData<&'static str>>,
) -> ActivityBatch<&'static str> {
    ActivityBatch {
        recipient: player("test-player"),
        before: stamp(before),
        after: stamp(before + 1),
        entries,
    }
}

#[test]
fn filtered_pages_are_exclusive_complete_and_do_not_expose_another_recipient() {
    let actor = player("test-player");
    let mut history = ActivityHistory::new(actor.clone(), stamp(0));
    let entries = (0..180)
        .map(|index| {
            data(
                index / 10,
                if index % 2 == 0 {
                    ActivityCategory::Combat
                } else {
                    ActivityCategory::Diplomacy
                },
            )
        })
        .collect();
    history.append(batch(0, entries)).expect("append");
    let first = history
        .page(&actor, stamp(1), None, Some(ActivityCategory::Combat))
        .expect("first page");
    assert_eq!(first.entries.len(), ACTIVITY_HISTORY_PAGE_SIZE);
    assert_eq!(first.entries[0].sequence, 179);
    let second = history
        .page(
            &actor,
            stamp(1),
            first.next_before_sequence,
            Some(ActivityCategory::Combat),
        )
        .expect("second page");
    assert_eq!(second.entries.len(), 26);
    assert_eq!(second.next_before_sequence, None);
    let sequences: Vec<_> = first
        .entries
        .iter()
        .chain(second.entries.iter())
        .map(|entry| entry.sequence)
        .collect();
    assert_eq!(
        sequences,
        (1u32..180)
            .step_by(2)
            .rev()
            .map(u64::from)
            .collect::<Vec<_>>()
    );
    assert!(!first.truncated);
    assert_eq!(
        history.page(&player("other"), stamp(1), None, None),
        Err(ActivityHistoryError::RecipientMismatch)
    );
    assert_eq!(
        history.timeline(&player("other"), stamp(1)),
        Err(ActivityHistoryError::RecipientMismatch)
    );
}

#[test]
fn capacity_trimming_is_explicit_and_timeline_counts_only_retained_history() {
    let actor = player("test-player");
    let mut history = ActivityHistory::new(actor.clone(), stamp(0));
    history
        .append(batch(
            0,
            vec![data(1, ActivityCategory::City); ACTIVITY_HISTORY_CAPACITY],
        ))
        .expect("full");
    history
        .append(batch(1, vec![data(2, ActivityCategory::Technology); 3]))
        .expect("trim");
    assert_eq!(history.entries().len(), ACTIVITY_HISTORY_CAPACITY);
    assert_eq!(history.entries().next().expect("oldest").sequence, 4);
    let page = history.page(&actor, stamp(2), None, None).expect("page");
    assert!(page.truncated);
    let timeline = history.timeline(&actor, stamp(2)).expect("timeline");
    assert_eq!(timeline.len(), 2);
    assert_eq!(timeline[0].city, 2045);
    assert_eq!(timeline[1].technology, 3);
    assert_eq!(timeline[0].turn, 1);
    assert_eq!(timeline[1].turn, 2);
    assert_eq!(
        timeline[0].combat + timeline[0].other + timeline[0].diplomacy,
        0
    );
}

#[test]
fn an_oversized_accepted_batch_retains_only_the_last_bounded_milestones() {
    let mut history = ActivityHistory::new(player("test-player"), stamp(0));
    history
        .append(batch(
            0,
            vec![data(2, ActivityCategory::Other); ACTIVITY_HISTORY_CAPACITY + 5],
        ))
        .expect("oversized batch");
    assert_eq!(history.entries().len(), ACTIVITY_HISTORY_CAPACITY);
    assert_eq!(history.entries().next().expect("oldest").sequence, 6);
    assert_eq!(history.next_sequence(), 2054);
}

#[test]
fn empty_transitions_advance_the_stamp_without_counting_hidden_or_uninteresting_events() {
    let actor = player("test-player");
    let mut history = ActivityHistory::<&str>::new(actor.clone(), stamp(0));
    history
        .append(batch(0, Vec::new()))
        .expect("empty transition");
    assert_eq!(history.next_sequence(), 1);
    assert!(
        history
            .timeline(&actor, stamp(1))
            .expect("empty timeline")
            .is_empty()
    );
    assert_eq!(
        history.page(&actor, stamp(0), None, None),
        Err(ActivityHistoryError::StampMismatch)
    );
    history
        .append(batch(1, vec![data(1, ActivityCategory::Other)]))
        .expect("visible milestone");
    assert_eq!(history.entries().next().expect("first").sequence, 1);
}

#[test]
fn malformed_appends_are_atomic_and_duplicate_delivery_never_counts_twice() {
    let mut history = ActivityHistory::new(player("test-player"), stamp(0));
    history
        .append(batch(0, vec![data(5, ActivityCategory::City)]))
        .expect("first");
    let unchanged = history.clone();
    let mut wrong_actor = batch(1, Vec::new());
    wrong_actor.recipient = player("other");
    let mut wrong_world = batch(1, Vec::new());
    wrong_world.after.map_hash = wrong_world.after.ruleset_hash;
    let mut skipped_revision = batch(1, Vec::new());
    skipped_revision.after.revision = StateRevision::new(3);
    for invalid in [
        batch(0, vec![data(5, ActivityCategory::City)]),
        wrong_actor,
        wrong_world,
        skipped_revision,
        batch(
            1,
            vec![
                data(6, ActivityCategory::Other),
                data(4, ActivityCategory::Combat),
            ],
        ),
    ] {
        assert!(history.append(invalid).is_err());
        assert_eq!(history, unchanged);
    }
}

#[test]
fn restored_history_preserves_pagination_and_rejects_corrupt_sequences_or_order() {
    let actor = player("test-player");
    let mut history = ActivityHistory::new(actor.clone(), stamp(0));
    history
        .append(batch(
            0,
            vec![
                data(4, ActivityCategory::City),
                data(5, ActivityCategory::Technology),
            ],
        ))
        .expect("append");
    let records: Vec<_> = history.entries().cloned().collect();
    let restored =
        ActivityHistory::restore(actor.clone(), stamp(1), 0, 3, records.clone()).expect("restore");
    assert_eq!(restored, history);
    for next in [0, 1, 2, 4] {
        assert!(
            ActivityHistory::restore(actor.clone(), stamp(1), 0, next, records.clone()).is_err()
        );
    }
    let mut gap = records.clone();
    gap[0].sequence = 2;
    let mut future = records.clone();
    future[0].revision = 2;
    let mut reversed = records.clone();
    reversed[1].data.turn = 3;
    let mut reverse_revision = records.clone();
    reverse_revision[1].revision = 0;
    for invalid in [gap, future, reversed, reverse_revision] {
        assert!(ActivityHistory::restore(actor.clone(), stamp(1), 0, 3, invalid).is_err());
    }
    let oversized = vec![records[0].clone(); ACTIVITY_HISTORY_CAPACITY + 1];
    assert!(ActivityHistory::restore(actor, stamp(1), 0, 9999, oversized).is_err());
}

#[test]
fn cursor_and_sequence_boundaries_fail_without_mutation() {
    let actor = player("test-player");
    let record = ActivityRecord {
        sequence: u64::MAX - 1,
        revision: 1,
        data: data(1, ActivityCategory::Other),
    };
    let mut history = ActivityHistory::restore(actor.clone(), stamp(1), 0, u64::MAX, vec![record])
        .expect("last sequence");
    let before = history.clone();
    assert_eq!(
        history.append(batch(1, vec![data(1, ActivityCategory::Other)])),
        Err(ActivityHistoryError::SequenceOverflow)
    );
    assert_eq!(history, before);
    assert_eq!(
        history.page(&actor, stamp(1), Some(0), None),
        Err(ActivityHistoryError::InvalidSequence)
    );
    let empty = ActivityHistory::<&str>::new(actor.clone(), stamp(0));
    assert_eq!(
        empty.page(&actor, stamp(0), Some(2), None),
        Err(ActivityHistoryError::InvalidSequence)
    );
    assert!(
        empty
            .page(&actor, stamp(0), None, None)
            .expect("empty")
            .entries
            .is_empty()
    );
}

mod entities;
pub(super) mod support;

use aonw_content::RulesetDefinition;
use aonw_domain::{DiplomaticProposalKind, GameOutcome, HexCoord};
use aonw_engine::{DomainEvent, GameEngine, PlayerCommand, SendDiplomaticProposalCommand};

use super::{ActivityCategory, ActivityProjectionError, project_recipient_activity};
use crate::{PlayerDiplomacyView, PlayerTurnLifecycleView, ProjectedView};
use support::{Fixture, player, worker};

#[test]
fn compact_observations_match_complete_views_for_every_recipient() {
    use super::{ActivityObservation, project_observed_activity};
    use aonw_domain::{FogOfWarState, GameState, PlayerFogState, UnitOccupancyPolicy};
    let mut f = Fixture::new();
    f.state = GameState::builder(
        f.state.revision(),
        f.state.turn(),
        f.state.bounds(),
        UnitOccupancyPolicy::Exclusive,
        f.state.units().iter().cloned(),
    )
    .with_cities(f.state.cities().iter().cloned())
    .with_match_lifecycle(f.state.match_lifecycle().clone())
    .with_diplomacy(f.state.diplomacy().clone())
    .with_fog_of_war(
        FogOfWarState::try_new([
            PlayerFogState::new(player("test-player"), [], []),
            PlayerFogState::new(
                player("player-2"),
                [HexCoord::new(1, 1)],
                [HexCoord::new(1, 1)],
            ),
            PlayerFogState::new(player("player-3"), [], []),
        ])
        .expect("fog"),
    )
    .try_build()
    .expect("fog state");
    let result = f.complete_work();
    for recipient in ["test-player", "player-2", "player-3"] {
        let actor = player(recipient);
        let before = ActivityObservation::for_recipient(&f.state, &actor).expect("before");
        let after = ActivityObservation::for_recipient(result.state(), &actor).expect("after");
        let full_before = f.project(&f.state, recipient);
        let full_after = f.project(result.state(), recipient);
        assert_eq!(
            project_observed_activity(&before, &after, result.events(), result.evidence()),
            project_recipient_activity(
                &full_before,
                &full_after,
                result.events(),
                result.evidence()
            )
        );
    }
    assert!(ActivityObservation::for_recipient(&f.state, &player("unknown")).is_none());
}

#[test]
fn private_diplomacy_history_has_no_third_party_entries_and_preserves_order() {
    let f = Fixture::new();
    let second = player("player-2");
    let result = GameEngine::apply_player_owned(
        f.state.clone(),
        f.context("test-player"),
        PlayerCommand::SendDiplomaticProposal(SendDiplomaticProposalCommand::new(
            9,
            &second,
            DiplomaticProposalKind::Friendship,
            Some("private-proposal"),
            0,
        )),
    )
    .expect("proposal");
    assert!(result.is_accepted());
    let digest = GameEngine::state_digest(result.state());
    for (recipient, count) in [("test-player", 1), ("player-2", 1), ("player-3", 0)] {
        let before = f.project(&f.state, recipient);
        let after = f.project(result.state(), recipient);
        let entries =
            project_recipient_activity(&before, &after, result.events(), result.evidence())
                .expect("activity");
        assert_eq!(entries.len(), count);
        if let Some(entry) = entries.first() {
            assert_eq!(entry.turn(), 4);
            assert_eq!(entry.category(), ActivityCategory::Diplomacy);
            assert_eq!(entry.event(), &result.events()[0]);
            assert!(entry.subjects().units().is_empty());
            assert!(entry.subjects().cities().is_empty());
        }
    }
    assert_eq!(GameEngine::state_digest(result.state()), digest);
}

#[test]
fn completed_work_uses_the_completed_turn_and_excludes_science_and_turn_substeps() {
    let f = Fixture::new();
    let result = f.complete_work();
    assert!(
        result
            .events()
            .iter()
            .any(|event| matches!(event, DomainEvent::WorkerCompletedJob(_)))
    );
    assert!(
        result
            .events()
            .iter()
            .any(|event| matches!(event, DomainEvent::TurnEnded(_)))
    );
    let before = f.project(&f.state, "test-player");
    let after = f.project(result.state(), "test-player");
    let entries = project_recipient_activity(&before, &after, result.events(), result.evidence())
        .expect("activity");
    let completed = entries
        .iter()
        .find(|entry| matches!(entry.event(), DomainEvent::WorkerCompletedJob(_)))
        .expect("worker milestone");
    assert_eq!(completed.turn(), 4);
    assert_eq!(completed.category(), ActivityCategory::City);
    assert_eq!(
        completed.subjects().units()[0].name.as_ref(),
        "Recorded worker"
    );
    assert!(!entries.iter().any(|entry| matches!(
        entry.event(),
        DomainEvent::ResearchPointsGained(_) | DomainEvent::TurnEnded(_)
    )));
}

#[test]
fn removed_subject_retains_its_original_name_and_coordinate() {
    let f = Fixture::new();
    let result = f.complete_work();
    let before = f.project(&f.state, "test-player");
    let mut after = f.project(result.state(), "test-player");
    after = after.without_activity_test_units();
    let entries = project_recipient_activity(&before, &after, result.events(), result.evidence())
        .expect("activity");
    let subject = entries
        .iter()
        .flat_map(|entry| entry.subjects().units())
        .find(|unit| unit.id.as_str() == "worker")
        .expect("retained subject");
    assert_eq!(subject.name.as_ref(), "Recorded worker");
    assert_eq!(subject.coordinate, HexCoord::new(1, 1));
}

#[test]
fn currently_hidden_subject_cannot_replace_the_name_seen_before_the_event() {
    let f = Fixture::new();
    let result = f.complete_work();
    let before = f.project(&f.state, "test-player");
    let worker_id = before
        .units()
        .iter()
        .find(|unit| unit.id().as_str() == "worker")
        .expect("worker")
        .id()
        .clone();
    // The viewer is different from the worker owner, and sees the completed site only before.
    let viewer = player("observer");
    let before = before.with_activity_test_recipient(viewer.clone());
    let misleading = worker("Secret later name", "test-player");
    let unit = crate::PlayerUnitView::from_unit(
        &f.state,
        RulesetDefinition::standard(),
        &misleading,
        false,
    );
    let after = ProjectedView::new(
        PlayerTurnLifecycleView::default(),
        GameOutcome::ongoing(),
        PlayerDiplomacyView::default(),
        vec![unit],
        Vec::new(),
        Vec::new(),
        (Vec::new(), Vec::new()),
    )
    .with_activity_test_recipient(viewer)
    .with_activity_test_turn(4)
    .with_fog(&[], &[]);
    let entries = project_recipient_activity(&before, &after, result.events(), result.evidence())
        .expect("activity");
    let subject = entries
        .iter()
        .flat_map(|entry| entry.subjects().units())
        .next()
        .expect("previously visible worker");
    assert_eq!(subject.name.as_ref(), "Recorded worker");
    assert_eq!(subject.id, worker_id);
}

#[test]
fn hidden_construction_contributes_no_history_or_context() {
    let f = Fixture::new();
    let result = f.complete_work();
    let before = f.project(&f.state, "player-3").with_fog(&[], &[]);
    let after = f.project(result.state(), "player-3").with_fog(&[], &[]);
    let entries = project_recipient_activity(&before, &after, result.events(), result.evidence())
        .expect("activity");
    assert!(
        !entries
            .iter()
            .any(|entry| matches!(entry.event(), DomainEvent::WorkerCompletedJob(_)))
    );
    assert!(
        entries
            .iter()
            .all(|entry| entry.subjects().units().is_empty())
    );
}

#[test]
fn rejects_recipient_switch_and_turn_regression_before_exposing_events() {
    let f = Fixture::new();
    let before = f.project(&f.state, "test-player");
    let other = f.project(&f.state, "player-2");
    assert_eq!(
        project_recipient_activity(&before, &other, &[], None),
        Err(ActivityProjectionError::RecipientChanged)
    );
    let earlier = before.clone().with_activity_test_turn(3);
    assert_eq!(
        project_recipient_activity(&before, &earlier, &[], None),
        Err(ActivityProjectionError::TurnRegressed)
    );
    assert!(
        project_recipient_activity(&before, &before, &[], None)
            .expect("empty transition")
            .is_empty()
    );
}

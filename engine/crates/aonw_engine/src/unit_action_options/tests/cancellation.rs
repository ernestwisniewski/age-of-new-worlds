use super::*;

#[test]
fn independent_cancel_blockers_match_all_three_commands_even_without_active_work() {
    for activity in [
        UnitActivity::default(),
        UnitActivity::new(Some(job()), None, None, None),
        UnitActivity::new(None, None, Some(origin()), None),
        UnitActivity::new(Some(job()), None, Some(origin()), None),
    ] {
        // Imported worker slots on other kinds use the very same preflight.
        let unit = unit(
            UnitKind::Warrior,
            UnitPosture::Fortified,
            activity,
            Some(7),
            0,
        );
        for (revision, permission) in [(7, true), (7, false), (u64::MAX, true)] {
            let state = state(&unit, InteractionState::default(), revision);
            assert_cancel_preflights(&state, permission);
        }
        let base = state(&unit, InteractionState::default(), u64::MAX);
        let outcome = GameOutcome::try_new(
            base.match_lifecycle().identity(),
            GameOutcomeCondition::Draw,
            None,
            std::collections::BTreeMap::new(),
        )
        .unwrap();
        let terminal = GameState::builder(
            base.revision(),
            base.turn(),
            base.bounds(),
            base.occupancy_policy(),
            [unit],
        )
        .with_outcome(outcome)
        .try_build()
        .unwrap();
        assert_cancel_preflights(&terminal, false);
    }
}

fn assert_cancel_preflights(state: &GameState, permission: bool) {
    let options = inspect(state, permission);
    let revision = state.revision().get();
    let id = &options.unit_id;
    let map = map();
    let player = player();
    assert_eq!(options.can_cancel, options.cancel_rejection_code.is_none());
    for (command, projected) in [
        (
            PlayerCommand::CancelUnitAction(UnitActionCommand::new(revision, id)),
            options.cancel_rejection_code,
        ),
        (
            PlayerCommand::CancelWorkerJob(CancelWorkerJobCommand::new(revision, id)),
            options.worker_job_cancel_rejection_code,
        ),
        (
            PlayerCommand::CancelWorkerAssignment(CancelWorkerAssignmentCommand::new(revision, id)),
            options.worker_assignment_cancel_rejection_code,
        ),
    ] {
        let transition = GameEngine::apply_player_owned(
            state.clone(),
            context(&map, &player, permission),
            command,
        )
        .unwrap();
        assert_eq!(
            transition.rejection().map(crate::DomainRejection::code),
            projected
        );
        if projected.is_some() {
            assert_eq!(transition.state(), state);
        }
    }
}

#[test]
fn typed_worker_cancel_preserves_other_activities_and_pending_interactions() {
    let unit = unit(
        UnitKind::Warrior,
        UnitPosture::AutoWorking,
        UnitActivity::new(Some(job()), None, Some(origin()), None),
        Some(7),
        2,
    );
    let interaction =
        InteractionState::default().with_pending(Some(PendingInteraction::ResearchSelection {
            owner_player_id: player(),
        }));
    let state = state(&unit, interaction.clone(), 7);
    let map = map();
    let player = player();
    let before = inspect(&state, true);
    assert_eq!(before.worker_job_cancel_rejection_code, None);
    assert_eq!(before.worker_assignment_cancel_rejection_code, None);
    let first = GameEngine::apply_player_owned(
        state,
        context(&map, &player, true),
        PlayerCommand::CancelWorkerJob(CancelWorkerJobCommand::new(7, unit.id())),
    )
    .unwrap();
    assert_eq!(
        first.state().unit(unit.id()),
        Some(&unit.with_worker_job(None))
    );
    assert_eq!(first.state().interaction(), &interaction);
    let next = inspect(first.state(), true);
    assert_eq!(
        next.worker_job_cancel_rejection_code,
        Some(CommandRejectionCode::WorkerJobNotActive)
    );
    assert_eq!(next.worker_assignment_cancel_rejection_code, None);
    let second = GameEngine::apply_player_owned(
        first.into_parts().state,
        context(&map, &player, true),
        PlayerCommand::CancelWorkerAssignment(CancelWorkerAssignmentCommand::new(8, unit.id())),
    )
    .unwrap();
    assert_eq!(
        second.state().unit(unit.id()),
        Some(
            &unit
                .with_worker_job(None)
                .after_worker_assignment_cancelled()
        )
    );
    assert_eq!(second.state().interaction(), &interaction);
    let final_options = inspect(second.state(), true);
    assert_eq!(
        final_options.worker_assignment_cancel_rejection_code,
        Some(CommandRejectionCode::WorkerAssignmentNotActive)
    );
    assert!(final_options.has_cancelable_order && final_options.can_cancel);
}

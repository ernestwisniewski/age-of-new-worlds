use super::*;

#[test]
fn projected_cancel_blockers_match_actual_command_boundaries() {
    for (activity, posture, command) in [
        (
            UnitActivity::new(Some(job()), None, Some(origin()), None),
            UnitPosture::Active,
            UnitOrderCancelCommand::WorkerJobCancel,
        ),
        (
            UnitActivity::new(None, None, Some(origin()), None),
            UnitPosture::Active,
            UnitOrderCancelCommand::WorkerAssignmentCancel,
        ),
        (
            UnitActivity::default(),
            UnitPosture::Fortified,
            UnitOrderCancelCommand::UnitCancel,
        ),
    ] {
        for (revision, permission, terminal, expected) in [
            (7, true, false, None),
            (
                7,
                false,
                false,
                Some(CommandRejectionCode::TurnPlayerNotActive),
            ),
            (
                u64::MAX,
                true,
                false,
                Some(CommandRejectionCode::StateRevisionOverflow),
            ),
            (
                u64::MAX,
                false,
                true,
                Some(CommandRejectionCode::MatchFinished),
            ),
        ] {
            let unit = unit(UnitKind::Warrior, posture, activity.clone(), Some(7), 0);
            let mut state = state(&unit, InteractionState::default(), revision);
            if terminal {
                let outcome = GameOutcome::try_new(
                    state.match_lifecycle().identity(),
                    GameOutcomeCondition::Draw,
                    None,
                    std::collections::BTreeMap::new(),
                )
                .unwrap();
                state = GameState::builder(
                    state.revision(),
                    state.turn(),
                    state.bounds(),
                    state.occupancy_policy(),
                    state.units().iter().cloned(),
                )
                .with_outcome(outcome)
                .try_build()
                .unwrap();
            }
            let options = inspect(&state, permission);
            let order = options.active_order.unwrap();
            assert_eq!(order.cancel_command, command);
            assert_eq!(order.cancellation_rejection_code, expected);
            let map = map();
            let player = player();
            let transition = GameEngine::apply_player_owned(
                state.clone(),
                context(&map, &player, permission),
                cancel(command, revision, unit.id()),
            )
            .unwrap();
            assert_eq!(
                transition.rejection().map(crate::DomainRejection::code),
                expected
            );
            if expected.is_some() {
                assert_eq!(transition.state(), &state);
            }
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
    let first = GameEngine::apply_player_owned(
        state,
        context(&map, &player, true),
        cancel(UnitOrderCancelCommand::WorkerJobCancel, 7, unit.id()),
    )
    .unwrap();
    assert_eq!(
        first.state().unit(unit.id()),
        Some(&unit.with_worker_job(None))
    );
    assert_eq!(first.state().interaction(), &interaction);
    let next = inspect(first.state(), true).active_order.unwrap();
    assert_eq!(
        next.cancel_command,
        UnitOrderCancelCommand::WorkerAssignmentCancel
    );
    let second = GameEngine::apply_player_owned(
        first.into_parts().state,
        context(&map, &player, true),
        cancel(next.cancel_command, 8, unit.id()),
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
    assert_eq!(
        inspect(second.state(), true).active_order.unwrap().kind,
        ActiveUnitOrderKind::Other
    );
}

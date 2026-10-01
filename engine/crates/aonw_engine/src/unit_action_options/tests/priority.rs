use super::*;

#[test]
fn exclusive_order_priority_retains_imported_composites_and_exact_cancel_scope() {
    use ActiveUnitOrderKind as Kind;
    let composite = UnitActivity::new(
        Some(job()),
        Some(founding_job()),
        Some(origin()),
        Some(artifact()),
    );
    for (unit_kind, posture, activity, expected, command) in [
        (
            UnitKind::Scout,
            UnitPosture::AutoExploring,
            composite.clone(),
            Kind::Founding,
            UnitOrderCancelCommand::UnitCancel,
        ),
        (
            UnitKind::Scout,
            UnitPosture::AutoExploring,
            UnitActivity::new(Some(job()), None, Some(origin()), Some(artifact())),
            Kind::AutoExplore,
            UnitOrderCancelCommand::UnitCancel,
        ),
        (
            UnitKind::Worker,
            UnitPosture::AutoWorking,
            UnitActivity::new(Some(job()), None, Some(origin()), Some(artifact())),
            Kind::AutoWork,
            UnitOrderCancelCommand::UnitCancel,
        ),
        (
            UnitKind::Worker,
            UnitPosture::Fortified,
            UnitActivity::new(Some(job()), None, Some(origin()), Some(artifact())),
            Kind::WorkerJob,
            UnitOrderCancelCommand::WorkerJobCancel,
        ),
        (
            UnitKind::Worker,
            UnitPosture::Fortified,
            UnitActivity::new(None, None, Some(origin()), Some(artifact())),
            Kind::WorkerAssignment,
            UnitOrderCancelCommand::WorkerAssignmentCancel,
        ),
        (
            UnitKind::Warrior,
            UnitPosture::Fortified,
            UnitActivity::new(Some(job()), None, Some(origin()), Some(artifact())),
            Kind::Excavation,
            UnitOrderCancelCommand::UnitCancel,
        ),
        (
            UnitKind::Warrior,
            UnitPosture::Fortified,
            UnitActivity::new(Some(job()), None, Some(origin()), None),
            Kind::Fortification,
            UnitOrderCancelCommand::UnitCancel,
        ),
        (
            UnitKind::Warrior,
            UnitPosture::Active,
            UnitActivity::new(Some(job()), None, Some(origin()), None),
            Kind::WorkerJob,
            UnitOrderCancelCommand::WorkerJobCancel,
        ),
        (
            UnitKind::Warrior,
            UnitPosture::AutoExploring,
            UnitActivity::new(None, None, Some(origin()), None),
            Kind::WorkerAssignment,
            UnitOrderCancelCommand::WorkerAssignmentCancel,
        ),
        (
            UnitKind::Warrior,
            UnitPosture::AutoExploring,
            UnitActivity::default(),
            Kind::Other,
            UnitOrderCancelCommand::UnitCancel,
        ),
        (
            UnitKind::Scout,
            UnitPosture::AutoWorking,
            UnitActivity::default(),
            Kind::Other,
            UnitOrderCancelCommand::UnitCancel,
        ),
    ] {
        let unit = unit(unit_kind, posture, activity, None, 6);
        let state = state(&unit, InteractionState::default(), 7);
        let options = inspect(&state, true);
        let order = options.active_order.expect("exclusive mode");
        assert_eq!((order.kind, order.cancel_command), (expected, command));
        assert_eq!(order.cancellation_rejection_code, None);
        assert!(options.has_cancelable_order);
    }
}

#[test]
fn pending_and_draft_precede_saved_modes_while_skip_is_independent() {
    let unit = unit(
        UnitKind::Worker,
        UnitPosture::AutoWorking,
        UnitActivity::new(Some(job()), Some(founding_job()), None, None),
        None,
        0,
    );
    let draft = CityFoundingDraft::new(
        unit.id().clone(),
        unit.owner_player_id().clone(),
        origin(),
        [origin()],
    );
    let base = InteractionState::default().with_city_founding_draft(Some(draft));
    for pending in [
        PendingInteraction::WorkerActionSelection {
            owner_player_id: player(),
            unit_id: unit.id().clone(),
            improvement: None,
        },
        PendingInteraction::MerchantTradeRouteSelection {
            owner_player_id: player(),
            unit_id: unit.id().clone(),
        },
        PendingInteraction::MerchantMoveToCitySelection {
            owner_player_id: player(),
            unit_id: unit.id().clone(),
        },
        PendingInteraction::AttackTargeting {
            owner_player_id: player(),
            unit_id: unit.id().clone(),
            defender: None,
        },
        PendingInteraction::CommanderMergeSelection {
            owner_player_id: player(),
            unit_id: unit.id().clone(),
        },
    ] {
        let state = state(&unit, base.clone().with_pending(Some(pending)), 7);
        assert_eq!(
            inspect(&state, true).active_order.unwrap().kind,
            ActiveUnitOrderKind::Other
        );
    }
    let draft_state = state(&unit, base, 7);
    assert_eq!(
        inspect(&draft_state, true).active_order.unwrap().kind,
        ActiveUnitOrderKind::Founding
    );
    let skipped = unit.after_skip_turn();
    let state = state(&skipped, InteractionState::default().after_skip(&unit), 7);
    let options = inspect(&state, true);
    assert!(options.is_turn_skipped);
    assert_eq!(
        options.active_order.unwrap().kind,
        ActiveUnitOrderKind::Founding
    );
}

#[test]
fn healing_presentation_uses_native_health_without_changing_action_legality() {
    for (health, can_heal) in [
        (None, false),
        (Some(7), true),
        (Some(10), false),
        (Some(11), false),
    ] {
        for posture in [UnitPosture::Active, UnitPosture::Fortified] {
            let unit = unit(
                UnitKind::Warrior,
                posture,
                UnitActivity::default(),
                health,
                0,
            );
            let state = state(&unit, InteractionState::default(), 7);
            let options = inspect(&state, true);
            assert_eq!(options.can_heal, can_heal);
            assert!(options.can_fortify);
            assert_eq!(
                options.active_order.map(|order| order.kind),
                (posture == UnitPosture::Fortified).then_some(if can_heal {
                    ActiveUnitOrderKind::Healing
                } else {
                    ActiveUnitOrderKind::Fortification
                })
            );
        }
    }
}

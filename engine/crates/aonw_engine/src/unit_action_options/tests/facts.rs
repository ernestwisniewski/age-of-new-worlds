use super::*;

#[test]
fn interactions_and_imported_activities_leave_both_worker_cancellations_available() {
    let unit = unit(
        UnitKind::Worker,
        UnitPosture::AutoWorking,
        UnitActivity::new(
            Some(job()),
            Some(founding_job()),
            Some(origin()),
            Some(artifact()),
        ),
        None,
        0,
    );
    let draft = CityFoundingDraft::new(unit.id().clone(), player(), origin(), [origin()]);
    let pending = PendingInteraction::WorkerActionSelection {
        owner_player_id: player(),
        unit_id: unit.id().clone(),
        improvement: None,
    };
    let interaction = InteractionState::new(Some(draft), Some(pending));
    let options = inspect(&state(&unit, interaction, 7), true);
    assert_eq!(options.worker_job_cancel_rejection_code, None);
    assert_eq!(options.worker_assignment_cancel_rejection_code, None);
    assert!(options.has_cancelable_order && options.can_cancel);
    assert!(!options.is_turn_skipped);
}

#[test]
fn draft_and_pending_selection_are_scoped_to_the_queried_unit_and_recipient() {
    let own = unit(
        UnitKind::Worker,
        UnitPosture::Active,
        UnitActivity::default(),
        None,
        2,
    );
    let map = map();
    let recipient = player();
    for owner in [recipient.clone(), PlayerId::new("other").unwrap()] {
        let id = UnitId::new("second").unwrap();
        let second = Unit::builder(
            id.clone(),
            owner.clone(),
            UnitKind::Worker,
            "Second",
            HexCoord::new(1, 0),
            MovementUnits::new(2),
        )
        .build()
        .unwrap();
        let draft = CityFoundingDraft::new(
            id.clone(),
            owner.clone(),
            second.position(),
            [second.position()],
        );
        let pending = PendingInteraction::WorkerActionSelection {
            owner_player_id: owner.clone(),
            unit_id: id.clone(),
            improvement: None,
        };
        let state = GameState::builder(
            StateRevision::new(7),
            1,
            map.bounds(),
            UnitOccupancyPolicy::Exclusive,
            [own.clone(), second],
        )
        .with_interaction(InteractionState::new(Some(draft), Some(pending)))
        .try_build()
        .unwrap();
        let inspect_unit = |unit_id: &UnitId| {
            GameEngine::unit_action_options(
                &state,
                context(&map, &recipient, true),
                UnitActionOptionsQuery::new(7, unit_id),
            )
        };
        let first = inspect_unit(own.id()).unwrap();
        assert!(!first.has_cancelable_order);
        if owner == recipient {
            let second = inspect_unit(&id).unwrap();
            assert!(second.has_cancelable_order);
        } else {
            assert_eq!(
                inspect_unit(&id),
                Err(CommandRejectionCode::UnitNotControlled)
            );
        }
    }
}

#[test]
fn healing_uses_native_health_independently_of_fortification() {
    for (health, effective, can_heal) in [
        (None, 10, false),
        (Some(7), 7, true),
        (Some(10), 10, false),
        (Some(11), 10, false),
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
            assert_eq!(options.hit_points, Some(effective));
            assert_eq!(options.maximum_hit_points, Some(10));
            assert_eq!(options.can_heal, can_heal);
            assert!(options.can_fortify);
            assert_eq!(
                options.has_cancelable_order,
                posture == UnitPosture::Fortified
            );
        }
    }
}

#[test]
fn health_uses_the_actual_army_or_withholds_both_values_when_undefined() {
    use aonw_domain::{ArmyTroop, TroopKind};

    for (troops, expected) in [(2, Some(14)), (u32::MAX, None)] {
        let commander = Unit::builder(
            UnitId::new("commander").unwrap(),
            player(),
            UnitKind::Commander,
            "Commander",
            origin(),
            MovementUnits::ZERO,
        )
        .with_army([ArmyTroop::new(TroopKind::Warrior, troops)])
        .build()
        .unwrap();
        let state = state(&commander, InteractionState::default(), 7);
        let options = inspect(&state, false);
        assert_eq!(options.maximum_hit_points, expected);
        assert_eq!(options.hit_points, expected);
        assert!(!options.can_heal);
        assert_eq!(state.units()[0].hit_points(), None);
    }
}

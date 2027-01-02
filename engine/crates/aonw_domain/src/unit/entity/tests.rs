use crate::{
    ArmyTroop, ArtifactId, CityFoundingJob, HexCoord, MovementUnits, PlayerId, TroopKind, Unit,
    UnitActivity, UnitBuildError, UnitId, UnitKind, WorkerJob,
};

fn builder() -> super::UnitBuilder {
    Unit::builder(
        UnitId::new("unit-1").expect("unit id"),
        PlayerId::new("player-1").expect("player id"),
        UnitKind::Worker,
        "unit.worker",
        HexCoord::new(1, 2),
        MovementUnits::new(6),
    )
}

#[test]
fn full_unit_preserves_non_movement_fields_and_derives_availability() {
    let activity = UnitActivity::new(
        Some(WorkerJob::RoadConstruction {
            target: HexCoord::new(2, 2),
            remaining_turns: 1,
            total_turns: 3,
        }),
        Some(CityFoundingJob::new(
            HexCoord::new(1, 2),
            [HexCoord::new(1, 1), HexCoord::new(2, 2)],
            2,
            4,
        )),
        Some(HexCoord::new(1, 2)),
        Some(ArtifactId::new("ruins-1").expect("artifact id")),
    );
    let unit = builder()
        .with_army([ArmyTroop::new(TroopKind::Settler, 2)])
        .with_activity(activity.clone())
        .with_worker_build_charges(4)
        .with_hit_points(Some(7))
        .with_experience_points(12)
        .build()
        .expect("unit");

    assert_eq!(unit.activity(), &activity);
    assert_eq!(unit.worker_build_charges(), 4);
    assert_eq!(unit.hit_points(), Some(7));
    assert_eq!(unit.experience_points(), 12);
    assert!(unit.activity().blocks_manual_movement());

    let cancelled = unit.after_cancel_action(MovementUnits::new(10), None);
    assert_eq!(cancelled.activity(), &UnitActivity::default());
}

#[test]
fn unit_rejects_invalid_army_and_job_duration() {
    assert_eq!(
        builder()
            .with_army([ArmyTroop::new(TroopKind::Warrior, 0)])
            .build(),
        Err(UnitBuildError::EmptyTroop(TroopKind::Warrior))
    );
    assert_eq!(
        builder()
            .with_army([
                ArmyTroop::new(TroopKind::Settler, 1),
                ArmyTroop::new(TroopKind::Warrior, 2),
                ArmyTroop::new(TroopKind::Settler, 3),
            ])
            .build(),
        Err(UnitBuildError::DuplicateTroop(TroopKind::Settler))
    );
    let invalid = UnitActivity::new(
        Some(WorkerJob::RoadConstruction {
            target: HexCoord::new(0, 0),
            remaining_turns: 4,
            total_turns: 3,
        }),
        None,
        None,
        None,
    );
    assert_eq!(
        builder().with_activity(invalid).build(),
        Err(UnitBuildError::InvalidJobDuration)
    );
}

#[test]
fn unit_actions_preserve_reversible_skip_and_clear_owned_orders() {
    let skipped = builder().build().expect("unit").after_skip_turn();
    assert_eq!(skipped.movement_units(), MovementUnits::ZERO);
    let cancelled =
        skipped.after_cancel_action(MovementUnits::new(20), Some(MovementUnits::new(6)));
    assert_eq!(cancelled.movement_units(), MovementUnits::new(6));

    let fortified = cancelled.after_fortify();
    assert_eq!(fortified.posture(), crate::UnitPosture::Fortified);
    assert_eq!(fortified.movement_units(), MovementUnits::ZERO);
    assert_eq!(
        fortified
            .after_cancel_action(MovementUnits::new(10), None)
            .movement_units(),
        MovementUnits::new(10)
    );
}

#[test]
fn combat_only_invalidates_the_queued_path_when_the_unit_is_displaced() {
    use crate::{MovementStep, QueuedMovePath};

    let origin = HexCoord::new(1, 2);
    let next = HexCoord::new(2, 2);
    let cost = MovementUnits::new(MovementUnits::PER_POINT);
    let path = QueuedMovePath::try_new(
        next,
        [
            MovementStep::new(origin, MovementUnits::ZERO, MovementUnits::ZERO),
            MovementStep::new(next, cost, cost),
        ],
    )
    .expect("queued path");
    let unit = builder()
        .with_queued_path(Some(path.clone()))
        .build()
        .expect("unit with orders");

    let stayed = unit.after_combat(origin, Some(2), 1, true);
    assert_eq!(stayed.queued_path(), Some(&path));
    let retreated = unit.after_combat(HexCoord::new(1, 1), Some(2), 1, true);
    assert!(retreated.queued_path().is_none());
    assert_eq!(retreated.movement_units(), MovementUnits::ZERO);
}

#[test]
fn road_plan_requires_a_stationary_worker_and_an_unbroken_simple_path() {
    let a = HexCoord::new(1, 2);
    let b = HexCoord::new(2, 2);
    let c = HexCoord::new(3, 2);
    let restore_order = |path: Vec<HexCoord>, movement, bypass| {
        let job = WorkerJob::RoadPlan {
            report_stop: false,
            target: a,
            bypass,
            path: path.into_boxed_slice(),
            destination: crate::CityId::new("east").unwrap(),
            remaining_turns: 1,
            total_turns: 2,
        };
        Unit::builder(
            UnitId::new("road").unwrap(),
            PlayerId::new("one").unwrap(),
            UnitKind::Worker,
            "Road",
            a,
            movement,
        )
        .with_activity(UnitActivity::new(Some(job), None, None, None))
        .build()
    };
    assert_eq!(
        restore_order(vec![a, b], MovementUnits::ZERO, Some(c)),
        Err(UnitBuildError::InvalidRoadPlan)
    );
    let bypass = restore_order(vec![a, b], MovementUnits::ZERO, Some(b)).unwrap();
    let job = bypass.activity().worker_job().unwrap();
    assert_eq!(&job.with_remaining_turns(1), job);
    let restore = |path, movement| restore_order(path, movement, None);
    for path in [vec![], vec![b, c], vec![a, c], vec![a, b, a]] {
        assert_eq!(
            restore(path, MovementUnits::ZERO),
            Err(UnitBuildError::InvalidRoadPlan)
        );
    }
    assert_eq!(
        restore(vec![a, b], MovementUnits::new(2)),
        Err(UnitBuildError::InvalidRoadPlan)
    );
    let active = restore(vec![a, b, c], MovementUnits::ZERO).expect("valid plan");
    assert!(
        active
            .after_combat(a, Some(1), 0, true)
            .activity()
            .worker_job()
            .is_some()
    );
    assert!(
        active
            .after_combat(b, Some(1), 0, true)
            .activity()
            .worker_job()
            .is_none()
    );
}

#[test]
fn an_interrupted_return_survives_passive_combat_but_not_orders_or_reset() {
    use crate::SupplyReturnStop;

    let reason = Some(SupplyReturnStop::SupplyLost);
    let at = HexCoord::new(1, 2);
    let next = HexCoord::new(2, 2);
    let points = MovementUnits::new(6);
    let unit = Unit::builder(
        UnitId::new("guard").unwrap(),
        PlayerId::new("owner").unwrap(),
        UnitKind::Warrior,
        "Guard",
        at,
        points,
    )
    .with_supply_return_stop(reason)
    .build()
    .unwrap();
    assert_eq!(unit.supply_return_stop(), reason);
    assert_eq!(
        unit.after_combat(at, Some(2), 1, false)
            .supply_return_stop(),
        reason
    );
    for updated in [
        unit.after_combat(at, Some(2), 1, true),
        unit.after_combat(next, Some(2), 1, false),
        unit.after_movement(next, MovementUnits::ZERO, None)
            .unwrap(),
        unit.after_fortify(),
        unit.after_skip_turn(),
        unit.after_auto_explore_started(),
        unit.after_turn_movement_reset(points),
        unit.after_artifact_excavation_started(ArtifactId::new("ruins").unwrap()),
    ] {
        assert_eq!(updated.supply_return_stop(), None);
    }
}

#[test]
fn restore_rejects_an_interrupted_return_with_a_conflicting_order() {
    use crate::{SupplyReturnStop, UnitPosture};

    let activity =
        UnitActivity::default().with_artifact_excavation(Some(ArtifactId::new("ruins").unwrap()));
    for invalid in [
        builder().with_posture(UnitPosture::Fortified),
        builder().with_activity(activity),
    ] {
        assert_eq!(
            invalid
                .with_supply_return_stop(Some(SupplyReturnStop::LostSight))
                .build(),
            Err(UnitBuildError::InvalidSupplyReturnStop)
        );
    }
}

#[test]
fn bypass_alerts_require_idle_workers_and_respond_to_new_orders() {
    use crate::{BypassStop, BypassStopReason};
    let endpoint = HexCoord::new(2, 2);
    let stop = Some(BypassStop {
        reason: BypassStopReason::Occupied,
        endpoint,
    });
    let worker = builder().with_bypass_stop(stop).build().unwrap();
    let points = MovementUnits::new(6);
    assert_eq!(
        worker
            .after_combat(worker.position(), Some(1), 0, false)
            .bypass_stop(),
        stop
    );
    for changed in [
        worker.after_turn_movement_reset(points),
        worker
            .after_movement(endpoint, MovementUnits::ZERO, None)
            .unwrap(),
        worker.after_skip_turn(),
        worker.after_worker_assigned(worker.position()),
        worker.after_worker_automation_started(),
        worker.after_worker_job_started(WorkerJob::RoadConstruction {
            target: worker.position(),
            remaining_turns: 2,
            total_turns: 2,
        }),
    ] {
        assert_eq!(changed.bypass_stop(), None);
    }
    assert_eq!(
        builder()
            .with_bypass_stop(stop)
            .with_activity(UnitActivity::new(None, None, Some(worker.position()), None))
            .build(),
        Err(UnitBuildError::InvalidBypassStop)
    );
    let soldier = Unit::builder(
        UnitId::new("other").unwrap(),
        PlayerId::new("owner").unwrap(),
        UnitKind::Warrior,
        "Warrior",
        worker.position(),
        points,
    );
    assert_eq!(
        soldier.with_bypass_stop(stop).build(),
        Err(UnitBuildError::InvalidBypassStop)
    );
}

#[test]
fn combat_displacement_is_delivered_after_the_first_reset_only() {
    use crate::{BypassStop, BypassStopReason};
    let start = HexCoord::new(1, 2);
    let endpoint = HexCoord::new(2, 2);
    let after_combat = |report_stop| {
        let job = WorkerJob::RoadPlan {
            target: start,
            destination: crate::CityId::new("west").unwrap(),
            bypass: Some(endpoint),
            report_stop,
            path: Box::new([start, endpoint]),
            total_turns: 2,
            remaining_turns: 1,
        };
        let worker = builder().build().unwrap().after_worker_job_started(job);
        let same = worker.after_combat(start, Some(1), 0, false);
        assert!(same.activity().worker_job().is_some());
        assert_eq!(same.bypass_stop(), None);
        let moved = worker.after_combat(HexCoord::new(1, 1), Some(1), 0, false);
        assert_eq!(moved.activity().worker_job(), None);
        moved
    };
    assert_eq!(after_combat(false).bypass_stop(), None);
    let retreat = after_combat(true);
    let notice = Some(BypassStop {
        endpoint,
        reason: BypassStopReason::Displaced,
    });
    assert_eq!(retreat.bypass_stop(), notice);
    let points = MovementUnits::new(6);
    let reset = retreat.after_turn_movement_reset(points);
    assert_eq!(reset.bypass_stop(), notice);
    assert_eq!(reset.movement_units(), points);
    assert_eq!(reset.after_turn_movement_reset(points).bypass_stop(), None);
    assert_eq!(reset.after_skip_turn().bypass_stop(), None);
}

#[test]
fn road_cost_requires_exhaustion_and_survives_even_a_fortified_wake() {
    assert_eq!(
        builder().with_road_action_spent(true).build(),
        Err(UnitBuildError::InvalidRoadActionMovement)
    );
    let budget = MovementUnits::new(6);
    let spent = builder()
        .build()
        .unwrap()
        .after_road_action()
        .after_fortify();
    assert!(spent.road_action_spent());
    assert_eq!(
        spent.after_movement(spent.position(), budget, None),
        Err(UnitBuildError::InvalidRoadActionMovement)
    );
    for restored in [None, Some(budget)] {
        let woken = spent.after_cancel_action(budget, restored);
        assert!(woken.road_action_spent());
        assert_eq!(woken.movement_units(), MovementUnits::ZERO);
    }
    let next = spent.after_turn_movement_reset(budget);
    assert!(!next.road_action_spent());
    assert_eq!(
        next.after_cancel_action(budget, None).movement_units(),
        budget
    );
}

#[test]
fn repair_orders_bind_their_suffix_and_displacement_notices_to_one_worker() {
    use crate::{BypassStop, BypassStopReason};
    let start = HexCoord::new(1, 2);
    let endpoint = HexCoord::new(2, 2);
    let restore = |path: Vec<HexCoord>, remaining_turns| {
        let job = WorkerJob::RoadRepair {
            target: start,
            path: path.into(),
            remaining_turns,
            total_turns: 3,
        };
        Unit::builder(
            UnitId::new("road").unwrap(),
            PlayerId::new("one").unwrap(),
            UnitKind::Worker,
            "Road",
            start,
            MovementUnits::ZERO,
        )
        .with_activity(UnitActivity::new(Some(job), None, None, None))
        .build()
    };
    for (path, ticks) in [
        (vec![start, endpoint], 1),
        (vec![endpoint], 1),
        (vec![start, endpoint, start], 3),
        (vec![start, HexCoord::new(9, 8)], 2),
    ] {
        assert_eq!(restore(path, ticks), Err(UnitBuildError::InvalidRoadPlan));
    }
    let worker = restore(vec![start, endpoint], 2).unwrap();
    let job = worker.activity().worker_job().unwrap();
    assert_eq!(&job.with_remaining_turns(2), job);
    let displaced = worker.after_combat(HexCoord::new(1, 1), Some(1), 0, false);
    let stop = Some(BypassStop {
        endpoint,
        reason: BypassStopReason::Displaced,
    });
    assert_eq!(displaced.repair_stop(), stop);
    assert_eq!(displaced.bypass_stop(), None);
    assert!(displaced.activity().worker_job().is_none());
    let ready = displaced.after_turn_movement_reset(MovementUnits::new(6));
    assert_eq!(ready.repair_stop(), stop);
    assert_eq!(ready.after_skip_turn().repair_stop(), None);
    assert_eq!(
        ready
            .after_turn_movement_reset(MovementUnits::new(6))
            .repair_stop(),
        None
    );
    assert_eq!(
        builder()
            .with_bypass_stop(stop)
            .with_repair_stop(stop)
            .build(),
        Err(UnitBuildError::InvalidBypassStop)
    );
    assert_eq!(
        builder()
            .with_repair_stop(Some(BypassStop {
                endpoint,
                reason: BypassStopReason::AnchorLost
            }))
            .build(),
        Err(UnitBuildError::InvalidBypassStop)
    );
}

#[test]
fn improvement_repair_preserves_kind_and_displacement_but_never_two_notices() {
    use crate::{BypassStop, BypassStopReason, FieldImprovementKind as Kind};
    let start = HexCoord::new(1, 2);
    let endpoint = HexCoord::new(2, 2);
    let restore = |improvement, remaining_turns| {
        let job = WorkerJob::ImprovementRepair {
            target: start,
            improvement,
            path: Box::new([start, endpoint]),
            remaining_turns,
            total_turns: 3,
        };
        Unit::builder(
            UnitId::new("crew").unwrap(),
            PlayerId::new("one").unwrap(),
            UnitKind::Worker,
            "Crew",
            start,
            MovementUnits::ZERO,
        )
        .with_activity(UnitActivity::new(Some(job), None, None, None))
        .build()
    };
    for (kind, ticks) in [(Kind::FishingBoats, 2), (Kind::Farm, 1)] {
        assert_eq!(restore(kind, ticks), Err(UnitBuildError::InvalidRoadPlan));
    }
    let worker = restore(Kind::Farm, 2).unwrap();
    let job = worker.activity().worker_job().unwrap();
    assert_eq!(&job.with_remaining_turns(2), job);
    let displaced = worker.after_combat(HexCoord::new(1, 1), Some(1), 0, false);
    let stop = Some(BypassStop {
        endpoint,
        reason: BypassStopReason::Displaced,
    });
    assert_eq!(displaced.improvement_repair_stop(), stop);
    assert_eq!(displaced.repair_stop(), None);
    assert!(displaced.activity().worker_job().is_none());
    let ready = displaced.after_turn_movement_reset(MovementUnits::new(6));
    assert_eq!(ready.improvement_repair_stop(), stop);
    assert_eq!(ready.after_skip_turn().improvement_repair_stop(), None);
    assert_eq!(
        builder()
            .with_improvement_repair_stop(stop)
            .with_repair_stop(stop)
            .build(),
        Err(UnitBuildError::InvalidBypassStop)
    );
}

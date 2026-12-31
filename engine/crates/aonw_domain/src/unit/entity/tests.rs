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

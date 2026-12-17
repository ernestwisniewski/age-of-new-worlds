use super::*;
use aonw_contracts::client::{ClientCommandRejectionCodeDto as Code, ClientQueryResultDto};
use aonw_domain::{
    GameState, HexCoord, InteractionState, MovementStep, MovementUnits, QueuedMovePath, Unit,
    UnitActivity, UnitId, UnitKind, UnitPosture, WorkerJob,
};

#[test]
fn independent_cancellation_and_movement_facts_match_local_and_online_queries() {
    for submitted in [false, true] {
        let blocked = submitted.then_some(Code::TurnPlayerNotActive);
        for (kind, posture) in [
            (UnitKind::Warrior, UnitPosture::Fortified),
            (UnitKind::Worker, UnitPosture::AutoWorking),
            (UnitKind::Scout, UnitPosture::AutoExploring),
            (UnitKind::Warrior, UnitPosture::Active),
            (UnitKind::Worker, UnitPosture::Active),
        ] {
            // Imported units can have either or both worker slots independently of kind.
            for (job, assignment) in [(false, false), (true, false), (false, true), (true, true)] {
                let origin = HexCoord::new(0, 0);
                let activity = UnitActivity::new(
                    job.then_some(WorkerJob::RoadConstruction {
                        target: origin,
                        remaining_turns: 2,
                        total_turns: 3,
                    }),
                    None,
                    assignment.then_some(origin),
                    None,
                );
                let unit = queued_unit(kind, posture, activity);
                let ClientQueryResultDto::UnitActionOptions {
                    can_heal,
                    can_cancel,
                    cancel_rejection_code,
                    worker_job_cancel_rejection_code,
                    worker_assignment_cancel_rejection_code,
                    queued_move,
                    is_turn_skipped,
                    has_cancelable_order,
                    ..
                } = query_options(&unit, submitted)
                else {
                    panic!("action options")
                };
                assert!(has_cancelable_order);
                assert_eq!(can_cancel, !submitted);
                assert_eq!(cancel_rejection_code, blocked);
                assert_eq!(
                    worker_job_cancel_rejection_code,
                    blocked.or((!job).then_some(Code::WorkerJobNotActive))
                );
                assert_eq!(
                    worker_assignment_cancel_rejection_code,
                    blocked.or((!assignment).then_some(Code::WorkerAssignmentNotActive))
                );
                assert_eq!(
                    can_heal,
                    kind != UnitKind::Worker,
                    "Worker HP1 equals its maximum"
                );
                assert_eq!(is_turn_skipped, posture == UnitPosture::Active);
                assert_eq!(
                    queued_move.unwrap().future_turns,
                    (posture != UnitPosture::Fortified).then_some(1)
                );
            }
        }
    }
}

fn queued_unit(kind: UnitKind, posture: UnitPosture, activity: UnitActivity) -> Unit {
    Unit::builder(
        UnitId::new("unit-1").unwrap(),
        player("player-1"),
        kind,
        "One",
        HexCoord::new(0, 0),
        MovementUnits::ZERO,
    )
    .with_hit_points(Some(1))
    .with_posture(posture)
    .with_activity(activity)
    .with_queued_path(Some(
        QueuedMovePath::try_new(
            HexCoord::new(1, 0),
            vec![
                MovementStep::new(
                    HexCoord::new(0, 0),
                    MovementUnits::ZERO,
                    MovementUnits::ZERO,
                ),
                MovementStep::new(
                    HexCoord::new(1, 0),
                    MovementUnits::new(2),
                    MovementUnits::new(2),
                ),
            ],
        )
        .unwrap(),
    ))
    .build()
    .unwrap()
}

fn query_options(unit: &Unit, submitted: bool) -> ClientQueryResultDto {
    let mut fixture = fixture(if submitted {
        vec![player("player-1")]
    } else {
        Vec::new()
    });
    fixture.state = GameState::builder(
        fixture.state.revision(),
        fixture.state.turn(),
        fixture.state.bounds(),
        fixture.state.occupancy_policy(),
        [unit.clone()],
    )
    .with_match_lifecycle(fixture.state.match_lifecycle().clone())
    .with_interaction(if unit.posture() == UnitPosture::Active {
        InteractionState::default().after_skip(unit)
    } else {
        InteractionState::default()
    })
    .try_build()
    .unwrap();
    let before = fixture.state.clone();
    let mut local = LocalRuntime::default();
    local
        .open(OpenSession::from_state(
            map(2),
            RulesetDefinition::standard().clone(),
            fixture.state.clone(),
            player("player-1"),
        ))
        .unwrap();
    let query = ClientQueryDto::UnitActionOptions {
        expected_revision: 7,
        unit_id: "unit-1".to_owned(),
    };
    let local_result = local_query(&mut local, query.clone());
    let server_result =
        query_player_dto(fixture.world.clone(), request(&fixture, "player-1", query)).unwrap();
    assert_eq!(server_result, local_result);
    assert_eq!(fixture.state, before);
    let ServerPlayerQueryOutcomeDto::Success { result } = server_result else {
        panic!("owned options")
    };
    *result
}

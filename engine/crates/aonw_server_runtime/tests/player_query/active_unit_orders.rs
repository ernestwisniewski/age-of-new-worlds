use super::*;
use aonw_contracts::client::{
    ActiveUnitOrderKindDto, ClientCommandRejectionCodeDto, ClientQueryResultDto,
    UnitOrderCancelCommandDto,
};
use aonw_domain::{
    GameState, HexCoord, InteractionState, MovementStep, MovementUnits, QueuedMovePath, Unit,
    UnitActivity, UnitId, UnitKind, UnitPosture, WorkerJob,
};

#[test]
#[allow(
    clippy::too_many_lines,
    reason = "local/online parity across one explicit mode matrix"
)]
fn exclusive_order_and_parallel_movement_facts_match_local_and_online_queries() {
    for submitted in [false, true] {
        for (kind, posture, activity, expected) in [
            (
                UnitKind::Warrior,
                UnitPosture::Fortified,
                UnitActivity::default(),
                Some((
                    ActiveUnitOrderKindDto::Healing,
                    UnitOrderCancelCommandDto::UnitCancel,
                )),
            ),
            (
                UnitKind::Worker,
                UnitPosture::AutoWorking,
                UnitActivity::default(),
                Some((
                    ActiveUnitOrderKindDto::AutoWork,
                    UnitOrderCancelCommandDto::UnitCancel,
                )),
            ),
            (
                UnitKind::Scout,
                UnitPosture::AutoExploring,
                UnitActivity::default(),
                Some((
                    ActiveUnitOrderKindDto::AutoExplore,
                    UnitOrderCancelCommandDto::UnitCancel,
                )),
            ),
            (
                UnitKind::Warrior,
                UnitPosture::Active,
                UnitActivity::new(
                    Some(WorkerJob::RoadConstruction {
                        target: HexCoord::new(0, 0),
                        remaining_turns: 2,
                        total_turns: 3,
                    }),
                    None,
                    Some(HexCoord::new(0, 0)),
                    None,
                ),
                Some((
                    ActiveUnitOrderKindDto::WorkerJob,
                    UnitOrderCancelCommandDto::WorkerJobCancel,
                )),
            ),
            (
                UnitKind::Warrior,
                UnitPosture::Active,
                UnitActivity::new(None, None, Some(HexCoord::new(0, 0)), None),
                Some((
                    ActiveUnitOrderKindDto::WorkerAssignment,
                    UnitOrderCancelCommandDto::WorkerAssignmentCancel,
                )),
            ),
            (
                UnitKind::Warrior,
                UnitPosture::Active,
                UnitActivity::default(),
                None,
            ),
        ] {
            let mut fixture = fixture(if submitted {
                vec![player("player-1")]
            } else {
                Vec::new()
            });
            let unit = Unit::builder(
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
            .unwrap();
            fixture.state = GameState::builder(
                fixture.state.revision(),
                fixture.state.turn(),
                fixture.state.bounds(),
                fixture.state.occupancy_policy(),
                [unit.clone()],
            )
            .with_match_lifecycle(fixture.state.match_lifecycle().clone())
            .with_interaction(if posture == UnitPosture::Active {
                InteractionState::default().after_skip(&unit)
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
                query_player_dto(fixture.world.clone(), request(&fixture, "player-1", query))
                    .unwrap();
            assert_eq!(server_result, local_result);
            assert_eq!(fixture.state, before);
            let ServerPlayerQueryOutcomeDto::Success { result } = server_result else {
                panic!("owned options")
            };
            let ClientQueryResultDto::UnitActionOptions {
                can_heal,
                active_order,
                queued_move,
                is_turn_skipped,
                has_cancelable_order,
                ..
            } = *result
            else {
                panic!("action options")
            };
            assert!(has_cancelable_order);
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
            assert_eq!(
                active_order
                    .as_ref()
                    .map(|order| (order.kind, order.cancel_command)),
                expected
            );
            if let Some(order) = active_order {
                assert_eq!(
                    order.cancellation_rejection_code,
                    submitted.then_some(ClientCommandRejectionCodeDto::TurnPlayerNotActive)
                );
            }
        }
    }
}

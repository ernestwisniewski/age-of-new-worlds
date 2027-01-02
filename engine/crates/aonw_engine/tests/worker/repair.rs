use super::*;
use aonw_domain::BypassStopReason;

fn damaged(state: GameState, target: HexCoord) -> GameState {
    let mut infrastructure = state.infrastructure().clone();
    infrastructure
        .set_road_condition(target, TransportCondition::Pillaged)
        .unwrap();
    let revision = state.revision();
    let units = state.units().to_vec();
    let interaction = state.interaction().clone();
    let fog = state.fog_of_war().clone();
    let diplomacy = state.diplomacy().clone();
    state
        .into_after_worker(revision, units, infrastructure, interaction, fog, diplomacy)
        .unwrap()
}

fn offers(
    state: &GameState,
    context: EngineContext<'_>,
    id: &aonw_domain::UnitId,
) -> Vec<aonw_engine::RoadRepairPlan> {
    let QueryResult::WorkerOptions(options) = GameEngine::query(
        state,
        context,
        GameQuery::WorkerOptions(WorkerOptionsQuery::new(state.revision().get(), id)),
    )
    .unwrap() else {
        panic!("worker options")
    };
    options.repair_plans().to_vec()
}

#[test]
fn repair_timing_and_evidence_match_in_place_and_after_travel_in_both_modes() {
    let map = map(5, 1);
    let owner = player("one");
    let context = EngineContext::canonical(&owner, &map, RulesetDefinition::standard());
    let id = unit_id("road");
    for mode in [GameMode::HotSeat, GameMode::Multiplayer] {
        for start in [0, 1, 2] {
            let crew = worker("road", &owner, at(start), 2);
            let initial = damaged(world(&map, mode, vec![crew], &[1, 2, 3]), at(2));
            let digest = GameEngine::state_digest(&initial);
            let plans = offers(&initial, context, &id);
            assert_eq!(GameEngine::state_digest(&initial), digest);
            assert_eq!(plans.len(), 1);
            let plan = &plans[0];
            assert_eq!(
                plan.path.as_ref(),
                (start..=2).map(at).collect::<Vec<_>>().as_slice()
            );
            assert_eq!(plan.turns, u32::try_from(2 - start).unwrap());
            assert_eq!((plan.cities, plan.units), (2, 0));
            let order = PlayerCommand::BuildRoad(BuildRoadCommand::repair(9, &id, at(2)));
            let result = GameEngine::apply_player_owned(initial, context, order).unwrap();
            assert!(result.is_accepted(), "{:?}", result.rejection());
            assert_eq!(
                matches!(result.evidence(), Some(ExecutionEvidence::UnitMovement(_))),
                start != 2
            );
            let mut state = result.into_parts().state;
            assert_eq!(
                state.unit(&id).unwrap().movement_units(),
                MovementUnits::ZERO
            );
            for turn in 1..=plan.turns {
                assert!(
                    !state
                        .transport_network()
                        .at(at(2))
                        .unwrap()
                        .is_operational()
                );
                let job = state.unit(&id).unwrap().activity().worker_job().unwrap();
                assert_eq!(job.remaining_turns(), plan.turns - turn + 1);
                assert_eq!(job.total_turns(), plan.turns);
                let cmd = TurnCommand::new(state.revision().get(), &owner);
                let command = match mode {
                    GameMode::HotSeat => PlayerCommand::EndTurn(cmd),
                    GameMode::Multiplayer => PlayerCommand::SubmitTurn(cmd),
                };
                let result = GameEngine::apply_player_owned(state, context, command).unwrap();
                assert!(result.is_accepted());
                let Some(ExecutionEvidence::TurnKernel(execution)) = result.evidence() else {
                    panic!("no turn kernel")
                };
                assert_eq!(
                    execution.movement_executions().len(),
                    usize::from(turn < plan.turns)
                );
                assert!(execution.invalidated_order_unit_ids().is_empty());
                state = result.into_parts().state;
            }
            let crew = state.unit(&id).unwrap();
            assert_eq!(crew.position(), at(2));
            assert_eq!(crew.worker_build_charges(), 2);
            assert!(crew.activity().worker_job().is_none());
            assert!(crew.repair_stop().is_none());
            assert!(
                state
                    .transport_network()
                    .at(at(2))
                    .unwrap()
                    .is_operational()
            );
            assert_eq!(crew.road_action_spent(), start == 2);
        }
    }
}

#[test]
fn refuse_stale_duplicate_and_cancelled_repairs_without_refunding_travel() {
    let map = map(5, 1);
    let actor = player("one");
    let id = unit_id("road");
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let crew = worker("road", &actor, at(0), 2);
    let second = worker("other", &actor, at(4), 2);
    let state = damaged(
        world(&map, GameMode::Multiplayer, vec![crew, second], &[1, 2, 3]),
        at(2),
    );
    let order = |state, rev, id, hex| {
        let cmd = PlayerCommand::BuildRoad(BuildRoadCommand::repair(rev, id, hex));
        GameEngine::apply_player_owned(state, context, cmd).unwrap()
    };
    for (rev, hex, expected) in [
        (8, at(2), CommandRejectionCode::StaleRevision),
        (9, at(1), CommandRejectionCode::WorkerRoadUnavailable),
    ] {
        let result = order(state.clone(), rev, &id, hex);
        assert_eq!(result.rejection().unwrap().code(), expected);
        assert_eq!(result.state(), &state);
    }
    let started = order(state, 9, &id, at(2)).into_parts().state;
    let other = unit_id("other");
    assert!(offers(&started, context, &other).is_empty());
    assert!(offers(&started, context, &id).is_empty());
    assert_eq!(
        order(started.clone(), 10, &other, at(2))
            .rejection()
            .unwrap()
            .code(),
        CommandRejectionCode::WorkerRoadUnavailable
    );
    let cancel = PlayerCommand::CancelWorkerJob(CancelWorkerJobCommand::new(10, &id));
    let result = GameEngine::apply_player_owned(started, context, cancel).unwrap();
    assert!(result.is_accepted());
    let crew = result.state().unit(&id).unwrap();
    assert_eq!(crew.position(), at(1));
    assert!(!crew.movement_units().is_positive());
    assert!(crew.activity().worker_job().is_none());
    assert!(crew.repair_stop().is_none());
    assert!(
        !result
            .state()
            .transport_network()
            .at(at(2))
            .unwrap()
            .is_operational()
    );
}

#[test]
fn new_threat_interrupts_a_repair_even_when_the_crew_already_arrived() {
    let map = map(5, 2);
    let owner = player("one");
    let rival = player("two");
    let id = unit_id("road");
    for start in [1, 2] {
        let crew =
            worker("road", &owner, at(start), 2).after_worker_job_started(WorkerJob::RoadRepair {
                target: at(start),
                path: (start..=2).map(at).collect(),
                remaining_turns: u32::try_from(3 - start).unwrap(),
                total_turns: 2,
            });
        let enemy = Unit::builder(
            unit_id("enemy"),
            rival.clone(),
            UnitKind::Warrior,
            "enemy",
            HexCoord::new(2, 1),
            MovementUnits::ZERO,
        )
        .build()
        .unwrap();
        let mut state = damaged(
            world(&map, GameMode::Multiplayer, vec![crew, enemy], &[2]),
            at(2),
        );
        for player in [&owner, &rival] {
            let submit =
                PlayerCommand::SubmitTurn(TurnCommand::new(state.revision().get(), player));
            let result = GameEngine::apply_player_owned(
                state,
                EngineContext::canonical(player, &map, RulesetDefinition::standard()),
                submit,
            )
            .unwrap();
            assert!(result.is_accepted());
            state = result.into_parts().state;
        }
        let crew = state.unit(&id).unwrap();
        assert_eq!(crew.position(), at(start));
        assert!(crew.movement_units().is_positive());
        assert!(crew.activity().worker_job().is_none());
        assert!(crew.bypass_stop().is_none());
        let stop = crew.repair_stop().unwrap();
        assert_eq!(
            (stop.reason, stop.endpoint),
            (BypassStopReason::EnemyRange, at(2))
        );
        assert!(
            !state
                .transport_network()
                .at(at(2))
                .unwrap()
                .is_operational()
        );
    }
}

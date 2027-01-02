use super::*;
use aonw_domain::{
    BypassStopReason, FieldImprovement, FieldImprovementKind as Kind, FogOfWarState,
    InfrastructureState, PlayerFogState, UnitId,
};
use aonw_engine::{PlanImprovementRepairCommand, UnitActionCommand, WorkerOptions};

fn world_with_damage(map: &MapDefinition, mode: GameMode, units: Vec<Unit>) -> GameState {
    let state = world(map, mode, units, &[2]);
    let mine = FieldImprovement::new(at(2), Kind::Mine, Some(destination())).with_pillaged(true);
    let mut sites =
        InfrastructureState::try_new([mine], state.transport_network().clone()).unwrap();
    sites
        .set_road_condition(at(2), TransportCondition::Pillaged)
        .unwrap();
    changed(&state, sites, state.fog_of_war().clone())
}

fn changed(state: &GameState, sites: InfrastructureState, fog: FogOfWarState) -> GameState {
    state
        .clone()
        .into_after_worker(
            state.revision(),
            state.units().to_vec(),
            sites,
            state.interaction().clone(),
            fog,
            state.diplomacy().clone(),
        )
        .unwrap()
}

fn options(state: &GameState, context: EngineContext<'_>, id: &UnitId) -> WorkerOptions {
    let query = WorkerOptionsQuery::new(state.revision().get(), id);
    let QueryResult::WorkerOptions(options) =
        GameEngine::query(state, context, GameQuery::WorkerOptions(query)).unwrap()
    else {
        panic!("worker options")
    };
    options
}

fn order(revision: u64, id: &UnitId) -> PlayerCommand<'_> {
    PlayerCommand::PlanImprovementRepair(PlanImprovementRepairCommand::new(revision, id, at(2)))
}

#[test]
fn restores_only_the_mine_on_the_promised_tick_in_both_turn_modes() {
    let map = map(5, 1);
    let owner = player("one");
    let context = EngineContext::canonical(&owner, &map, RulesetDefinition::standard());
    let id = unit_id("crew");
    for mode in [GameMode::HotSeat, GameMode::Multiplayer] {
        for start in [0, 1, 2] {
            let crew = worker("crew", &owner, at(start), 1);
            let initial = world_with_damage(&map, mode, vec![crew]);
            let digest = GameEngine::state_digest(&initial);
            let offers = options(&initial, context, &id);
            assert_eq!(GameEngine::state_digest(&initial), digest);
            assert_eq!(offers.repair_plans().len(), 1);
            let [plan] = offers.improvement_repair_plans() else {
                panic!("one mine")
            };
            assert_eq!(plan.path.as_ref(), (start..=2).map(at).collect::<Vec<_>>());
            assert_eq!(plan.turns, u32::try_from(2 - start).unwrap());
            assert_eq!(plan.impact.kind, Kind::Mine);
            assert!(!plan.shortage);
            let result =
                GameEngine::apply_player_owned(initial.clone(), context, order(9, &id)).unwrap();
            assert!(result.is_accepted(), "{:?}", result.rejection());
            assert_eq!(
                matches!(result.evidence(), Some(ExecutionEvidence::UnitMovement(_))),
                start != 2
            );
            if start == 2 {
                let direct = PlayerCommand::RepairImprovement(UnitActionCommand::new(9, &id));
                let immediate = GameEngine::apply_player_owned(initial, context, direct).unwrap();
                assert_eq!(result.state(), immediate.state());
            }
            let mut state = result.into_parts().state;
            assert_eq!(
                state.unit(&id).unwrap().movement_units(),
                MovementUnits::ZERO
            );
            for remaining in (1..=plan.turns).rev() {
                let crew = state.unit(&id).unwrap();
                let Some(WorkerJob::ImprovementRepair {
                    improvement,
                    target,
                    path,
                    total_turns,
                    remaining_turns,
                }) = crew.activity().worker_job()
                else {
                    panic!("repair")
                };
                assert_eq!((*target, *improvement), (crew.position(), Kind::Mine));
                assert_eq!(path.last(), Some(&at(2)));
                assert_eq!((*total_turns, *remaining_turns), (plan.turns, remaining));
                assert!(state.field_improvements()[0].is_pillaged());
                let turn = TurnCommand::new(state.revision().get(), &owner);
                let command = match mode {
                    GameMode::HotSeat => PlayerCommand::EndTurn(turn),
                    GameMode::Multiplayer => PlayerCommand::SubmitTurn(turn),
                };
                let result = GameEngine::apply_player_owned(state, context, command).unwrap();
                assert!(result.is_accepted());
                let Some(ExecutionEvidence::TurnKernel(execution)) = result.evidence() else {
                    panic!("no turn kernel")
                };
                assert_eq!(
                    execution.movement_executions().len(),
                    usize::from(remaining > 1)
                );
                assert!(execution.invalidated_order_unit_ids().is_empty());
                state = result.into_parts().state;
            }
            let crew = state.unit(&id).unwrap();
            assert_eq!(crew.position(), at(2));
            assert_eq!(crew.worker_build_charges(), 1);
            assert!(crew.activity().worker_job().is_none());
            assert!(crew.improvement_repair_stop().is_none());
            assert_eq!(crew.road_action_spent(), start == 2);
            assert!(state.field_improvements()[0].is_operational());
            assert!(
                !state
                    .transport_network()
                    .at(at(2))
                    .unwrap()
                    .is_operational()
            );
        }
    }
}

#[test]
fn reservations_cover_both_layers_until_cancelled_without_refunding_travel() {
    let map = map(5, 1);
    let owner = player("one");
    let context = EngineContext::canonical(&owner, &map, RulesetDefinition::standard());
    let id = unit_id("crew");
    let second = unit_id("other");
    let state = world_with_damage(
        &map,
        GameMode::Multiplayer,
        vec![
            worker("crew", &owner, at(0), 2),
            worker("other", &owner, at(4), 2),
        ],
    );
    let road = |rev, id| PlayerCommand::BuildRoad(BuildRoadCommand::repair(rev, id, at(2)));
    let outdated = GameEngine::apply_player_owned(state.clone(), context, order(8, &id)).unwrap();
    assert_eq!(
        outdated.rejection().unwrap().code(),
        CommandRejectionCode::StaleRevision
    );
    for command in [order(9, &id), road(9, &id)] {
        let started = GameEngine::apply_player_owned(state.clone(), context, command).unwrap();
        assert!(started.is_accepted());
        let offers = options(started.state(), context, &second);
        assert!(offers.improvement_repair_plans().is_empty());
        assert!(offers.repair_plans().is_empty());
        for command in [order(10, &second), road(10, &second)] {
            let duplicate =
                GameEngine::apply_player_owned(started.state().clone(), context, command).unwrap();
            assert!(!duplicate.is_accepted());
            assert_eq!(duplicate.state(), started.state());
        }
        let cancel = PlayerCommand::CancelWorkerJob(CancelWorkerJobCommand::new(10, &id));
        let cancelled =
            GameEngine::apply_player_owned(started.into_parts().state, context, cancel).unwrap();
        assert!(cancelled.is_accepted());
        let crew = cancelled.state().unit(&id).unwrap();
        assert_eq!(crew.position(), at(1));
        assert_eq!(crew.movement_units(), MovementUnits::ZERO);
        assert!(crew.activity().worker_job().is_none());
        assert!(crew.improvement_repair_stop().is_none());
        let offers = options(cancelled.state(), context, &second);
        assert_eq!(offers.improvement_repair_plans().len(), 1);
        assert_eq!(offers.repair_plans().len(), 1);
    }
}

#[test]
fn hidden_or_foreign_targets_are_not_offered_or_accepted() {
    use super::super::support::{infrastructure, state};
    let map = map(5, 1);
    let owner = player("one");
    let context = EngineContext::canonical(&owner, &map, RulesetDefinition::standard());
    let id = unit_id("crew");
    let worker = worker("crew", &owner, at(0), 1);
    let base = world_with_damage(&map, GameMode::HotSeat, vec![worker.clone()]);
    let hidden = |visible| {
        let fog =
            FogOfWarState::try_new([PlayerFogState::new(owner.clone(), [at(1), at(2)], visible)])
                .unwrap();
        changed(&base, base.infrastructure().clone(), fog)
    };
    let foreign = state(
        &map,
        vec![worker],
        vec![
            city("west", &owner, at(0), []),
            city("east", &player("two"), at(4), [at(2)]),
        ],
        infrastructure([
            FieldImprovement::new(at(2), Kind::Mine, Some(destination())).with_pillaged(true),
        ]),
        aonw_domain::InteractionState::default(),
        &[],
    );
    for world in [foreign, hidden([at(0), at(1)]), hidden([at(0), at(2)])] {
        assert!(
            options(&world, context, &id)
                .improvement_repair_plans()
                .is_empty()
        );
        let result = GameEngine::apply_player_owned(world.clone(), context, order(9, &id)).unwrap();
        assert_eq!(
            result.rejection().unwrap().code(),
            CommandRejectionCode::WorkerImprovementUnavailable
        );
        assert_eq!(result.state(), &world);
    }
}

#[test]
fn discovery_interrupts_the_approach_without_revealing_hidden_enemies_in_the_preview() {
    let map = map(5, 2);
    let owner = player("one");
    let context = EngineContext::canonical(&owner, &map, RulesetDefinition::standard());
    let id = unit_id("crew");
    let rival = player("two");
    let enemy = Unit::builder(
        unit_id("enemy"),
        rival.clone(),
        UnitKind::Warrior,
        "enemy",
        HexCoord::new(1, 1),
        MovementUnits::ZERO,
    )
    .build()
    .unwrap();
    let crew = worker("crew", &owner, at(0), 1);
    let base = world_with_damage(&map, GameMode::Multiplayer, vec![crew, enemy]);
    assert!(
        options(&base, context, &id)
            .improvement_repair_plans()
            .is_empty()
    );
    let fog = FogOfWarState::try_new([
        PlayerFogState::new(owner.clone(), [], (0..5).map(at)),
        PlayerFogState::new(rival, [], [HexCoord::new(1, 1)]),
    ])
    .unwrap();
    let hidden = changed(&base, base.infrastructure().clone(), fog);
    assert_eq!(
        options(&hidden, context, &id)
            .improvement_repair_plans()
            .len(),
        1
    );
    let result = GameEngine::apply_player_owned(hidden, context, order(9, &id)).unwrap();
    assert!(result.is_accepted());
    let crew = result.state().unit(&id).unwrap();
    assert_eq!(crew.position(), at(1));
    assert!(crew.activity().worker_job().is_none());
    assert!(crew.repair_stop().is_none());
    let stop = crew.improvement_repair_stop().unwrap();
    assert_eq!(
        (stop.reason, stop.endpoint),
        (BypassStopReason::EnemyRange, at(2))
    );
    assert!(result.state().field_improvements()[0].is_pillaged());
}

#[test]
fn settlement_rechecks_the_kind_and_owner_even_after_arrival() {
    let map = map(5, 1);
    let owner = player("one");
    let context = EngineContext::canonical(&owner, &map, RulesetDefinition::standard());
    let id = unit_id("crew");
    let crew = worker("crew", &owner, at(1), 1);
    let state = world_with_damage(&map, GameMode::HotSeat, vec![crew]);
    let arrived = GameEngine::apply_player_owned(state, context, order(9, &id)).unwrap();
    let state = arrived.state();
    assert_eq!(state.unit(&id).unwrap().position(), at(2));
    for (kind, builder, damaged) in [
        (Kind::Farm, Some(destination()), true),
        (Kind::Mine, None, true),
        (Kind::Mine, Some(destination()), false),
    ] {
        let field = FieldImprovement::new(at(2), kind, builder).with_pillaged(damaged);
        let sites =
            InfrastructureState::try_new([field.clone()], state.transport_network().clone())
                .unwrap();
        let world = changed(state, sites, state.fog_of_war().clone());
        let end = PlayerCommand::EndTurn(TurnCommand::new(10, &owner));
        let turn = GameEngine::apply_player_owned(world, context, end).unwrap();
        assert!(turn.is_accepted());
        let crew = turn.state().unit(&id).unwrap();
        assert!(crew.movement_units().is_positive());
        assert!(crew.activity().worker_job().is_none());
        assert_eq!(
            crew.improvement_repair_stop().map(|stop| stop.reason),
            damaged.then_some(BypassStopReason::RouteUnavailable)
        );
        assert_eq!(turn.state().field_improvements(), &[field]);
    }
}

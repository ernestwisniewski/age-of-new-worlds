use std::collections::BTreeMap;

use super::support::{city, map, player, unit_id, worker};
use aonw_content::{MapDefinition, RulesetDefinition};
use aonw_domain::{
    CityId, DiplomacyState, DiplomaticRelation, DiplomaticRelationStatus, GameMode, GameState,
    HexCoord, MatchIdentity, MatchLifecycle, MatchRules, MovementUnits, Participant, PlayerCountry,
    PlayerId, PlayerKind, PlayerPair, PlayerTurnState, StateRevision, TransportCondition,
    TransportNetwork, TransportSegment, TurnLifecycle, Unit, UnitKind, UnitOccupancyPolicy,
    WorkerJob,
};
use aonw_engine::{
    BuildRoadCommand, CancelWorkerJobCommand, CommandRejectionCode, EngineContext,
    ExecutionEvidence, GameEngine, GameQuery, PlayerCommand, QueryResult, TurnCommand,
    WorkerOptionsQuery,
};

const fn at(col: i32) -> HexCoord {
    HexCoord::new(col, 0)
}

fn destination() -> CityId {
    CityId::new("east").expect("city")
}

fn world(map: &MapDefinition, mode: GameMode, units: Vec<Unit>, roads: &[i32]) -> GameState {
    let owner = player("one");
    let rival = player("two");
    let players = if units.len() == 1 {
        vec![owner.clone()]
    } else {
        vec![owner.clone(), rival.clone()]
    };
    let participants = players.iter().map(|id| {
        Participant::try_new(
            id.clone(),
            id.as_str(),
            0xff00_0000,
            PlayerCountry::Poland,
            PlayerKind::Human,
            None,
        )
        .expect("participant")
    });
    let identity =
        MatchIdentity::try_new(MatchRules::default(), participants, mode).expect("identity");
    let turn = TurnLifecycle::try_new(
        &identity,
        players
            .iter()
            .cloned()
            .map(|p| (p, PlayerTurnState::Active))
            .collect(),
        players.iter().cloned(),
        [],
        BTreeMap::new(),
        [],
        [],
        None,
    )
    .expect("turn");
    let diplomacy = if players.len() == 2 {
        let pair = PlayerPair::new(owner.clone(), rival).unwrap();
        let war = DiplomaticRelation::try_new(
            pair.clone(),
            DiplomaticRelationStatus::War,
            0,
            None,
            None,
            None,
        )
        .unwrap();
        DiplomacyState::try_new(&identity, [pair], [war], [], [], [], []).unwrap()
    } else {
        DiplomacyState::default()
    };
    let roads = TransportNetwork::try_new(roads.iter().map(|&col| {
        TransportSegment::road(
            at(col),
            TransportCondition::Operational,
            owner.clone(),
            None,
        )
    }))
    .expect("roads");
    GameState::builder(
        StateRevision::new(9),
        4,
        map.bounds(),
        UnitOccupancyPolicy::Exclusive,
        units,
    )
    .with_cities([
        city("west", &owner, at(0), []),
        city("east", &owner, at(4), []),
    ])
    .with_match_lifecycle(MatchLifecycle::new(identity, turn))
    .with_diplomacy(diplomacy)
    .with_transport_network(roads)
    .try_build()
    .expect("world")
}

fn order(state: GameState, context: EngineContext<'_>) -> (GameState, u32) {
    let id = unit_id("road");
    let QueryResult::WorkerOptions(options) = GameEngine::query(
        &state,
        context,
        GameQuery::WorkerOptions(WorkerOptionsQuery::new(9, &id)),
    )
    .expect("worker options") else {
        panic!("worker options")
    };
    let plans = options.road_plans();
    assert_eq!(plans.len(), 1);
    let plan = &plans[0];
    assert_eq!(plan.destination, destination());
    assert_eq!((plan.gold, plan.supply), (2, 2));
    let before = state.unit(&id).unwrap().position();
    let command = PlayerCommand::BuildRoad(BuildRoadCommand::to_city(9, &id, &plan.destination));
    let applied = GameEngine::apply_player_owned(state, context, command).expect("start");
    assert!(applied.is_accepted(), "{:?}", applied.rejection());
    let current = applied.state().unit(&id).unwrap();
    let Some(WorkerJob::RoadPlan { path, target, .. }) = current.activity().worker_job() else {
        panic!("plan")
    };
    assert_eq!(*target, current.position());
    assert_eq!(path[0], *target);
    if before == *target {
        assert!(applied.evidence().is_none());
    } else {
        let Some(ExecutionEvidence::UnitMovement(movement)) = applied.evidence() else {
            panic!("worker move")
        };
        assert_eq!(movement.from(), before);
        assert_eq!(movement.steps().len(), 1);
        assert_eq!(movement.steps()[0].coordinate(), *target);
    }
    (applied.into_parts().state, plan.turns)
}

#[test]
fn approved_road_timing_and_movement_are_exact_across_turn_modes() {
    let map = map(5, 1);
    let owner = player("one");
    let context = EngineContext::canonical(&owner, &map, RulesetDefinition::standard());
    let id = unit_id("road");
    for mode in [GameMode::HotSeat, GameMode::Multiplayer] {
        for (start, existing, expected_stop) in [
            (0, vec![], 3),
            (1, vec![], 3),
            (0, vec![1, 3], 2),
            (1, vec![1, 2], 3),
        ] {
            let unit = worker("road", &owner, at(start), 2);
            let world = world(&map, mode, vec![unit], &existing);
            let (mut current, eta) = order(world, context);
            assert!((1..=15).contains(&eta));
            for turn in 1..=eta {
                let cmd = TurnCommand::new(current.revision().get(), &owner);
                let before = current.unit(&id).unwrap().position();
                let result = GameEngine::apply_player_owned(
                    current,
                    context,
                    match mode {
                        GameMode::HotSeat => PlayerCommand::EndTurn(cmd),
                        GameMode::Multiplayer => PlayerCommand::SubmitTurn(cmd),
                    },
                )
                .expect("advance");
                assert!(result.is_accepted(), "{:?}", result.rejection());
                let Some(ExecutionEvidence::TurnKernel(execution)) = result.evidence() else {
                    panic!("turn")
                };
                let unit = result.state().unit(&id).unwrap();
                assert_eq!(
                    execution.movement_executions().len(),
                    usize::from(before != unit.position())
                );
                assert!(execution.invalidated_order_unit_ids().is_empty());
                assert_eq!(unit.activity().worker_job().is_some(), turn < eta);
                assert_eq!(unit.worker_build_charges(), 2);
                current = result.into_parts().state;
            }
            assert_eq!(current.transport_network().segments().len(), 3);
            assert_eq!(current.unit(&id).unwrap().position(), at(expected_stop));
            assert!(current.unit(&id).unwrap().movement_units().is_positive());
        }
    }
}

#[test]
fn stale_and_unknown_destinations_do_not_mutate_and_cancellation_stops_the_order() {
    let map = map(5, 1);
    let actor = player("one");
    let id = unit_id("road");
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let world = world(
        &map,
        GameMode::HotSeat,
        vec![worker("road", &actor, at(1), 2)],
        &[],
    );
    for (revision, city, error) in [
        (8, destination(), CommandRejectionCode::StaleRevision),
        (
            9,
            CityId::new("missing").unwrap(),
            CommandRejectionCode::WorkerRoadUnavailable,
        ),
    ] {
        let result = GameEngine::apply_player_owned(
            world.clone(),
            context,
            PlayerCommand::BuildRoad(BuildRoadCommand::to_city(revision, &id, &city)),
        )
        .expect("rejection");
        assert_eq!(result.rejection().unwrap().code(), error);
        assert_eq!(result.state().revision(), world.revision());
        assert_eq!(result.state().units(), world.units());
    }
    let (active, _) = order(world, context);
    let cancel = GameEngine::apply_player_owned(
        active,
        context,
        PlayerCommand::CancelWorkerJob(CancelWorkerJobCommand::new(10, &id)),
    )
    .unwrap();
    assert!(cancel.is_accepted());
    let end = GameEngine::apply_player_owned(
        cancel.into_parts().state,
        context,
        PlayerCommand::EndTurn(TurnCommand::new(11, &actor)),
    )
    .unwrap();
    assert!(
        end.state()
            .unit(&id)
            .unwrap()
            .activity()
            .worker_job()
            .is_none()
    );
    assert!(end.state().transport_network().segments().is_empty());
}

#[test]
fn threatening_enemy_interrupts_before_the_last_build_tick_and_restores_control() {
    let map = map(5, 2);
    let owner = player("one");
    let rival = player("two");
    let id = unit_id("road");
    let unit = worker("road", &owner, at(1), 2).after_worker_job_started(WorkerJob::RoadPlan {
        report_stop: false,
        target: at(1),
        destination: destination(),
        bypass: None,
        path: Box::new([at(1), at(2), at(3)]),
        remaining_turns: 1,
        total_turns: 2,
    });
    let enemy = Unit::builder(
        unit_id("enemy"),
        rival.clone(),
        UnitKind::Warrior,
        "Enemy",
        HexCoord::new(1, 1),
        MovementUnits::ZERO,
    )
    .build()
    .unwrap();
    let world = world(&map, GameMode::Multiplayer, vec![unit, enemy], &[]);
    let submit = |state: GameState, player: &PlayerId| {
        let turn = TurnCommand::new(state.revision().get(), player);
        GameEngine::apply_player_owned(
            state,
            EngineContext::canonical(player, &map, RulesetDefinition::standard()),
            PlayerCommand::SubmitTurn(turn),
        )
        .unwrap()
    };
    let first = submit(world, &owner);
    assert!(first.is_accepted());
    let second = submit(first.into_parts().state, &rival);
    assert!(second.is_accepted());
    let Some(ExecutionEvidence::TurnKernel(execution)) = second.evidence() else {
        panic!("turn")
    };
    assert_eq!(
        execution.invalidated_order_unit_ids(),
        std::slice::from_ref(&id)
    );
    assert!(execution.movement_executions().is_empty());
    let current = second.state().unit(&id).unwrap();
    assert_eq!(current.position(), at(1));
    assert!(current.activity().worker_job().is_none());
    assert!(current.movement_units().is_positive());
    assert!(second.state().transport_network().segments().is_empty());
}

#[test]
fn newly_revealed_enemy_stops_work_at_once_without_refunding_the_approach() {
    use aonw_domain::{FogOfWarState, FogVisibility, PlayerFogState};
    let map = map(5, 2);
    let owner = player("one");
    let rival = player("two");
    let id = unit_id("road");
    let position = HexCoord::new(1, 1);
    let enemy = Unit::builder(
        unit_id("enemy"),
        rival.clone(),
        UnitKind::Warrior,
        "Enemy",
        position,
        MovementUnits::ZERO,
    )
    .build()
    .unwrap();
    let mut world = world(
        &map,
        GameMode::Multiplayer,
        vec![worker("road", &owner, at(0), 2), enemy],
        &[],
    );
    let fog = FogOfWarState::try_new([
        PlayerFogState::new(owner.clone(), [], (0..5).map(at)),
        PlayerFogState::new(rival, [], [position]),
    ])
    .unwrap();
    world = world
        .clone()
        .into_after_worker(
            world.revision(),
            world.units().to_vec(),
            world.infrastructure().clone(),
            world.interaction().clone(),
            fog,
            world.diplomacy().clone(),
        )
        .unwrap();
    let context = EngineContext::canonical(&owner, &map, RulesetDefinition::standard());
    let result = GameEngine::apply_player_owned(
        world,
        context,
        PlayerCommand::BuildRoad(BuildRoadCommand::to_city(9, &id, &destination())),
    )
    .unwrap();
    assert!(result.is_accepted(), "{:?}", result.rejection());
    let current = result.state().unit(&id).unwrap();
    assert_eq!(current.position(), at(1));
    assert_eq!(
        result.state().fog_of_war().visibility(&owner, position),
        FogVisibility::Visible
    );
    assert!(current.activity().worker_job().is_none());
    assert_eq!(current.movement_units(), MovementUnits::new(8));
    assert!(matches!(
        result.evidence(),
        Some(ExecutionEvidence::UnitMovement(_))
    ));
}

#[path = "repair.rs"]
mod repair;

#[path = "improvement_repair.rs"]
mod improvement_repair;

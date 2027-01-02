use super::*;
use crate::{BuildRoadCommand, GameEngine, PlayerCommand, RoadRepairPlan};
use aonw_domain::{BypassStopReason, WorkerJob};

fn damage(endpoint: HexCoord) -> TransportSegment {
    TransportSegment::road(endpoint, TransportCondition::Pillaged, owner(), None)
}

fn offers(state: &GameState, map: &MapDefinition) -> Vec<RoadRepairPlan> {
    let actor = owner();
    let context = EngineContext::canonical(&actor, map, RulesetDefinition::standard());
    let unit = state.unit(&UnitId::new("worker").unwrap()).unwrap();
    crate::worker::repair::plans(state, context, unit)
        .unwrap()
        .roads
}

#[test]
fn repair_routes_avoid_fog_and_occupied_tiles_and_never_respond_to_hidden_enemies() {
    let map = map(&[]);
    let gap = HexCoord::new(3, 0);
    let alternative = HexCoord::new(2, 2);
    let visible = [WEST, LINK, GAP, END, EAST, alternative];
    let example = |visible: &[HexCoord], unit: Option<Unit>| {
        at_war(world(&map, [worker(WEST, 1)].into_iter().chain(unit)))
            .with_transport_network(TransportNetwork::try_new([damage(END)]).unwrap())
            .with_fog_of_war(fog(visible, &[gap]))
            .try_build()
            .unwrap()
    };
    let clear = offers(&example(&visible, None), &map);
    assert_eq!(clear.len(), 1);
    assert_eq!(clear, offers(&example(&visible, Some(visitor(gap))), &map));
    assert!(offers(&example(&[WEST, LINK, EAST], None), &map).is_empty());
    assert!(offers(&example(&[WEST, LINK, END, EAST], None), &map).is_empty());
    let occupied = Unit::builder(
        UnitId::new("ally").unwrap(),
        owner(),
        UnitKind::Warrior,
        "Ally",
        GAP,
        MovementUnits::ZERO,
    )
    .build()
    .unwrap();
    let detour = offers(&example(&visible, Some(occupied)), &map);
    assert_eq!(detour.len(), 1);
    assert!(detour[0].path.contains(&alternative));
    assert!(!detour[0].path.contains(&GAP));
    let blocked = example(
        &[WEST, LINK, GAP, END, EAST, alternative, gap],
        Some(visitor(gap)),
    );
    assert!(offers(&blocked, &map).is_empty());
}

#[test]
fn repair_stops_when_remaining_sight_is_lost_without_inspecting_hidden_occupants() {
    let map = map(&[]);
    let actor = owner();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let crew = worker(LINK, 0).after_worker_job_started(WorkerJob::RoadRepair {
        target: LINK,
        path: Box::new([LINK, GAP, END]),
        remaining_turns: 3,
        total_turns: 3,
    });
    let notice = |enemy: Option<Unit>| {
        let state = at_war(world(&map, [crew.clone()].into_iter().chain(enemy)))
            .with_transport_network(TransportNetwork::try_new([damage(END)]).unwrap())
            .with_fog_of_war(fog(&[WEST, LINK, END, EAST], &[GAP]))
            .try_build()
            .unwrap();
        assert!(crate::worker::advance_road_plan(&state, context, &crew).is_err());
        let stopped = crate::worker::release_road_worker(&state, &crew, context);
        assert!(stopped.movement_units().is_positive());
        assert_eq!(stopped.position(), LINK);
        assert!(stopped.activity().worker_job().is_none());
        stopped.repair_stop().unwrap()
    };
    let stop = notice(None);
    assert_eq!(stop.reason, BypassStopReason::LostSight);
    assert_eq!(stop.endpoint, END);
    assert_eq!(stop, notice(Some(visitor(GAP))));
}

#[test]
fn repair_reconnects_cities_before_a_nearer_isolated_road_and_never_accepts_foreign_sites() {
    let map = map(&[]);
    let other_site = HexCoord::new(0, 0);
    let foreign = HexCoord::new(4, 0);
    let network = TransportNetwork::try_new([
        TransportSegment::road(LINK, TransportCondition::Operational, owner(), None),
        damage(GAP),
        damage(other_site),
        TransportSegment::road(END, TransportCondition::Operational, owner(), None),
        TransportSegment::road(foreign, TransportCondition::Pillaged, other(), None),
    ])
    .unwrap();
    let state = at_war(world(&map, [worker(WEST, 1)]))
        .with_transport_network(network)
        .try_build()
        .unwrap();
    let plans = offers(&state, &map);
    assert_eq!(plans.len(), 2);
    assert_eq!(plans[0].path.last(), Some(&GAP));
    assert_eq!(plans[0].cities, 2);
    assert_eq!(plans[1].path.last(), Some(&other_site));
    assert!(plans[0].turns > plans[1].turns);
    let actor = owner();
    let id = UnitId::new("worker").unwrap();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    for (target, accepted) in [(foreign, false), (GAP, true)] {
        let command = BuildRoadCommand::repair(state.revision().get(), &id, target);
        let result = GameEngine::apply_player_owned(
            state.clone(),
            context,
            PlayerCommand::BuildRoad(command),
        )
        .unwrap();
        assert_eq!(result.is_accepted(), accepted);
    }
}

#[test]
fn improvement_repair_never_leaks_completion_beyond_lost_sight() {
    use aonw_domain::{FieldImprovement, FieldImprovementKind, InfrastructureState};

    let map = map(&[]);
    let actor = owner();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let crew = worker(LINK, 0).after_worker_job_started(WorkerJob::ImprovementRepair {
        target: LINK,
        improvement: FieldImprovementKind::Farm,
        path: Box::new([LINK, GAP, END]),
        remaining_turns: 3,
        total_turns: 3,
    });
    let notice = |visible: &[HexCoord], damaged| {
        let field = FieldImprovement::new(
            END,
            FieldImprovementKind::Farm,
            Some(CityId::new("b").unwrap()),
        )
        .with_pillaged(damaged);
        let state = at_war(world(&map, [crew.clone()]))
            .with_infrastructure(
                InfrastructureState::try_new([field], TransportNetwork::default()).unwrap(),
            )
            .with_fog_of_war(fog(visible, &[GAP, END]))
            .try_build()
            .unwrap();
        assert!(crate::worker::advance_road_plan(&state, context, &crew).is_err());
        let stopped = crate::worker::release_road_worker(&state, &crew, context);
        assert!(stopped.repair_stop().is_none());
        stopped.improvement_repair_stop().map(|stop| stop.reason)
    };
    for damaged in [true, false] {
        assert_eq!(
            notice(&[WEST, LINK, EAST], damaged),
            Some(BypassStopReason::LostSight)
        );
    }
    assert_eq!(notice(&[WEST, LINK, END, EAST], false), None);
}

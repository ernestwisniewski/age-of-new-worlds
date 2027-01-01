use super::*;
use crate::{
    BuildRoadCommand, BypassReviewReason, CommandRejectionCode, GameEngine, GameQuery,
    PlayerCommand, QueryResult, WorkerOptions, WorkerOptionsQuery,
};
use aonw_domain::WorkerJob;

const LONG: [HexCoord; 4] = [LINK, HexCoord::new(1, 2), BACK, END];
const SHORT: [HexCoord; 3] = [LINK, BACK, END];

fn building(path: &[HexCoord], remaining_turns: u32) -> Unit {
    worker(path[0], 0).after_worker_job_started(WorkerJob::RoadPlan {
        report_stop: false,
        target: path[0],
        destination: CityId::new("a").unwrap(),
        bypass: path.last().copied(),
        path: path.into(),
        remaining_turns,
        total_turns: 3,
    })
}

fn query(state: &GameState, map: &MapDefinition) -> WorkerOptions {
    let actor = owner();
    let context = EngineContext::canonical(&actor, map, RulesetDefinition::standard());
    let id = UnitId::new("worker").unwrap();
    let QueryResult::WorkerOptions(result) = GameEngine::query(
        state,
        context,
        GameQuery::WorkerOptions(WorkerOptionsQuery::new(state.revision().get(), &id)),
    )
    .unwrap() else {
        panic!("expected worker options")
    };
    result
}

#[test]
fn current_route_forecast_uses_only_remaining_work_and_excludes_the_current_order() {
    let map = map(&[]);
    for remaining in [1, 2, 3] {
        let state = spur(&map, building(&SHORT, remaining)).try_build().unwrap();
        let before = state.clone();
        let options = query(&state, &map);
        let review = options.bypass_review().unwrap();
        assert_eq!(review.reason, BypassReviewReason::OnTrack);
        assert_eq!(review.turns, remaining + duration(&state) * 2);
        assert_eq!((review.segments, review.restored_units), (3, 1));
        assert!(options.road_plans().is_empty());
        assert_eq!(query(&state, &map), options);
        assert_eq!(state, before);
    }
    let idle = spur(&map, worker(WEST, 6)).try_build().unwrap();
    assert!(query(&idle, &map).bypass_review().is_none());
}

#[test]
fn no_disruption_or_already_restored_roads_no_longer_justify_the_work() {
    let map = map(&[]);
    let active = building(&SHORT, 1);
    let no_block = at_war(world(&map, [active.clone(), warrior("guard", EAST)]))
        .with_cities([city("a", WEST)])
        .with_transport_network(roads(&SPUR))
        .try_build()
        .unwrap();
    let restored = spur(&map, active)
        .with_transport_network(roads(&[SPUR.as_slice(), SHORT.as_slice()].concat()))
        .try_build()
        .unwrap();
    for state in [no_block, restored] {
        let options = query(&state, &map);
        let review = options.bypass_review().unwrap();
        assert_eq!(review.reason, BypassReviewReason::Unneeded);
        assert_eq!(review.restored_units, 0);
        assert!(options.road_plans().is_empty());
    }
}

#[test]
fn threat_or_lost_sight_does_not_expose_unseen_occupancy() {
    let map = map(&[]);
    let active = building(&[LINK, GAP, END], 1);
    let visible = spur(&map, active.clone()).try_build().unwrap();
    let options = query(&visible, &map);
    assert_eq!(
        options.bypass_review().unwrap().reason,
        BypassReviewReason::Unsafe
    );
    assert_eq!(&*options.road_plans()[0].path, SHORT);
    let hidden = |occupant| {
        let mut units = vec![active.clone(), warrior("guard", EAST)];
        if occupant {
            units.push(visitor(GAP));
        }
        let state = at_war(world(&map, units))
            .with_cities([city("a", WEST)])
            .with_transport_network(roads(&SPUR))
            .with_fog_of_war(fog(&[WEST, LINK, BACK, END, EAST], &[GAP]))
            .try_build()
            .unwrap();
        query(&state, &map)
    };
    let report = hidden(true);
    assert_eq!(
        report.bypass_review().unwrap().reason,
        BypassReviewReason::Unsafe
    );
    assert_eq!(report, hidden(false));
}

#[test]
fn replan_keeps_partial_progress_and_never_grants_a_free_step() {
    let map = map(&[]);
    let actor = owner();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let id = UnitId::new("worker").unwrap();
    for travel in [true, false] {
        let mut world = spur(&map, building(&LONG, 1));
        if travel {
            world = world.with_transport_network(roads(&[SPUR.as_slice(), &[LINK]].concat()));
        }
        let state = world.try_build().unwrap();
        let options = query(&state, &map);
        let review = options.bypass_review().unwrap();
        assert_eq!(review.reason, BypassReviewReason::BetterRoute);
        assert_eq!(review.turns, 1 + duration(&state) * 3);
        assert_eq!(review.segments, if travel { 3 } else { 4 });
        let plan = &options.road_plans()[0];
        assert_eq!(&*plan.path, SHORT);
        assert_eq!(plan.turns, 1 + duration(&state) * 2);
        let cmd = BuildRoadCommand::bypass(options.revision(), &id, &plan.destination, END);
        let result =
            GameEngine::apply_player_owned(state.clone(), context, PlayerCommand::BuildRoad(cmd))
                .unwrap();
        assert!(result.is_accepted(), "{:?}", result.rejection());
        assert!(result.evidence().is_none());
        let next = result.state();
        assert_eq!(next.transport_network(), state.transport_network());
        let worker = next.unit(&id).unwrap();
        assert_eq!(worker.position(), LINK);
        assert_eq!(worker.movement_units(), MovementUnits::ZERO);
        assert_eq!(
            worker.activity().worker_job(),
            building(&SHORT, 1).activity().worker_job()
        );
        let updated = query(next, &map);
        assert_eq!(updated.bypass_review().unwrap().turns, plan.turns);
        assert_eq!(
            updated.bypass_review().unwrap().reason,
            BypassReviewReason::OnTrack
        );
    }
}

#[test]
fn unoffered_or_stale_replacements_never_abandon_the_active_job() {
    let map = map(&[]);
    let actor = owner();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let id = UnitId::new("worker").unwrap();
    let city = CityId::new("a").unwrap();
    let active = spur(&map, building(&LONG, 1)).try_build().unwrap();
    let revision = active.revision().get();
    for (command, expected) in [
        (
            BuildRoadCommand::bypass(revision + 1, &id, &city, END),
            CommandRejectionCode::StaleRevision,
        ),
        (
            BuildRoadCommand::bypass(revision, &id, &city, GAP),
            CommandRejectionCode::WorkerRoadUnavailable,
        ),
        (
            BuildRoadCommand::to_city(revision, &id, &city),
            CommandRejectionCode::WorkerRoadUnavailable,
        ),
    ] {
        let result = GameEngine::apply_player_owned(
            active.clone(),
            context,
            PlayerCommand::BuildRoad(command),
        )
        .unwrap();
        assert_eq!(result.rejection().unwrap().code(), expected);
        assert_eq!(result.state(), &active);
    }
}

#[test]
fn resupplying_more_cut_units_can_justify_changing_the_endpoint() {
    let map = map(&[]);
    let start = HexCoord::new(0, 2);
    let gate = HexCoord::new(1, 0);
    let state = at_war(world(
        &map,
        [
            building(&[start], 1),
            visitor(gate),
            warrior("garrison", WEST),
            warrior("guard", EAST),
            warrior("outside", HexCoord::new(4, 0)),
        ],
    ))
    .with_cities([city("a", WEST)])
    .with_transport_network(roads(&[gate, GAP, END]))
    .try_build()
    .unwrap();
    let options = query(&state, &map);
    let review = options.bypass_review().unwrap();
    assert_eq!(review.reason, BypassReviewReason::BetterRoute);
    assert_eq!((review.restored_units, review.turns), (1, 1));
    let [plan] = options.road_plans() else {
        panic!("only the higher-impact replacement should be offered")
    };
    assert_eq!((plan.bypass, plan.restored_units), (Some(BACK), 2));
    assert!(plan.turns > review.turns);

    let actor = owner();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let id = UnitId::new("worker").unwrap();
    let cmd = BuildRoadCommand::bypass(options.revision(), &id, &plan.destination, BACK);
    let result =
        GameEngine::apply_player_owned(state, context, PlayerCommand::BuildRoad(cmd)).unwrap();
    assert!(result.is_accepted(), "{:?}", result.rejection());
    let worker = result.state().unit(&id).unwrap();
    assert_eq!(worker.position(), start);
    assert_eq!(
        worker.activity().worker_job(),
        building(&plan.path, 1).activity().worker_job()
    );
    let updated = query(result.state(), &map);
    assert!(updated.road_plans().is_empty());
    assert_eq!(updated.bypass_review().unwrap().restored_units, 2);
}

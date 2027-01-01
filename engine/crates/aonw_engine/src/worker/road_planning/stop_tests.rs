use super::*;
use crate::{BuildRoadCommand, GameEngine, PlayerCommand, movement, state_digest::digest_state};
use aonw_domain::{BypassStop, BypassStopReason as Reason, WorkerJob};

const ROUTE: [HexCoord; 3] = [LINK, GAP, END];

fn building(report_stop: bool) -> Unit {
    worker(LINK, 0).after_worker_job_started(WorkerJob::RoadPlan {
        target: LINK,
        destination: CityId::new("a").unwrap(),
        bypass: Some(END),
        report_stop,
        path: ROUTE.into(),
        remaining_turns: 1,
        total_turns: 2,
    })
}

fn resolve(state: &GameState, map: &MapDefinition, owners: &[PlayerId]) -> Unit {
    let result = movement::advance_turn_movement(
        state,
        map,
        RulesetDefinition::standard(),
        owners,
        state.diplomacy().clone(),
        &std::collections::BTreeSet::new(),
    )
    .unwrap();
    let worker = result
        .units
        .into_iter()
        .find(|unit| unit.id().as_str() == "worker")
        .unwrap();
    assert!(worker.movement_units().is_positive());
    assert_eq!(worker.activity().worker_job(), None);
    assert_eq!(worker.position(), LINK);
    worker
}

fn notice(reason: Reason) -> BypassStop {
    BypassStop {
        reason,
        endpoint: END,
    }
}

#[test]
fn only_tracked_orders_report_threats_at_the_owner_reset() {
    let map = map(&[]);
    let active = spur(&map, building(true)).try_build().unwrap();
    let legacy = spur(&map, building(false)).try_build().unwrap();
    assert_ne!(digest_state(&active), digest_state(&legacy));
    for owners in [&[owner()][..], &[owner(), other()][..]] {
        let stopped = resolve(&active, &map, owners);
        assert_eq!(stopped.bypass_stop(), Some(notice(Reason::EnemyRange)));
        let silent = resolve(&legacy, &map, owners);
        assert_eq!(silent.bypass_stop(), None);
        assert_eq!(silent.movement_units(), stopped.movement_units());
        let next = spur(&map, stopped).try_build().unwrap();
        assert_eq!(resolve(&next, &map, owners).bypass_stop(), None);
    }
}

#[test]
fn unfinished_work_distinguishes_occupied_sites_from_blocked_roads() {
    let map = map(&[]);
    let occupied = |segments: &[HexCoord]| {
        let state = at_war(world(&map, [building(true), visitor(GAP)]))
            .with_transport_network(roads(segments))
            .try_build()
            .unwrap();
        resolve(&state, &map, &[owner()]).bypass_stop()
    };
    assert_eq!(occupied(&[]), Some(notice(Reason::Occupied)));
    assert_eq!(occupied(&[GAP]), Some(notice(Reason::Blockade)));
    // Another crew may have built only the endpoint, or the whole corridor.
    assert_eq!(occupied(&[END]), Some(notice(Reason::Occupied)));
    assert_eq!(occupied(&ROUTE), None);
    let complete = world(&map, [building(true)])
        .with_transport_network(roads(&ROUTE))
        .try_build()
        .unwrap();
    assert_eq!(resolve(&complete, &map, &[owner()]).bypass_stop(), None);
}

#[test]
fn lost_visibility_does_not_disclose_a_hidden_blockade() {
    let map = map(&[]);
    let stopped = |enemy| {
        let worker = building(true);
        let mut units = vec![worker.clone()];
        if enemy {
            units.push(visitor(GAP));
        }
        let state = at_war(world(&map, units))
            .with_transport_network(roads(&[GAP]))
            .with_fog_of_war(fog(&[WEST, LINK, EAST, END], &[GAP]))
            .try_build()
            .unwrap();
        let actor = owner();
        let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
        assert!(crate::worker::advance_road_plan(&state, context, &worker).is_err());
        crate::worker::release_road_worker(&state, &worker, context).bypass_stop()
    };
    assert_eq!(stopped(false), Some(notice(Reason::LostSight)));
    assert_eq!(stopped(true), stopped(false));
}

#[test]
fn lost_city_or_broken_segment_has_its_own_cause() {
    let map = map(&[]);
    let state = world(&map, [building(true)])
        .with_cities([city("b", EAST)])
        .try_build()
        .unwrap();
    assert_eq!(
        resolve(&state, &map, &[owner()]).bypass_stop(),
        Some(notice(Reason::AnchorLost))
    );
    let road = TransportSegment::road(GAP, TransportCondition::Pillaged, owner(), None);
    let blocked = world(&map, [building(true)])
        .with_transport_network(TransportNetwork::try_new([road]).unwrap())
        .try_build()
        .unwrap();
    assert_eq!(
        resolve(&blocked, &map, &[owner()]).bypass_stop(),
        Some(notice(Reason::RouteUnavailable))
    );
}

#[test]
fn new_and_replacement_orders_preserve_reporting_through_construction() {
    let map = map(&[]);
    let actor = owner();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let id = UnitId::new("worker").unwrap();
    for worker in [worker(WEST, 6), building(false)] {
        let state = spur(&map, worker).try_build().unwrap();
        let plan = bypasses(&state, &map).remove(0);
        let command = BuildRoadCommand::bypass(state.revision().get(), &id, &plan.destination, END)
            .with_stop_report();
        let result =
            GameEngine::apply_player_owned(state, context, PlayerCommand::BuildRoad(command))
                .unwrap();
        assert!(result.is_accepted(), "{:?}", result.rejection());
        let active = result.state().unit(&id).unwrap();
        let job = active.activity().worker_job().unwrap();
        assert!(matches!(
            job.with_remaining_turns(1),
            WorkerJob::RoadPlan {
                report_stop: true,
                ..
            }
        ));
        assert_eq!(active.bypass_stop(), None);
        assert_eq!(active.with_worker_job(None).bypass_stop(), None);
    }
}

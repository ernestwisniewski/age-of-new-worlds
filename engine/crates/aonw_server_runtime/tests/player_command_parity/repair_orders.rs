use super::*;
use aonw_contracts::{BypassStopReasonDto, TransportConditionDto};

#[path = "improvement_orders.rs"]
mod improvement_orders;

const DAMAGE: CoordinateDto = CoordinateDto { col: 2, row: 0 };

fn damaged_road() -> (support::Fixture, MapDefinition) {
    let (mut fixture, map) = blocked_road();
    let mut state = encode_game_state(&fixture.state);
    state
        .units
        .iter_mut()
        .find(|u| u.id == "blocker")
        .unwrap()
        .col = 6;
    state
        .transport_network
        .iter_mut()
        .find(|s| s.coordinate == DAMAGE)
        .unwrap()
        .condition = TransportConditionDto::Pillaged;
    fixture.state = decode_game_state(state).unwrap();
    (fixture, map)
}

fn order(fixture: &support::Fixture, repair: CoordinateDto) -> ClientCommandDto {
    ClientCommandDto::BuildRoad {
        expected_revision: fixture.state.revision().get(),
        unit_id: "worker".into(),
        destination: None,
        bypass: None,
        report_stop: false,
        repair: Some(repair),
    }
}

fn round_trip(local: &mut LocalRuntime, map: &MapDefinition) {
    let rules = RulesetDefinition::standard();
    let save = local.export_save_json().unwrap();
    let replay = local.export_replay_json().unwrap();
    let verification =
        LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &replay).unwrap();
    assert_eq!(&verification.final_stamp, local.snapshot().unwrap().stamp());
    let mut restored = LocalRuntime::default();
    restored
        .open_save_json(map.clone(), rules.clone(), &save)
        .unwrap();
    assert_eq!(local_snapshot(&mut restored), local_snapshot(local));
}

fn submit(fixture: &support::Fixture) -> ClientCommandDto {
    ClientCommandDto::SubmitTurn {
        expected_revision: fixture.state.revision().get(),
    }
}

#[test]
fn repair_offer_is_private_and_delivery_returns_on_the_promised_turn() {
    let (mut fixture, map) = damaged_road();
    let mut local = open(&fixture, &map, "player-1");
    let before = local_snapshot(&mut local);
    let query = ClientQueryDto::WorkerOptions {
        expected_revision: fixture.state.revision().get(),
        unit_id: "worker".into(),
    };
    let ClientQueryResultDto::WorkerOptions { repair_plans, .. } =
        query_private(&fixture, &mut local, query, "worker_not_controlled")
    else {
        panic!("expected worker options")
    };
    let [plan] = repair_plans.as_slice() else {
        panic!("expected one repair offer")
    };
    assert_eq!(plan.path.last(), Some(&DAMAGE));
    assert_eq!((plan.turns, plan.cities, plan.units), (2, 0, 1));
    assert_eq!(local_snapshot(&mut local), before);
    let command = order(&fixture, DAMAGE);
    let recipients = verify_command_shape("road repair order", &fixture, &map, command.clone());
    assert_eq!(recipients.len(), 2);
    for delivery in recipients {
        let own = delivery.recipient_player_id == "player-1";
        for units in [&delivery.snapshot.units, &delivery.patch.upserted_units] {
            let worker = units.iter().find(|u| u.id == "worker").unwrap();
            assert_eq!(worker.owned_details.is_some(), own);
            if let Some(details) = &worker.owned_details {
                let Some(WorkerJobViewDto::RoadRepair {
                    path,
                    remaining_turns,
                    total_turns,
                    ..
                }) = &details.worker_job
                else {
                    panic!("missing private job")
                };
                assert_eq!(path, &plan.path[1..]);
                assert_eq!((*remaining_turns, *total_turns), (2, 2));
            }
        }
    }
    assert_eq!(
        dispatch_local(&mut local, command.clone()).outcome,
        ClientCommandOutcomeDto::Accepted
    );
    round_trip(&mut local, &map);
    let mut offset = 0;
    advance(&mut fixture, &map, "player-1", command, &mut offset);
    for _ in 0..plan.turns {
        let saved = encode_game_state(&fixture.state);
        let unit = saved.units.iter().find(|u| u.id == "worker").unwrap();
        assert!(matches!(
            unit.activity.worker_job,
            Some(WorkerJobDto::RoadRepair { .. })
        ));
        assert!(
            saved
                .transport_network
                .iter()
                .any(|r| r.coordinate == DAMAGE && r.condition == TransportConditionDto::Pillaged)
        );
        for actor in ["player-1", "player-2"] {
            let end = submit(&fixture);
            advance(&mut fixture, &map, actor, end, &mut offset);
        }
    }
    assert_eq!(guard_status(&fixture, &map), ArmySupplyStatusDto::Road);
    let state = encode_game_state(&fixture.state);
    let worker = state.units.iter().find(|u| u.id == "worker").unwrap();
    assert!(worker.activity.worker_job.is_none());
    assert!(worker.repair_stop.is_none());
    assert_eq!(worker.worker_build_charges, 1);
    let road = state
        .transport_network
        .iter()
        .find(|r| r.coordinate == DAMAGE)
        .unwrap();
    assert_eq!(road.condition, TransportConditionDto::Operational);
    assert_eq!(road.built_by_player_id, "player-1");
}

#[test]
fn new_threat_stops_only_the_private_repair_and_keeps_the_road_damaged() {
    let (mut fixture, map) = damaged_road();
    let command = order(&fixture, DAMAGE);
    let mut offset = 0;
    advance(&mut fixture, &map, "player-1", command, &mut offset);
    let mut state = encode_game_state(&fixture.state);
    state
        .units
        .iter_mut()
        .find(|u| u.id == "blocker")
        .unwrap()
        .col = 3;
    fixture.state = decode_game_state(state).unwrap();
    let end = submit(&fixture);
    advance(&mut fixture, &map, "player-2", end, &mut offset);
    let end = submit(&fixture);
    let deliveries = verify_command_shape("repair interrupted", &fixture, &map, end.clone());
    for d in deliveries {
        let own = d.recipient_player_id == "player-1";
        assert_eq!(
            serde_json::to_string(&d.patch)
                .unwrap()
                .contains("repairStop"),
            own
        );
        if own {
            let worker = d
                .snapshot
                .units
                .iter()
                .find(|u| u.id == "worker")
                .unwrap()
                .owned_details
                .as_ref()
                .unwrap();
            let stop = worker.repair_stop.unwrap();
            assert_eq!(stop.reason, BypassStopReasonDto::EnemyRange);
            assert_eq!(stop.endpoint, DAMAGE);
            assert!(worker.worker_job.is_none());
            assert!(worker.bypass_stop.is_none());
            assert!(
                d.snapshot
                    .roads
                    .iter()
                    .any(|r| r.coordinate == DAMAGE && r.owned_damage)
            );
        }
    }
    let mut local = open(&fixture, &map, "player-1");
    assert_eq!(
        dispatch_local(&mut local, end).outcome,
        ClientCommandOutcomeDto::Accepted
    );
    round_trip(&mut local, &map);
}

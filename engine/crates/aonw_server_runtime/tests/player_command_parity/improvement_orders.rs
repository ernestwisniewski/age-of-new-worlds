use super::*;
use aonw_contracts::{FieldImprovementDto, FieldImprovementKindDto, client::ImprovementActionDto};

fn damaged_farm() -> (support::Fixture, MapDefinition) {
    let (mut fixture, map) = damaged_road();
    let mut state = encode_game_state(&fixture.state);
    state.field_improvements.push(FieldImprovementDto {
        coordinate: DAMAGE,
        kind: FieldImprovementKindDto::Farm,
        built_by_city_id: Some("home".into()),
        pillaged: true,
    });
    fixture.state = decode_game_state(state).unwrap();
    (fixture, map)
}

fn repair_farm(fixture: &support::Fixture) -> ClientCommandDto {
    ClientCommandDto::PlanImprovementRepair {
        expected_revision: fixture.state.revision().get(),
        unit_id: "worker".into(),
        target: DAMAGE,
    }
}

#[test]
fn private_farm_order_survives_reload_and_restores_only_the_promised_layer() {
    let (mut fixture, map) = damaged_farm();
    let mut local = open(&fixture, &map, "player-1");
    let before = local_snapshot(&mut local);
    let query = ClientQueryDto::WorkerOptions {
        expected_revision: fixture.state.revision().get(),
        unit_id: "worker".into(),
    };
    let ClientQueryResultDto::WorkerOptions {
        repair_plans,
        improvement_repair_plans,
        ..
    } = query_private(&fixture, &mut local, query, "worker_not_controlled")
    else {
        panic!("expected worker options")
    };
    let [plan] = improvement_repair_plans.as_slice() else {
        panic!("expected one improvement repair offer")
    };
    assert_eq!(plan.path.last(), Some(&DAMAGE));
    assert_eq!(repair_plans[0].path, plan.path);
    assert_eq!(plan.turns, 2);
    assert_eq!(plan.impact.action, ImprovementActionDto::Repair);
    assert_eq!(plan.impact.improvement, FieldImprovementKindDto::Farm);
    assert!(plan.impact.yields.food > 0);
    assert_eq!(
        (plan.impact.resource, plan.impact.amount_per_turn),
        (None, 0)
    );
    assert!(!plan.shortage);
    assert_eq!(local_snapshot(&mut local), before);

    let command = repair_farm(&fixture);
    let recipients = verify_command_shape("farm repair", &fixture, &map, command.clone());
    assert_eq!(recipients.len(), 2);
    for delivery in recipients {
        let own = delivery.recipient_player_id == "player-1";
        for units in [&delivery.snapshot.units, &delivery.patch.upserted_units] {
            let worker = units.iter().find(|u| u.id == "worker").unwrap();
            assert_eq!(worker.owned_details.is_some(), own);
            if let Some(details) = &worker.owned_details {
                let Some(WorkerJobViewDto::ImprovementRepair {
                    path,
                    remaining_turns,
                    total_turns,
                    improvement,
                    ..
                }) = &details.worker_job
                else {
                    panic!("missing private improvement repair job")
                };
                assert_eq!(path, &plan.path[1..]);
                assert_eq!((*remaining_turns, *total_turns), (2, 2));
                assert_eq!(*improvement, FieldImprovementKindDto::Farm);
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
        assert!(saved.field_improvements[0].pillaged);
        for actor in ["player-1", "player-2"] {
            let end = submit(&fixture);
            advance(&mut fixture, &map, actor, end, &mut offset);
        }
    }
    let state = encode_game_state(&fixture.state);
    let worker = state.units.iter().find(|u| u.id == "worker").unwrap();
    assert!(worker.activity.worker_job.is_none());
    assert!(worker.improvement_repair_stop.is_none());
    assert_eq!(worker.worker_build_charges, 1);
    assert!(!state.field_improvements[0].pillaged);
    assert!(
        state
            .transport_network
            .iter()
            .any(|r| r.coordinate == DAMAGE && r.condition == TransportConditionDto::Pillaged)
    );
}

#[test]
fn approaching_enemy_interrupts_only_the_improvement_order_and_warns_its_owner() {
    let (mut fixture, map) = damaged_farm();
    let command = repair_farm(&fixture);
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
    let deliveries = verify_command_shape("farm repair interrupted", &fixture, &map, end.clone());
    assert_eq!(deliveries.len(), 2);
    for delivery in deliveries {
        let own = delivery.recipient_player_id == "player-1";
        for units in [&delivery.snapshot.units, &delivery.patch.upserted_units] {
            let details = units
                .iter()
                .find(|u| u.id == "worker")
                .and_then(|u| u.owned_details.as_ref());
            assert_eq!(details.is_some(), own);
            if let Some(worker) = details {
                let stop = worker.improvement_repair_stop.unwrap();
                assert_eq!(stop.reason, BypassStopReasonDto::EnemyRange);
                assert_eq!(stop.endpoint, DAMAGE);
                assert!(worker.worker_job.is_none());
                assert!(worker.repair_stop.is_none());
                assert!(worker.bypass_stop.is_none());
            }
        }
    }
    let mut local = open(&fixture, &map, "player-1");
    assert_eq!(
        dispatch_local(&mut local, end).outcome,
        ClientCommandOutcomeDto::Accepted
    );
    let save = SaveGameDto::from_json(&local.export_save_json().unwrap()).unwrap();
    assert!(save.state.field_improvements[0].pillaged);
    round_trip(&mut local, &map);
}

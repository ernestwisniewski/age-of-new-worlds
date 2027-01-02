use super::{dispatch_client, opened_runtime};
use aonw_contracts::FieldImprovementKindDto;
use aonw_contracts::client::{
    ClientCommandDto, ClientCommandResultDto, ClientEventDto, ClientRequestBodyDto,
    ClientResponseBodyDto, WorkerJobCompletionDto, YieldValueDto,
};

#[test]
fn completed_farm_preserves_its_yield_after_the_worker_is_consumed() {
    let mut runtime = opened_runtime();
    accepted(
        &mut runtime,
        ClientCommandDto::ConfirmWorkerImprovement {
            expected_revision: 9,
            unit_id: "worker-1".to_owned(),
            improvement: Some(FieldImprovementKindDto::Farm),
        },
    );
    for revision in 10..12 {
        let progress = accepted(
            &mut runtime,
            ClientCommandDto::EndTurn {
                expected_revision: revision,
            },
        );
        assert!(
            !progress
                .events
                .iter()
                .any(|event| matches!(event, ClientEventDto::WorkerCompletedJob { .. }))
        );
    }
    let completed = accepted(
        &mut runtime,
        ClientCommandDto::EndTurn {
            expected_revision: 12,
        },
    );
    let event = completed
        .events
        .iter()
        .find(|event| matches!(event, ClientEventDto::WorkerCompletedJob { .. }))
        .expect("completed worker event");
    let ClientEventDto::WorkerCompletedJob {
        unit_id,
        target,
        completion,
        yield_delta,
    } = event
    else {
        unreachable!()
    };
    assert_eq!(unit_id, "worker-1");
    assert_eq!((target.col, target.row), (1, 1));
    assert_eq!(
        *completion,
        WorkerJobCompletionDto::FieldImprovement {
            improvement: FieldImprovementKindDto::Farm
        }
    );
    assert_eq!(
        *yield_delta,
        YieldValueDto {
            food: 1,
            production: 0,
            gold: 0,
            defense: 0
        }
    );
    assert!(
        completed
            .view_patch
            .removed_unit_ids
            .iter()
            .any(|id| id == "worker-1")
    );
    let document = serde_json::to_value(event).expect("worker event JSON");
    assert_eq!(
        document["yieldDelta"],
        serde_json::json!({"food": 1, "production": 0, "gold": 0, "defense": 0})
    );
    let (map, rules, ..) = super::fixture();
    super::historical_receipts::check(
        &map,
        &rules,
        &runtime.export_replay_json().unwrap(),
        &runtime.snapshot().unwrap(),
        &[
            "60fe66a5ad821763503c9c65fe2b769867161329b587e96871fdf54e3bed4995",
            "c4f4cf9d07d904905d89993041ca159efe86f176fa424570f66cb6ee5f5011df",
            "0e159d3a1eb1c97815aa959362312e0b99f02bbaff22db05b60e84a20eaf1ce2",
            "fd07198b560d60bea4b0b58855a065c903eee88a8e0a7bfc6f2f4e284b990dc8",
        ],
    );
    let history = runtime
        .activity_history(completed.stamp.revision)
        .expect("history");
    let recorded = history
        .entries()
        .find(|entry| matches!(entry.data.event, ClientEventDto::WorkerCompletedJob { .. }))
        .expect("recorded completion");
    assert_eq!(recorded.data.subjects.units()[0].id.as_str(), "worker-1");
    assert!(!recorded.data.subjects.units()[0].name.is_empty());
}

fn accepted(
    runtime: &mut aonw_local_runtime::LocalRuntime,
    command: ClientCommandDto,
) -> ClientCommandResultDto {
    let ClientResponseBodyDto::Command { result } =
        dispatch_client(runtime, ClientRequestBodyDto::Dispatch { command })
    else {
        panic!("command response")
    };
    assert_eq!(
        result.outcome,
        aonw_contracts::client::ClientCommandOutcomeDto::Accepted
    );
    *result
}

fn damaged_farm(
    start: aonw_contracts::CoordinateDto,
    target: aonw_contracts::CoordinateDto,
) -> super::WorkerFixture {
    use aonw_contract_mapping::{decode_game_state, encode_game_state};
    use aonw_contracts::FieldImprovementDto;

    let (map, rules, initial, actor, foreign) = super::fixture();
    let mut state = encode_game_state(&initial);
    let worker = state
        .units
        .iter_mut()
        .find(|unit| unit.id == "worker-1")
        .unwrap();
    worker.col = start.col;
    state.field_improvements.push(FieldImprovementDto {
        coordinate: target,
        kind: FieldImprovementKindDto::Farm,
        pillaged: true,
        built_by_city_id: Some("city-1".to_owned()),
    });
    (
        map,
        rules,
        decode_game_state(state).unwrap(),
        actor,
        foreign,
    )
}

#[test]
fn planned_improvement_repair_survives_reload_and_replays_against_the_original_target() {
    use aonw_contracts::client::{ClientQueryResultDto, ImprovementActionDto, WorkerJobViewDto};
    use aonw_contracts::{CoordinateDto, ReplayLogDto, ReplayRecordDto};
    use aonw_local_runtime::{LocalRuntime, OpenSession};

    let start = CoordinateDto { col: 2, row: 1 };
    let target = CoordinateDto { col: 1, row: 1 };
    let (map, rules, state, actor, _) = damaged_farm(start, target);
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            map.clone(),
            rules.clone(),
            state,
            actor,
        ))
        .unwrap();

    let ClientResponseBodyDto::Query {
        result:
            ClientQueryResultDto::WorkerOptions {
                improvement_repair_plans,
                ..
            },
    } = dispatch_client(&mut runtime, super::worker_query())
    else {
        panic!("worker options");
    };
    let [plan] = improvement_repair_plans.as_slice() else {
        panic!("one reachable site");
    };
    assert_eq!(plan.path, [start, target]);
    assert_eq!(plan.turns, 1);
    assert_eq!(plan.impact.action, ImprovementActionDto::Repair);
    assert_eq!(plan.impact.improvement, FieldImprovementKindDto::Farm);
    assert!(!plan.shortage);

    let result = accepted(
        &mut runtime,
        ClientCommandDto::PlanImprovementRepair {
            expected_revision: 9,
            unit_id: "worker-1".to_owned(),
            target,
        },
    );
    let owner = result
        .view_patch
        .upserted_units
        .iter()
        .find(|unit| unit.id == "worker-1")
        .unwrap()
        .owned_details
        .as_ref()
        .unwrap();
    assert_eq!(
        owner.worker_job,
        Some(WorkerJobViewDto::ImprovementRepair {
            target,
            path: vec![target],
            improvement: FieldImprovementKindDto::Farm,
            remaining_turns: 1,
            total_turns: 1,
        })
    );
    let mut reopened = LocalRuntime::default();
    reopened
        .open_save_json(
            map.clone(),
            rules.clone(),
            &runtime.export_save_json().unwrap(),
        )
        .unwrap();
    assert_eq!(reopened.snapshot().unwrap(), runtime.snapshot().unwrap());
    let done = accepted(
        &mut runtime,
        ClientCommandDto::EndTurn {
            expected_revision: 10,
        },
    );
    let restored = &done.view_patch.upserted_field_improvements[0];
    assert_eq!(restored.coordinate, target);
    assert!(!restored.pillaged);
    let log = runtime.export_replay_json().unwrap();
    let verified = LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &log).unwrap();
    assert_eq!(verified.entry_count, 2);
    assert_eq!(&verified.final_stamp, runtime.snapshot().unwrap().stamp());
    let mut tampered = ReplayLogDto::from_json(&log).unwrap();
    let ReplayRecordDto::Player {
        command: ClientCommandDto::PlanImprovementRepair { target, .. },
    } = &mut tampered.segments[0].entries[0].record
    else {
        panic!("repair replay command");
    };
    *target = start;
    assert!(LocalRuntime::verify_replay_json(map, rules, &tampered.to_json().unwrap()).is_err());
}

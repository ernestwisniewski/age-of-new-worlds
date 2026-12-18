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

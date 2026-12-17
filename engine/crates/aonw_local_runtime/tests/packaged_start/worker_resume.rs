use aonw_content::{MapDefinition, RulesetDefinition};
use aonw_domain::{MatchIdentity, TechnologyId, UnitId, UnitKind, WorkerJob};
use aonw_engine::{DomainEvent, WorkerJobCompletion};
use aonw_local_runtime::{
    LocalRuntime, SelectTechnologyRequest, TurnCommandRequest, WorkerUnitRequest,
};

pub(super) fn play(
    runtime: &mut LocalRuntime,
    identity: &MatchIdentity,
    map: &MapDefinition,
    rules: &RulesetDefinition,
) {
    let owner = identity.participants()[0].id();
    runtime
        .handoff_hot_seat_actor(owner.clone())
        .expect("worker owner");
    research_agriculture(runtime, identity);
    let view = runtime.snapshot().expect("after research");
    let worker = view
        .units()
        .iter()
        .find(|unit| unit.owner_player_id() == owner && unit.kind() == UnitKind::Worker)
        .expect("first worker");
    let result = runtime
        .automate_worker(&WorkerUnitRequest {
            expected_revision: view.stamp().revision.get(),
            unit_id: worker.id().clone(),
        })
        .expect("automate worker");
    assert_eq!(result.rejection, None, "{}", map.map_id());
    let job = await_construction(runtime, identity, worker.id());
    let WorkerJob::FieldImprovement { improvement, .. } = job else {
        panic!("expected a field improvement");
    };
    assert!(job.remaining_turns() > 0 && job.remaining_turns() < job.total_turns());
    let save = runtime
        .export_save_json()
        .expect("save during construction");
    let mut resumed = LocalRuntime::default();
    resumed
        .open_save_json(map.clone(), rules.clone(), &save)
        .expect("resume work");
    assert_eq!(
        runtime.snapshot().expect("worker state"),
        resumed.snapshot().expect("worker state")
    );
    for turns in (0..job.remaining_turns()).rev() {
        let events = round(runtime, identity);
        assert_eq!(events, round(&mut resumed, identity));
        assert_eq!(
            runtime.snapshot().expect("worker state"),
            resumed.snapshot().expect("worker state")
        );
        let mut completed = events.iter().filter_map(|event| match event {
            DomainEvent::WorkerCompletedJob(event) => Some(event),
            _ => None,
        });
        if turns == 0 {
            let completion = completed.next().expect("worker finished");
            assert_eq!(completion.unit_id(), worker.id());
            assert_eq!(completion.target(), job.target());
            assert_eq!(
                completion.completion(),
                WorkerJobCompletion::FieldImprovement(improvement)
            );
        }
        assert!(completed.next().is_none());
    }
}

fn research_agriculture(runtime: &mut LocalRuntime, identity: &MatchIdentity) {
    let choice = runtime
        .select_technology(SelectTechnologyRequest {
            expected_revision: runtime
                .snapshot()
                .expect("before research")
                .stamp()
                .revision
                .get(),
            technology: TechnologyId::Agriculture,
        })
        .expect("choose research");
    assert_eq!(choice.rejection, None);
    let initial = runtime.snapshot().expect("research started");
    let cost = initial
        .research()
        .active_effective_cost()
        .expect("agriculture cost");
    for _ in 0..cost {
        round(runtime, identity);
        if runtime
            .snapshot()
            .expect("science")
            .research()
            .active_technology_id()
            .is_none()
        {
            return;
        }
    }
    panic!("agriculture did not finish");
}

fn await_construction(
    runtime: &mut LocalRuntime,
    identity: &MatchIdentity,
    worker: &UnitId,
) -> WorkerJob {
    for _ in 0..5 {
        let view = runtime.snapshot().expect("worker progress");
        let unit = view
            .units()
            .iter()
            .find(|unit| unit.id() == worker)
            .expect("worker");
        if let Some(job) = unit
            .owned_details()
            .expect("owned worker")
            .activity()
            .worker_job()
            && job.remaining_turns() < job.total_turns()
        {
            return job.clone();
        }
        round(runtime, identity);
    }
    panic!("worker did not begin construction");
}

fn round(runtime: &mut LocalRuntime, identity: &MatchIdentity) -> Vec<DomainEvent> {
    let mut events = Vec::new();
    for player in identity.participants() {
        runtime
            .handoff_hot_seat_actor(player.id().clone())
            .expect("owner");
        let result = runtime
            .end_turn(TurnCommandRequest {
                expected_revision: runtime
                    .snapshot()
                    .expect("before turn")
                    .stamp()
                    .revision
                    .get(),
            })
            .expect("process turn");
        assert_eq!(result.rejection, None);
        events.extend(result.events);
    }
    runtime
        .handoff_hot_seat_actor(identity.participants()[0].id().clone())
        .expect("worker owner");
    events
}

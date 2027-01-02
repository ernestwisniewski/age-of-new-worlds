use super::*;
use aonw_contracts::client::{
    BypassReviewReasonDto as Reason, ClientCommandRejectionCodeDto as Code,
};
use aonw_domain::WorkerJob;

#[path = "bypass_stop.rs"]
mod bypass_stop;

const START: HexCoord = HexCoord::new(1, 1);
const LINK: HexCoord = HexCoord::new(2, 2);
const END: HexCoord = HexCoord::new(3, 1);

pub(super) fn check_active(fixture: &support::Fixture, map: &MapDefinition, turns: u32) {
    let mut local = open(fixture, map, "player-1");
    let (progress, alternatives) = review(fixture, &mut local);
    let status = progress.unwrap();
    assert_eq!(status.reason, Reason::OnTrack);
    assert_eq!(status.turns, turns);
    assert_eq!(status.restored_units, 1);
    assert!(status.segments > 0);
    assert!(alternatives.is_empty());
}

pub(super) fn check_finished(fixture: &support::Fixture, map: &MapDefinition) {
    let mut local = open(fixture, map, "player-1");
    assert!(review(fixture, &mut local).0.is_none());
}

fn replace_unit(state: GameState, unit: Unit) -> GameState {
    let revision = state.revision();
    let interaction = state.interaction().clone();
    state
        .into_after_unit_action(revision, unit, interaction, None)
        .unwrap()
}

// A saved order with the first site nearly finished. The original departure
// was on an earlier turn, so only the unbuilt suffix can change this turn.
fn active(path: &[HexCoord]) -> (support::Fixture, MapDefinition) {
    active_order(path, false)
}

fn active_order(path: &[HexCoord], report_stop: bool) -> (support::Fixture, MapDefinition) {
    let (mut fixture, map) = blocked_road();
    let state = fixture.state;
    let pace = state
        .match_lifecycle()
        .identity()
        .match_rules()
        .game_length()
        .pace_profile();
    let worker = state
        .unit(&UnitId::new("worker").unwrap())
        .unwrap()
        .after_movement(START, MovementUnits::ZERO, None)
        .unwrap()
        .after_worker_job_started(WorkerJob::RoadPlan {
            report_stop,
            target: START,
            bypass: Some(END),
            path: path.into(),
            destination: CityId::new("home").unwrap(),
            remaining_turns: 1,
            total_turns: RulesetDefinition::standard()
                .worker()
                .road_build_turns(pace),
        });
    fixture.state = replace_unit(state, worker);
    (fixture, map)
}

#[test]
fn same_site_shortcut_is_private_and_preserves_partial_work_after_replay() {
    let (fixture, map) = active(&[START, HexCoord::new(1, 2), LINK, END]);
    let mut local = open(&fixture, &map, "player-1");
    let before = local.export_replay_json().unwrap();
    let (progress, plans) = review(&fixture, &mut local);
    assert_eq!(before, local.export_replay_json().unwrap());
    let progress = progress.unwrap();
    assert_eq!(progress.reason, Reason::BetterRoute);
    assert_eq!(progress.segments, 4);
    let next = &plans[0];
    assert_eq!(next.bypass, Some(SITE));
    assert_eq!(next.restored_units, Some(1));
    assert!(next.turns < progress.turns);
    assert_eq!(next.build_hexes.len(), 3);

    verify_command_shape("replace bypass", &fixture, &map, build(SITE));
    let dispatched = dispatch_local(&mut local, build(SITE));
    assert_eq!(dispatched.outcome, ClientCommandOutcomeDto::Accepted);
    assert_eq!(dispatched.evidence, None);
    let snapshot = local_snapshot(&mut local);
    let worker = snapshot.units.iter().find(|u| u.id == "worker").unwrap();
    assert_eq!(worker.coordinate, next.path[0]);
    assert_eq!(worker.movement_units, 0);
    let Some(WorkerJobViewDto::RoadConstruction {
        remaining_turns,
        path,
        ..
    }) = &worker.owned_details.as_ref().unwrap().worker_job
    else {
        panic!("bypass disappeared")
    };
    assert_eq!(*remaining_turns, 1);
    assert_eq!(path, &next.path);

    let rules = RulesetDefinition::standard();
    let saved = local.export_save_json().unwrap();
    let mut reopened = LocalRuntime::default();
    reopened
        .open_save_json(map.clone(), rules.clone(), &saved)
        .unwrap();
    assert_eq!(local_snapshot(&mut reopened), snapshot);
    let state = decode_game_state(SaveGameDto::from_json(&saved).unwrap().state).unwrap();
    let resumed = support::Fixture {
        state,
        world: fixture.world,
    };
    let (updated, plans) = review(&resumed, &mut reopened);
    let updated = updated.unwrap();
    assert_eq!(updated.reason, Reason::OnTrack);
    assert_eq!(updated.turns, next.turns);
    assert!(plans.is_empty());

    let replay = local.export_replay_json().unwrap();
    let verification = LocalRuntime::verify_replay_json(map, rules.clone(), &replay).unwrap();
    assert_eq!(verification.entry_count, 1);
    assert_eq!(&verification.final_stamp, local.snapshot().unwrap().stamp());
}

#[test]
fn threat_or_departed_blocker_yields_a_new_read_only_review() {
    let (fixture, map) = active(&[START, HexCoord::new(2, 1), END]);
    let mut local = open(&fixture, &map, "player-1");
    let before = local_snapshot(&mut local);
    let (status, alternatives) = review(&fixture, &mut local);
    assert_eq!(status.unwrap().reason, Reason::Unsafe);
    assert_eq!(alternatives[0].bypass, Some(SITE));
    assert_eq!(local_snapshot(&mut local), before);

    let mut clear = fixture;
    let blocker = clear
        .state
        .unit(&UnitId::new("blocker").unwrap())
        .unwrap()
        .after_movement(HexCoord::new(6, 1), MovementUnits::ZERO, None)
        .unwrap();
    clear.state = replace_unit(clear.state, blocker);
    let mut local = open(&clear, &map, "player-1");
    let (status, alternatives) = review(&clear, &mut local);
    let status = status.unwrap();
    assert_eq!(status.reason, Reason::Unneeded);
    assert_eq!(status.restored_units, 0);
    assert!(alternatives.is_empty());
    let cancel = ClientCommandDto::CancelWorkerJob {
        expected_revision: clear.state.revision().get(),
        unit_id: "worker".into(),
    };
    verify_command_shape("cancel unneeded bypass", &clear, &map, cancel.clone());
    assert_eq!(
        dispatch_local(&mut local, cancel).outcome,
        ClientCommandOutcomeDto::Accepted
    );
    let after = local_snapshot(&mut local);
    let worker = after.units.iter().find(|u| u.id == "worker").unwrap();
    assert!(worker.owned_details.as_ref().unwrap().worker_job.is_none());
}

#[test]
fn stale_and_unoffered_replacements_keep_the_current_bypass_intact() {
    let (fixture, map) = active(&[START, HexCoord::new(1, 2), LINK, END]);
    let mut local = open(&fixture, &map, "player-1");
    let before = local_snapshot(&mut local);
    let stale = ClientCommandDto::BuildRoad {
        repair: None,
        report_stop: false,
        expected_revision: fixture.state.revision().get() - 1,
        unit_id: "worker".into(),
        destination: Some("home".into()),
        bypass: Some(SITE),
    };
    for (command, code) in [
        (stale, Code::StaleRevision),
        (
            build(CoordinateDto { col: 2, row: 0 }),
            Code::WorkerRoadUnavailable,
        ),
    ] {
        verify_command_shape(
            "invalid bypass replacement",
            &fixture,
            &map,
            command.clone(),
        );
        assert_eq!(
            dispatch_local(&mut local, command).outcome,
            ClientCommandOutcomeDto::Rejected { code }
        );
        assert_eq!(local_snapshot(&mut local), before);
    }
}

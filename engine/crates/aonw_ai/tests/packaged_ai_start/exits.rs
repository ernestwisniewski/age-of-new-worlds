//! Measure exits immediately before a settler acts, or before submission if it waits.

use core::num::NonZeroU32;

use aonw_ai::StrategicPlanner;
use aonw_domain::AiPlayer;
use aonw_engine::ExecutionEvidence;
use aonw_local_runtime::{
    AiRuntimeProfile, AiTurnDriver, AiTurnExecution, CommandResult, LocalRuntime,
    PlayerViewSnapshot,
};
use serde_json::{Value, json};

use super::{Opening, STARTER, expansion, starter_order};

#[test]
#[ignore = "compare exits before and after other units act on eighty mirrored Starter worlds"]
fn compare_exits() {
    for worlds in [2100..2140, 2200..2240] {
        starter_order::check_rotations(STARTER, worlds.clone());
        starter_order::compare_orders(STARTER, Opening::SwapSeats, worlds, &[false], true);
    }
}

fn action(frame: &CommandResult, id: &str) -> Option<&'static str> {
    if matches!(&frame.evidence, Some(ExecutionEvidence::UnitMovement(m)) if m.unit_id().as_str() == id)
    {
        return Some("move");
    }
    frame
        .view_patch
        .upserted_units
        .iter()
        .any(|u| {
            u.id().as_str() == id
                && u.owned_details()
                    .is_some_and(|d| d.activity().city_founding_job().is_some())
        })
        .then_some("found")
}

fn military_move(view: &PlayerViewSnapshot, frame: &CommandResult) -> Option<Value> {
    let Some(ExecutionEvidence::UnitMovement(movement)) = &frame.evidence else {
        return None;
    };
    let unit = view.units().iter().find(|u| u.id() == movement.unit_id())?;
    if unit.owner_player_id() != view.recipient_player_id() || !expansion::military(unit.kind()) {
        return None;
    }
    let from = movement.from();
    let to = movement.steps().last()?.coordinate();
    (from != to).then(|| json!({
        "unit": unit.id().as_str(), "from": [from.col(), from.row()], "to": [to.col(), to.row()],
    }))
}

pub(super) fn play(
    runtime: &mut LocalRuntime,
    configuration: AiPlayer,
    budget: NonZeroU32,
    profile: AiRuntimeProfile,
    stops: &mut [Value],
) -> AiTurnExecution {
    let start = runtime.simulation_clone();
    let view = runtime.snapshot().expect("start of turn");
    let actor = view.recipient_player_id();
    let turn = runtime
        .advance_ai_turn_observed(actor.clone(), budget, profile, &mut StrategicPlanner)
        .expect("observe the current planner");
    assert_eq!(&turn.recipient_player_id, actor);
    assert!(turn.execution.completed_turn);
    // The second planner's submission settles the round. Exclude that
    // command for both orders and never use the next turn's observations.
    let (_, commands) = turn.commands.split_last().expect("submission");
    for stop in stops {
        let id = stop["unit"].as_str().expect("settler");
        let (index, choice) = commands
            .iter()
            .enumerate()
            .find_map(|(i, f)| action(f, id).map(|name| (i, name)))
            .unwrap_or((commands.len(), "wait"));
        let prefix = &commands[..index];
        // Replay the entire prefix in one call to retain the planner's
        // moved-unit set. Check the same authoritative stamp before sampling.
        let decision;
        let latest = if let Some(last) = prefix.last() {
            let mut copy = start.simulation_clone();
            let count = NonZeroU32::new(u32::try_from(index).expect("command budget"))
                .expect("nonempty prefix");
            let report = AiTurnDriver::play_turn(
                &mut StrategicPlanner,
                &mut copy,
                configuration,
                count,
                profile,
            )
            .expect("replay planner prefix");
            assert!(!report.completed_turn);
            assert_eq!(report.stamp, last.stamp);
            let current = copy.snapshot().expect("before action");
            let settler = current
                .units()
                .iter()
                .find(|u| u.id().as_str() == id)
                .expect("ready settler");
            decision = expansion::observe(&mut copy, &current, settler);
            &decision
        } else {
            &*stop
        };
        let moves = prefix
            .iter()
            .filter_map(|frame| military_move(&view, frame))
            .collect::<Vec<_>>();
        stop["decision"] = json!({
            "action": choice, "militaryMoves": moves, "safeExits": latest["safeExits"],
            "underAttack": latest["underAttack"], "nearestPatrol": latest["nearestPatrol"],
        });
    }
    turn.execution
}

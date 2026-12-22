//! Trace each player's own discoveries while choosing a second city.

use core::num::NonZeroU32;
use std::collections::BTreeMap;

use aonw_ai::StrategicPlanner;
use aonw_domain::{AiPlayer, HexCoord, TurnMode, UnitKind, UnitPosture};
use aonw_engine::{ExecutionEvidence, UnitWorkState};
use aonw_local_runtime::{
    AiRuntimeProfile, AiTurnDriver, AiTurnExecution, CommandResult, LocalRuntime,
};
use serde_json::{Value, json};

use super::{
    Opening, STARTER, expansion,
    full_matches::{Finish, Series, play_with_driver},
    starter_order::check_rotations,
};

#[derive(Default)]
struct Survey {
    decisions: BTreeMap<String, Vec<Value>>,
}

// Keep turn settlement separate. A single submit can advance multiple
// units and borders, so its discoveries cannot be credited to one mover.
fn movement_frames<'a>(commands: &'a [CommandResult], mut known: &'a [HexCoord]) -> Vec<Value> {
    let mut trace = Vec::new();
    for frame in commands {
        let after = frame
            .view_patch
            .fog
            .as_ref()
            .map_or(known, |fog| fog.discovered_hexes());
        let motion = match &frame.evidence {
            Some(ExecutionEvidence::UnitMovement(movement)) => Some((movement, None)),
            Some(ExecutionEvidence::WorkerAutomation(work)) => work
                .movement()
                .map(|movement| (movement, Some(work.option().target()))),
            _ => None,
        };
        if let Some((movement, goal)) = motion {
            let at = |h: HexCoord| [h.col(), h.row()];
            let steps = movement
                .steps()
                .iter()
                .map(|step| at(step.coordinate()))
                .collect::<Vec<_>>();
            let revealed = after
                .iter()
                .filter(|h| known.binary_search(h).is_err())
                .map(|&h| at(h))
                .collect::<Vec<_>>();
            trace.push(json!({
                "unit":movement.unit_id().as_str(), "from":at(movement.from()),
                "steps":steps, "before":known.len(), "revealed":revealed, "workerTarget":goal.map(at),
            }));
        }
        known = after;
    }
    trace
}

impl AiTurnDriver for Survey {
    fn play_turn(
        &mut self,
        runtime: &mut LocalRuntime,
        configuration: AiPlayer,
        command_budget: NonZeroU32,
        profile: AiRuntimeProfile,
    ) -> Result<AiTurnExecution, Box<str>> {
        let view = runtime.snapshot().expect("player view");
        let actor = view.recipient_player_id();
        let founder = view.units().iter().find(|unit| {
            unit.owner_player_id() == actor
                && unit.kind() == UnitKind::Settler
                && unit.posture() == UnitPosture::Active
                && unit.movement_units() > 0
                && unit.carried_artifact_id().is_none()
                && unit
                    .owned_details()
                    .is_some_and(|details| details.work() == UnitWorkState::Ready)
        });
        let Some(founder) = founder.filter(|_| {
            view.turn() <= 30
                && view
                    .cities()
                    .iter()
                    .filter(|c| c.owner_player_id() == actor)
                    .count()
                    == 1
        }) else {
            return AiTurnDriver::play_turn(
                &mut StrategicPlanner,
                runtime,
                configuration,
                command_budget,
                profile,
            );
        };
        let mut sample = expansion::observe(runtime, &view, founder);
        let rivals = view
            .units()
            .iter()
            .filter(|u| u.owner_player_id() != actor && u.kind() == UnitKind::Settler)
            .map(|u| json!({"at":[u.col(),u.row()],"movement":u.movement_units()}))
            .collect::<Vec<_>>();
        let observed = runtime
            .advance_ai_turn_observed(
                actor.clone(),
                command_budget,
                profile,
                &mut StrategicPlanner,
            )
            .expect("observe the same AI participant");
        assert_eq!(&observed.recipient_player_id, actor);
        sample["rivals"] = json!(rivals);
        sample["moves"] = json!(movement_frames(
            &observed.commands,
            view.fog().discovered_hexes()
        ));
        self.decisions
            .entry(actor.as_str().to_owned())
            .or_default()
            .push(sample);
        Ok(observed.execution)
    }
}

fn series(opening: Opening, reverse_order: bool) -> Series {
    Series::Paired {
        opening,
        reverse_order,
        swap_countries: false,
    }
}

fn play(offset: u64, opening: Opening, reverse: bool) -> (Finish, Survey) {
    let mut survey = Survey::default();
    let game = play_with_driver(
        STARTER,
        TurnMode::Simultaneous,
        offset,
        series(opening, reverse),
        &mut survey,
    );
    (game, survey)
}

fn report(offset: u64, opening: Opening, reverse: bool) -> Value {
    let (game, survey) = play(offset, opening, reverse);
    json!({
        "seed": game.seed, "swappedStarts": opening == Opening::SwapSeats,
        "secondPlanner": game.last_actor.as_str(), "verifiedCommands": game.verified_commands,
        "turn": game.turn, "winner": game.outcome.winner_player_id().map(aonw_domain::PlayerId::as_str),
        "loss": game.events.first_settler_loss_turn, "capital": game.events.capital_production(),
        "second": game.events.second_city_turn, "third": game.events.third_city_turn,
        "expansion": game.events.third_expansion(), "decisions": survey.decisions
    })
}

#[test]
#[ignore = "mirrored games with a record of what each first expansion settler could see"]
fn compare_scouting() {
    let worlds = 1300..1340;
    check_rotations(STARTER, worlds.clone());
    let mut batches = Vec::new();
    for opening in [Opening::Authored, Opening::SwapSeats] {
        for reverse in [false, true] {
            let offsets = worlds.clone();
            batches.push(std::thread::spawn(move || {
                offsets
                    .map(|offset| report(offset, opening, reverse))
                    .collect::<Vec<_>>()
            }));
        }
    }
    for batch in batches {
        for row in batch.join().expect("games") {
            println!("{row}");
        }
    }
}

#[test]
fn observing_expansion_preserves_command_count_and_outcome() {
    let (observed, survey) = play(500, Opening::Authored, false);
    let plain = super::full_matches::play_match(
        STARTER,
        TurnMode::Simultaneous,
        500,
        series(Opening::Authored, false),
    );
    assert_eq!(observed.initial, plain.initial);
    assert_eq!(observed.turn, plain.turn);
    assert_eq!(
        observed.events.second_city_turn,
        plain.events.second_city_turn
    );
    assert_eq!(observed.outcome, plain.outcome);
    assert_eq!(observed.verified_commands, plain.verified_commands);
    assert_eq!(
        observed.events.third_expansion(),
        plain.events.third_expansion()
    );
    assert_eq!(survey.decisions.len(), 2);
    for turns in survey.decisions.values() {
        assert!(turns.iter().any(|sample| {
            sample["moves"].as_array().expect("moves").iter().any(|m| {
                m["unit"] == sample["unit"] && !m["revealed"].as_array().expect("reveal").is_empty()
            })
        }));
    }
}

//! Trace each player's own discoveries while choosing a second city.

use core::num::NonZeroU32;
use std::collections::BTreeMap;

use aonw_ai::StrategicPlanner;
use aonw_domain::{AiPlayer, CityProductionTarget, HexCoord, TurnMode, UnitKind, UnitPosture};
use aonw_engine::{ExecutionEvidence, UnitWorkState};
use aonw_local_runtime::{
    AiRuntimeProfile, AiTurnDriver, AiTurnExecution, CommandResult, LocalRuntime,
};
use serde_json::{Value, json};

use super::{
    Opening, STARTER, expansion,
    full_matches::{Finish, Series, play_with_driver},
    geography::positions,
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
        sample["trainingWorker"] = json!(
            view.cities()
                .iter()
                .filter_map(|city| city.owned_details()?.production_queue())
                .any(|queue| queue.target() == CityProductionTarget::Unit(UnitKind::Worker))
        );
        sample["hasWorker"] =
            json!(view.units().iter().any(|unit| {
                unit.owner_player_id() == actor && unit.kind() == UnitKind::Worker
            }));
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
    for worlds in [1300..1340, 1400..1440] {
        compare_worlds(&worlds);
    }
}

#[derive(Default)]
struct OrderTotals {
    games: usize,
    north_third: usize,
    south_third: usize,
    losses: usize,
}

impl OrderTotals {
    fn record(&mut self, game: &Value, north: &str, south: &str) {
        let by = |turn: &Value, limit| turn.as_u64().is_some_and(|t| t <= limit);
        self.games += 1;
        self.north_third += usize::from(by(&game["third"][north], 45));
        self.south_third += usize::from(by(&game["third"][south], 45));
        self.losses += usize::from(by(&game["loss"], 60));
    }

    fn summary(&self) -> Value {
        json!({
            "games":self.games, "northThirdBy45":self.north_third,
            "southThirdBy45":self.south_third, "lossBy60":self.losses,
        })
    }
}

fn compare_worlds(worlds: &std::ops::Range<u64>) {
    check_rotations(STARTER, worlds.clone());
    let batches = [Opening::Authored, Opening::SwapSeats].map(|opening| {
        let orders = [false, true].map(|reverse| {
            let offsets = worlds.clone();
            std::thread::spawn(move || {
                offsets
                    .map(|offset| report(offset, opening, reverse))
                    .collect::<Vec<_>>()
            })
        });
        (positions(opening), orders)
    });
    let mut pairs = 0;
    let mut changed = 0;
    let mut north_first = OrderTotals::default();
    let mut south_first = OrderTotals::default();
    for ([north, south], handles) in batches {
        let [a, b] = handles.map(|handle| handle.join().expect("games"));
        assert_eq!(a.len(), b.len());
        for (left, right) in a.into_iter().zip(b) {
            assert_eq!(left["seed"], right["seed"]);
            assert_ne!(left["secondPlanner"], right["secondPlanner"]);
            pairs += 1;
            if left["expansion"][south]["secondCity"] != right["expansion"][south]["secondCity"] {
                changed += 1;
            }
            for game in [left, right] {
                println!("{game}");
                if game["secondPlanner"] == north {
                    south_first.record(&game, north, south);
                } else {
                    assert_eq!(game["secondPlanner"], south);
                    north_first.record(&game, north, south);
                }
            }
        }
    }
    println!(
        "{}",
        json!({
            "pairs":pairs, "southSecondCityChanges":changed,
            "northFirst":north_first.summary(), "southFirst":south_first.summary(),
        })
    );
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

#[test]
fn the_southern_worker_scouts_before_founding_in_both_planning_orders() {
    // In this opening the settler used to pursue a rival when planning
    // second. The worker then chose an already discovered field.
    let mut sites = Vec::new();
    for reverse in [false, true] {
        let game = report(1300, Opening::Authored, reverse);
        let turns = game["decisions"]["player-2"].as_array().expect("opening");
        let (index, movement) = turns
            .iter()
            .enumerate()
            .find_map(|(i, turn)| {
                turn["moves"]
                    .as_array()?
                    .iter()
                    .find(|m| !m["workerTarget"].is_null())
                    .map(|m| (i, m))
            })
            .expect("worker movement");
        assert!(index > 0);
        let previous = &turns[index - 1];
        assert_eq!(previous["trainingWorker"], true);
        assert_eq!(previous["hasWorker"], false);
        assert_eq!(turns[index]["hasWorker"], true);
        assert!(
            !movement["revealed"]
                .as_array()
                .expect("new terrain")
                .is_empty()
        );
        assert!(
            turns[index]["turn"].as_u64().expect("worker turn")
                < game["second"]["player-2"].as_u64().expect("founding turn")
        );
        sites.push(
            game["expansion"]["player-2"]["secondCity"]
                .as_str()
                .expect("second city")
                .to_owned(),
        );
    }
    assert_eq!(sites[0], sites[1]);
}

//! Long-running acceptance cases. Run explicitly with an optimized engine.

use core::num::NonZeroU32;
use std::time::{Duration, Instant};

use aonw_ai::{AiProfile, StrategicAssessment, StrategicPlanner};
use aonw_content::{MapDefinition, RulesetDefinition};
use aonw_domain::{MatchIdentity, MatchRules, PaceProfile, PlayerId, TurnMode, UnitKind};
use aonw_local_runtime::{AiRuntimeProfile, LocalRuntime, TurnCommandRequest};
use serde_json::{Value, json};

use super::{MAPS, ai_match, open_game};

#[test]
#[ignore = "full matches on all five maps"]
fn sequential() {
    run_maps(TurnMode::Sequential, 0, false);
}

#[test]
#[ignore = "full matches on all five maps"]
fn simultaneous() {
    run_maps(TurnMode::Simultaneous, 0, false);
}

#[test]
#[ignore = "full matches with alternate starting positions"]
fn sequential_alternate() {
    run_maps(TurnMode::Sequential, 100, false);
}

#[test]
#[ignore = "full matches with alternate starting positions"]
fn simultaneous_alternate() {
    run_maps(TurnMode::Simultaneous, 100, false);
}

#[test]
#[ignore = "full matches observed by a passing human"]
fn human_observer() {
    run_maps(TurnMode::Sequential, 0, true);
}

fn run_maps(mode: TurnMode, seed_offset: u64, human_first: bool) {
    for (map_id, scenario_id, seats) in MAPS {
        let rules = MatchRules::for_pace_profile(PaceProfile::Normal90);
        let limit = rules.victory().turn_limit().expect("score fallback");
        let identity = ai_match(seats, mode, rules, human_first);
        let (mut runtime, map, seed) = open_game(map_id, scenario_id, &identity, seed_offset);
        let label = format!("{map_id} {mode:?} seed={seed} human={human_first}");
        let mut stats = TurnStats::default();
        let mut verified_commands = 0;
        for round in 1..=limit {
            for participant in identity.participants() {
                if runtime
                    .snapshot()
                    .expect("before actor")
                    .outcome()
                    .is_terminal()
                {
                    break;
                }
                let actor = participant.id();
                if human_first && actor == identity.participants()[0].id() {
                    let view = runtime.snapshot().expect("human view");
                    assert_eq!(view.recipient_player_id(), actor);
                    let result = runtime
                        .end_turn(TurnCommandRequest {
                            expected_revision: view.stamp().revision.get(),
                        })
                        .expect("pass");
                    assert!(result.is_accepted(), "{label} round={round} {result:?}");
                    stats.commands += 1;
                } else {
                    stats.play(&mut runtime, actor, human_first, &label, round);
                }
            }

            let view = runtime.snapshot().expect("round end");
            let terminal = view.outcome().is_terminal();
            // Reopening starts a new journal. Verify the entire current window
            // before a save or before the bounded recorder can evict a segment.
            let pending = stats.commands - verified_commands;
            if terminal || matches!(round, 15 | 90) || pending >= 2_048 {
                verify_replay(&runtime, &map, pending, &label);
                verified_commands = stats.commands;
                if !terminal {
                    restore(&mut runtime, &map);
                }
            }
            if terminal || matches!(round, 1 | 15 | 30 | 90) {
                let players = checkpoint(&mut runtime, &identity);
                println!(
                    "{}",
                    json!({
                        "map": map_id, "mode": format!("{mode:?}"), "seed": seed, "human": human_first,
                        "round": round, "turn": view.turn(), "players": players,
                        "winner": view.outcome().winner_player_id().map(PlayerId::as_str),
                        "condition": format!("{:?}", view.outcome().condition()),
                        "aiTurns": stats.turns, "passOnly": stats.pass_only,
                        "maxCommands": stats.max_commands, "aiMicros": stats.elapsed.as_micros(),
                        "verifiedCommands": verified_commands,
                    })
                );
            }
            if terminal {
                break;
            }
        }

        let final_view = runtime.snapshot().expect("end of match");
        assert!(
            final_view.outcome().is_terminal(),
            "{label} exceeded {limit} rounds"
        );
        assert_eq!(verified_commands, stats.commands, "{label}");
    }
}

fn verify_replay(runtime: &LocalRuntime, map: &MapDefinition, expected: u64, label: &str) {
    let replay = runtime.export_replay_json().expect("replay window");
    let verified = LocalRuntime::verify_replay_json(
        map.clone(),
        RulesetDefinition::standard().clone(),
        &replay,
    )
    .unwrap_or_else(|error| panic!("{label} invalid replay: {error:?}"));
    assert_eq!(
        u64::try_from(verified.entry_count).expect("entry count"),
        expected,
        "{label} missing replay entries"
    );
    assert_eq!(
        verified.final_stamp,
        *runtime.snapshot().expect("replayed view").stamp(),
        "{label}"
    );
}

#[derive(Default)]
struct TurnStats {
    commands: u64,
    turns: u32,
    pass_only: u32,
    max_commands: u32,
    elapsed: Duration,
}

impl TurnStats {
    fn play(
        &mut self,
        runtime: &mut LocalRuntime,
        actor: &PlayerId,
        observed: bool,
        label: &str,
        round: u32,
    ) {
        let budget = NonZeroU32::new(256).expect("Flutter command budget");
        let profile = AiRuntimeProfile::Standard;
        let start = Instant::now();
        let report = if observed {
            runtime
                .advance_ai_turn_observed(actor.clone(), budget, profile, &mut StrategicPlanner)
                .map(|turn| turn.execution)
        } else {
            runtime.advance_ai_turn(actor.clone(), budget, profile, &mut StrategicPlanner)
        }
        .unwrap_or_else(|error| panic!("{label} round={round} {actor}: {error:?}"));
        self.elapsed += start.elapsed();
        assert!(
            report.completed_turn
                || runtime
                    .snapshot()
                    .expect("after AI")
                    .outcome()
                    .is_terminal(),
            "{label} round={round} {actor} incomplete after {} commands",
            report.executed_commands
        );
        self.commands += u64::from(report.executed_commands);
        self.turns += 1;
        self.pass_only += u32::from(report.completed_turn && report.executed_commands == 1);
        self.max_commands = self.max_commands.max(report.executed_commands);
    }
}

fn restore(runtime: &mut LocalRuntime, map: &MapDefinition) {
    let expected = runtime.snapshot().expect("before save");
    let save = runtime.export_save_json().expect("save");
    let mut restored = LocalRuntime::default();
    restored
        .open_save_json(map.clone(), RulesetDefinition::standard().clone(), &save)
        .expect("reopen");
    assert_eq!(restored.snapshot().expect("restored"), expected);
    *runtime = restored;
}

// Count only the current seat's own information. The observer must be restored
// before capturing the next AI turn, including after save/load.
fn checkpoint(runtime: &mut LocalRuntime, identity: &MatchIdentity) -> Vec<Value> {
    let recipient = runtime
        .snapshot()
        .expect("checkpoint")
        .recipient_player_id()
        .clone();
    let mut players = Vec::new();
    for player in identity.participants() {
        runtime
            .handoff_hot_seat_actor(player.id().clone())
            .expect("player view");
        let view = runtime.snapshot().expect("own snapshot");
        let empire = StrategicAssessment::from_snapshot(&view, AiProfile::default()).empire();
        let own = view
            .units()
            .iter()
            .filter(|unit| unit.owner_player_id() == player.id());
        let merchants = own.clone().filter(|unit| unit.kind() == UnitKind::Merchant);
        let routed = merchants
            .clone()
            .filter_map(|unit| unit.owned_details()?.merchant_trade_route());
        players.push(json!({
            "cities": empire.city_count(), "population": empire.population(),
            "units": own.count(), "merchants": merchants.count(), "routedMerchants": routed.count(),
            "military": empire.military_count(), "gold": view.economy().gold(),
            "techs": view.research().completed_technologies().len(),
        }));
    }
    runtime
        .handoff_hot_seat_actor(recipient)
        .expect("restore observer");
    players
}

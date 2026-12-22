//! Long-running acceptance cases. Run explicitly with an optimized engine.

use core::num::NonZeroU32;
use std::time::{Duration, Instant};

use aonw_ai::{AiProfile, StrategicAssessment, StrategicPlanner};
use aonw_content::{MapDefinition, RulesetDefinition};
use aonw_domain::{
    GameOutcome, MatchIdentity, MatchRules, PaceProfile, PlayerId, TurnMode, UnitKind,
};
use aonw_local_runtime::{
    AiRuntimeProfile, AiTurnDriver, LocalRuntime, SessionStamp, TurnCommandRequest,
};
use serde_json::{Value, json};

use super::{MAPS, Opening, ai_match, duel_events::DuelEvents, open_game};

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
#[ignore = "full matches with alternate world seeds"]
fn sequential_alternate() {
    run_maps(TurnMode::Sequential, 100, false);
}

#[test]
#[ignore = "full matches with alternate world seeds"]
fn simultaneous_alternate() {
    run_maps(TurnMode::Simultaneous, 100, false);
}

#[test]
#[ignore = "full matches observed by a passing human"]
fn human_observer() {
    run_maps(TurnMode::Sequential, 0, true);
}

#[derive(Clone, Copy, Debug)]
pub(super) enum Series {
    Standard {
        human_first: bool,
    },
    Paired {
        opening: Opening,
        swap_countries: bool,
        reverse_order: bool,
    },
    Geography {
        opening: Opening,
        reverse_order: bool,
        chart_after: Option<u32>,
        through: u32,
    },
}

impl Series {
    fn setup(self) -> (bool, Opening, bool, bool) {
        match self {
            Self::Standard { human_first } => (human_first, Opening::Authored, false, false),
            Self::Paired {
                opening,
                swap_countries,
                reverse_order,
            } => (false, opening, swap_countries, reverse_order),
            Self::Geography {
                opening,
                reverse_order,
                ..
            } => (false, opening, false, reverse_order),
        }
    }

    pub(super) const fn survey_through(self) -> u32 {
        match self {
            Self::Geography { through, .. } => through,
            _ => 45,
        }
    }
}

pub(super) struct Finish {
    pub(super) initial: SessionStamp,
    pub(super) access: Vec<Value>,
    pub(super) last_actor: PlayerId,
    pub(super) seed: u64,
    pub(super) turn: u32,
    pub(super) outcome: GameOutcome,
    pub(super) events: DuelEvents,
    pub(super) consolidation: Value,
    pub(super) verified_commands: u64,
}

fn run_maps(mode: TurnMode, seed_offset: u64, human_first: bool) {
    for map in MAPS {
        play_match(map, mode, seed_offset, Series::Standard { human_first });
    }
}

pub(super) fn play_match(
    map: (&str, &str, usize),
    mode: TurnMode,
    seed_offset: u64,
    series: Series,
) -> Finish {
    play_with_driver(map, mode, seed_offset, series, &mut StrategicPlanner)
}

pub(super) fn play_with_driver(
    (map_id, scenario_id, seat_count): (&str, &str, usize),
    mode: TurnMode,
    seed_offset: u64,
    series: Series,
    driver: &mut dyn AiTurnDriver,
) -> Finish {
    let (human_first, opening, swap_countries, reverse_order) = series.setup();
    if !matches!(series, Series::Standard { .. }) {
        assert_eq!(mode, TurnMode::Simultaneous);
    }
    let mut access = Vec::new();
    let mut history = super::consolidation::History::default();
    let mut events = DuelEvents::default();
    let rules = MatchRules::for_pace_profile(PaceProfile::Normal90);
    let limit = rules.victory().turn_limit().expect("score fallback");
    let identity = ai_match(seat_count, mode, rules, human_first, swap_countries);
    let (mut runtime, map, seed) = open_game(map_id, scenario_id, &identity, seed_offset, opening);
    let initial = *runtime.snapshot().expect("initial position").stamp();
    let mut actors: Vec<_> = identity
        .participants()
        .iter()
        .map(aonw_domain::Participant::id)
        .collect();
    if reverse_order {
        actors.reverse();
    }
    let label = format!("{map_id} {mode:?} seed={seed} {series:?}");
    let mut stats = TurnStats::default();
    let mut verified_commands = 0;
    for round in 1..=limit {
        stats.play_round(&mut runtime, &actors, human_first, &label, round, driver);
        let view = runtime.snapshot().expect("round end");
        if matches!(series, Series::Paired { .. }) {
            history.record(&runtime, &actors, &events);
        }
        let terminal = view.outcome().is_terminal();
        // Reopening starts a new journal. Verify the entire current window
        // before a save or before the bounded recorder can evict a segment.
        let pending = stats.commands - verified_commands;
        let chart = if let Series::Geography { chart_after, .. } = series {
            if round <= series.survey_through() {
                super::geography::record_access(&mut access, &runtime, &map, opening, round);
            }
            chart_after == Some(round)
        } else {
            false
        };
        if chart || terminal || matches!(round, 15 | 90) || pending >= 2_048 {
            let replay = verify_replay(&runtime, &map, pending, &label);
            if !matches!(series, Series::Standard { .. }) {
                events.record(&replay);
            }
            verified_commands = stats.commands;
            if chart {
                assert!(!terminal, "{label}");
                assert_eq!(super::geography::second_round(&events), Some(round));
                super::geography::discover_map(&mut runtime, &map);
            } else if !terminal {
                restore(&mut runtime, &map);
            }
        }
        if matches!(series, Series::Standard { .. })
            && (terminal || matches!(round, 1 | 15 | 30 | 90))
        {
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
    Finish {
        initial,
        access,
        last_actor: (*actors.last().expect("participants")).clone(),
        seed,
        turn: final_view.turn(),
        outcome: final_view.outcome().clone(),
        consolidation: history.report(&events),
        events,
        verified_commands,
    }
}

fn verify_replay(
    runtime: &LocalRuntime,
    map: &MapDefinition,
    expected: u64,
    label: &str,
) -> String {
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
    replay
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
    fn play_round(
        &mut self,
        runtime: &mut LocalRuntime,
        actors: &[&PlayerId],
        human_first: bool,
        label: &str,
        round: u32,
        driver: &mut dyn AiTurnDriver,
    ) {
        for &actor in actors {
            if runtime
                .snapshot()
                .expect("before actor")
                .outcome()
                .is_terminal()
            {
                break;
            }
            if human_first && actor == actors[0] {
                let view = runtime.snapshot().expect("human view");
                assert_eq!(view.recipient_player_id(), actor);
                let result = runtime
                    .end_turn(TurnCommandRequest {
                        expected_revision: view.stamp().revision.get(),
                    })
                    .expect("pass");
                assert!(result.is_accepted(), "{label} round={round} {result:?}");
                self.commands += 1;
            } else {
                self.play(runtime, actor, human_first, label, round, driver);
            }
        }
    }

    fn play(
        &mut self,
        runtime: &mut LocalRuntime,
        actor: &PlayerId,
        observed: bool,
        label: &str,
        round: u32,
        driver: &mut dyn AiTurnDriver,
    ) {
        let budget = NonZeroU32::new(256).expect("Flutter command budget");
        let profile = AiRuntimeProfile::Standard;
        let start = Instant::now();
        let report = if observed {
            runtime
                .advance_ai_turn_observed(actor.clone(), budget, profile, driver)
                .map(|turn| turn.execution)
        } else {
            runtime.advance_ai_turn(actor.clone(), budget, profile, driver)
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
        let links = routed
            .clone()
            .map(|view| {
                let route = view.route();
                let from = route.origin_city_id();
                let to = route.destination_city_id();
                (from.min(to), from.max(to))
            })
            .collect::<std::collections::BTreeSet<_>>();
        players.push(json!({
            "cities": empire.city_count(), "population": empire.population(),
            "units": own.count(), "merchants": merchants.count(), "routedMerchants": routed.count(),
            "tradeLinks": links.len(),
            "resourceAgreements": view.diplomacy().resource_trade_agreements().len(),
            "uniqueArtifacts": view.victory().own_cultural().unique_stored_artifacts(),
            "military": empire.military_count(), "gold": view.economy().gold(),
            "techs": view.research().completed_technologies().len(),
        }));
    }
    runtime
        .handoff_hot_seat_actor(recipient)
        .expect("restore observer");
    players
}

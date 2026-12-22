//! Paired Starter duels with the same live sight and different initial discoveries.

use core::num::NonZeroU32;
use std::collections::{BTreeMap, BTreeSet, btree_map::Entry};

use aonw_ai::StrategicPlanner;
use aonw_content::MapDefinition;
use aonw_domain::{
    AiPlayer, FogOfWarState, GameState, HexCoord, MatchIdentity, MatchRules, PaceProfile,
    PlayerFogState, PlayerId, TurnMode, UnitId, UnitKind, UnitPosture,
};
use aonw_engine::UnitWorkState;
use aonw_local_runtime::{
    AiRuntimeProfile, AiTurnDriver, AiTurnExecution, LocalRuntime, SessionStamp,
};
use serde_json::{Value, json};

use super::{
    Opening, STARTER, ai_match,
    full_matches::{Finish, Series, play_with_driver},
    open_game,
};

// These coordinates belong only to the fixed, authored Starter opening.
const SITE: HexCoord = HexCoord::new(5, 1);
const CAPITAL: HexCoord = HexCoord::new(2, 1);

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub(super) enum Area {
    WholeMap,
    SiteRing,
    EnemyCapital,
    RingAndCapital,
}

// Chart terrain once. Fog, current sight, diplomacy and normal exploration stay enabled.
pub(super) fn chart(
    state: &GameState,
    map: &MapDefinition,
    players: &[&str],
    area: Area,
) -> GameState {
    let views = state.fog_of_war().players().iter().map(|fog| {
        if !players.contains(&fog.player_id().as_str()) {
            return fog.clone();
        }
        let mut known = fog
            .discovered_hexes()
            .iter()
            .copied()
            .collect::<BTreeSet<_>>();
        match area {
            Area::WholeMap => known.extend(
                map.tiles()
                    .iter()
                    .map(aonw_content::TileDefinition::coordinate),
            ),
            Area::SiteRing => known.extend(SITE.neighbors()),
            Area::EnemyCapital => {
                known.insert(CAPITAL);
            }
            Area::RingAndCapital => {
                known.extend(SITE.neighbors());
                known.insert(CAPITAL);
            }
        }
        PlayerFogState::new(
            fog.player_id().clone(),
            known,
            fog.visible_hexes().iter().copied(),
        )
    });
    let fog = FogOfWarState::try_new(views).expect("one entry per seat");
    let charted = state
        .clone()
        .into_started_match(
            state.match_lifecycle().clone(),
            fog,
            state.diplomacy().clone(),
        )
        .expect("charted opening");
    // All map generation and seat assignment must precede the intervention.
    assert_eq!(charted.economy(), state.economy());
    assert_eq!(charted.artifacts(), state.artifacts());
    assert_eq!(charted.units(), state.units());
    assert_eq!(charted.match_lifecycle(), state.match_lifecycle());
    charted
}

#[derive(Default)]
struct Survey {
    threats: super::priorities::Threats,
    relief: Option<super::relief::Survey>,
    deployments: super::initiative::Deployments,
    starting_settlers: BTreeSet<UnitId>,
    by_seat: BTreeMap<String, Option<Value>>,
    trace_through: Option<u32>,
}

impl AiTurnDriver for Survey {
    fn play_turn(
        &mut self,
        runtime: &mut LocalRuntime,
        configuration: AiPlayer,
        command_budget: NonZeroU32,
        runtime_profile: AiRuntimeProfile,
    ) -> Result<AiTurnExecution, Box<str>> {
        let result = if let Some(stops) = self.observe(runtime) {
            super::exits::play(
                runtime,
                configuration,
                command_budget,
                runtime_profile,
                stops,
            )
        } else {
            AiTurnDriver::play_turn(
                &mut StrategicPlanner,
                runtime,
                configuration,
                command_budget,
                runtime_profile,
            )?
        };
        if self.trace_through.is_some() {
            let view = runtime.snapshot().expect("after submission");
            if let Some(Some(sample)) = self.by_seat.get_mut(view.recipient_player_id().as_str()) {
                super::expansion::observe_pending(&view, sample);
            }
        }
        Ok(result)
    }
}

impl Survey {
    fn observe(&mut self, runtime: &mut LocalRuntime) -> Option<&mut [Value]> {
        let view = runtime.snapshot().expect("planner's view");
        self.threats.observe(&view);
        if let Some(relief) = &mut self.relief {
            relief.observe(runtime, &view);
        }
        if self.trace_through.is_none()
            && self.by_seat.len() == 2
            && self.by_seat.values().all(Option::is_some)
        {
            return None;
        }
        self.trace_through = self.trace_through.filter(|&limit| view.turn() <= limit);
        if self.trace_through.is_some_and(|limit| limit >= 45) {
            self.deployments.observe(runtime, &view);
        }
        let actor = view.recipient_player_id();
        let settlers = view
            .units()
            .iter()
            .filter(|unit| unit.owner_player_id() == actor && unit.kind() == UnitKind::Settler);
        let sample = match self.by_seat.entry(actor.as_str().to_owned()) {
            Entry::Occupied(entry) => entry.into_mut(),
            Entry::Vacant(entry) => {
                // Remember the scenario units even if a capital is founded late.
                self.starting_settlers
                    .extend(settlers.map(|unit| unit.id().clone()));
                entry.insert(None);
                return None;
            }
        };
        if sample.is_some() && self.trace_through.is_none() {
            return None;
        }
        let mut count = 0;
        for unit in settlers.filter(|unit| {
            !self.starting_settlers.contains(unit.id())
                && unit.posture() == UnitPosture::Active
                && unit.movement_units() > 0
                && unit.carried_artifact_id().is_none()
                && unit
                    .owned_details()
                    .is_some_and(|details| details.work() == UnitWorkState::Ready)
        }) {
            let first =
                sample.get_or_insert_with(|| super::expansion::options(runtime, &view, unit));
            if self.trace_through.is_none() {
                break;
            }
            if first["stops"].is_null() {
                first["stops"] = json!([]);
            }
            let stop = super::expansion::observe(runtime, &view, unit);
            first["stops"].as_array_mut().expect("stop list").push(stop);
            count += 1;
        }
        if count == 0
            || view
                .cities()
                .iter()
                .filter(|c| c.owner_player_id() == actor)
                .count()
                != 2
        {
            return None;
        }
        let stops = sample.as_mut()?["stops"].as_array_mut()?;
        let start = stops.len() - count;
        Some(&mut stops[start..])
    }
}

type Trial = (&'static [&'static str], Area);

const TRIALS: [Trial; 7] = [
    (&[], Area::WholeMap),
    (&["player-1"], Area::WholeMap),
    (&["player-2"], Area::WholeMap),
    (&["player-1", "player-2"], Area::WholeMap),
    (&["player-2"], Area::SiteRing),
    (&["player-2"], Area::EnemyCapital),
    (&["player-2"], Area::RingAndCapital),
];

fn opening((players, area): Trial) -> Opening {
    if players.is_empty() {
        Opening::Authored
    } else {
        Opening::Charted(players, area)
    }
}

// Keep the readiness sample separate from actual moves and production events.
// A new unit may be lost before its owner's next turn.
pub(super) fn survey_duel(
    map: (&str, &str, usize),
    offset: u64,
    series: Series,
    trace_stops: bool,
) -> (Finish, Value) {
    let mut survey = Survey {
        relief: trace_stops.then(super::relief::Survey::default),
        trace_through: trace_stops.then_some(series.survey_through()),
        ..Survey::default()
    };
    let mut game = play_with_driver(map, TurnMode::Simultaneous, offset, series, &mut survey);
    game.events.deployments = survey.deployments;
    game.events.priorities = game.events.outcomes.report(&survey.threats);
    if let Some(relief) = survey.relief {
        relief.attach(&mut game.consolidation);
    }
    assert_eq!(survey.by_seat.len(), 2);
    if trace_stops {
        for (seat, sample) in &mut survey.by_seat {
            if let Some(sample) = sample {
                super::expansion::split_stops(
                    sample,
                    game.events.second_city_turn.get(seat).copied(),
                    game.events.third_city_turn.get(seat).copied(),
                );
            }
        }
    }
    (game, json!(survey.by_seat))
}

fn run_batch(trial: Trial, reverse_order: bool) -> Vec<(SessionStamp, Value)> {
    let series = Series::Paired {
        opening: opening(trial),
        swap_countries: false,
        reverse_order,
    };
    (0..10)
        .map(|offset| {
            let (game, settlers) = survey_duel(STARTER, offset, series, false);
            let row = json!({
                "seed": game.seed, "chartedPlayers": trial.0, "chartArea": format!("{:?}", trial.1),
                "secondPlanner": game.last_actor.as_str(), "settlers": settlers,
                "capitalProduction": game.events.capital_production(),
                "firstAttackTurn": game.events.first_attack_turn,
                "firstAttackKilledSettler": game.events.first_attack_killed_settler,
                "settlerDepartures": game.events.departures,
                "firstSettlerLossTurn": game.events.first_settler_loss_turn,
                "firstSettlerLossOwner": game.events.first_settler_loss_owner,
                "settlerLossTurns": game.events.settler_loss_turns,
                "secondFoundingOrder": game.events.second_founding_order,
                "interruptedFounders": game.events.interrupted_founders,
                "secondCityTurn": game.events.second_city_turn,
                "winner": game.outcome.winner_player_id().map(PlayerId::as_str),
                "verifiedCommands": game.verified_commands,
            });
            (game.initial, row)
        })
        .collect()
}

fn compare_orders(trial: Trial) -> Vec<Value> {
    let [forward, reverse] = [false, true].map(|order| run_batch(trial, order));
    forward
        .into_iter()
        .zip(reverse)
        .flat_map(|((start_a, a), (start_b, b))| {
            assert_eq!(start_a, start_b);
            assert_eq!(a["seed"], b["seed"]);
            assert_ne!(a["secondPlanner"], b["secondPlanner"]);
            [a, b]
        })
        .collect()
}

#[test]
#[ignore = "140 Starter duels with whole-map and local discovery varied independently"]
fn compare_discovery() {
    // At most four parallel games. Print all seven settings together per seed and order.
    let mut results = Vec::new();
    for group in TRIALS.chunks(4) {
        let batches = group
            .iter()
            .map(|&trial| std::thread::spawn(move || compare_orders(trial)))
            .collect::<Vec<_>>();
        results.extend(
            batches
                .into_iter()
                .map(|games| games.join().expect("visibility duels")),
        );
    }
    for (index, original) in results[0].iter().enumerate() {
        for batch in &results {
            let row = &batch[index];
            assert_eq!(original["seed"], row["seed"]);
            assert_eq!(original["secondPlanner"], row["secondPlanner"]);
            println!("{row}");
        }
    }
}

fn duel() -> MatchIdentity {
    ai_match(
        2,
        TurnMode::Simultaneous,
        MatchRules::for_pace_profile(PaceProfile::Normal90),
        false,
        false,
    )
}

#[test]
fn charting_changes_discovery_but_keeps_live_sight() {
    let identity = duel();
    let open = |opening| open_game(STARTER.0, STARTER.1, &identity, 0, opening);
    let (mut original, map, seed) = open(Opening::Authored);
    for &(players, area) in &TRIALS[1..] {
        let (mut charted, _, other_seed) = open(opening((players, area)));
        assert_eq!(seed, other_seed);
        for seat in identity.participants() {
            original
                .handoff_hot_seat_actor(seat.id().clone())
                .expect("original view");
            charted
                .handoff_hot_seat_actor(seat.id().clone())
                .expect("charted view");
            let a = original.snapshot().expect("original");
            let b = charted.snapshot().expect("charted");
            assert!(a.fog().enabled() && b.fog().enabled());
            assert_eq!(a.fog().visible_hexes(), b.fog().visible_hexes());
            assert_eq!(a.units(), b.units());
            assert!(a.fog().discovered_hexes().len() < map.tiles().len());
            if !players.contains(&seat.id().as_str()) {
                assert_eq!(a.fog(), b.fog());
                continue;
            }
            let known = b.fog().discovered_hexes();
            let extra = match area {
                Area::WholeMap => map.tiles().len() - a.fog().discovered_hexes().len(),
                Area::SiteRing => 4,
                Area::EnemyCapital => 1,
                Area::RingAndCapital => 5,
            };
            assert_eq!(known.len(), a.fog().discovered_hexes().len() + extra);
            assert_eq!(known.contains(&CAPITAL), area != Area::SiteRing);
            assert_eq!(
                SITE.neighbors().all(|hex| known.contains(&hex)),
                area != Area::EnemyCapital
            );
        }
    }
}

#[test]
fn survey_skips_the_initial_settler_and_records_the_first_ready_turn_once() {
    let identity = duel();
    let (mut runtime, _, _) = open_game(STARTER.0, STARTER.1, &identity, 0, Opening::Authored);
    let mut survey = Survey::default();
    let budget = NonZeroU32::new(256).expect("Flutter command budget");
    for turn in 1..=18 {
        for seat in identity.participants() {
            runtime
                .advance_ai_turn(
                    seat.id().clone(),
                    budget,
                    AiRuntimeProfile::Standard,
                    &mut survey,
                )
                .expect("complete opening turn");
        }
        if turn == 12 {
            assert_eq!(survey.by_seat.len(), 2);
            assert!(survey.by_seat.values().all(Option::is_none));
        }
    }
    let first = survey.by_seat["player-1"]
        .as_ref()
        .expect("additional settler");
    assert_eq!(first["turn"], 13);
    assert_eq!(first["reachableSites"], json!([]));
    let sample = survey.by_seat["player-2"]
        .as_ref()
        .expect("additional settler");
    assert_eq!(sample["turn"], 14);
    assert_eq!(sample["unthreatenedSites"], json!([[5, 1], [6, 2]]));
    assert_eq!(sample["unthreatenedFullRingSites"], json!([]));
}

#[test]
fn tracing_expansion_preserves_the_commands_and_readiness_sample() {
    let identity = duel();
    let run = |trace_stops: bool| {
        let (mut runtime, _, _) =
            open_game(STARTER.0, STARTER.1, &identity, 502, Opening::Authored);
        let mut survey = Survey {
            trace_through: trace_stops.then_some(45),
            ..Survey::default()
        };
        for _ in 0..45 {
            for seat in identity.participants() {
                runtime
                    .advance_ai_turn(
                        seat.id().clone(),
                        NonZeroU32::new(256).expect("Flutter command budget"),
                        AiRuntimeProfile::Standard,
                        &mut survey,
                    )
                    .expect("complete opening turn");
            }
        }
        let sample = survey
            .by_seat
            .remove("player-2")
            .flatten()
            .expect("ready settler");
        let pending =
            survey.by_seat["player-1"].as_ref().expect("first planner")["pending"].clone();
        (
            runtime.export_replay_json().expect("replay"),
            sample,
            pending,
        )
    };
    let (baseline, first, absent) = run(false);
    let (traced, mut sample, pending) = run(true);
    assert!(absent.is_null());
    assert_eq!(pending["turn"], 18);
    assert_eq!(pending["at"], json!([5, 1]));
    assert!(pending["visibleEnemies"].is_array());
    assert!(sample["pending"].is_null());
    assert_eq!(baseline, traced);
    let stops = sample
        .as_object_mut()
        .expect("sample")
        .remove("stops")
        .expect("trace");
    assert_eq!(first, sample);
    assert_eq!(stops[0]["turn"], 14);
    assert_eq!(stops[0]["at"], sample["origin"]);
    assert_eq!(stops[0]["canFound"], false);
    assert_eq!(stops[0]["visibleSites"], 2);
    assert_eq!(stops[0]["blockedSites"], 0);
    assert_eq!(stops[1]["turn"], 15);
}

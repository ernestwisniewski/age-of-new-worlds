//! Compare orders on identical openings without imposing a win-rate target.

use core::ops::Range;
use std::collections::BTreeMap;

use aonw_content::RulesetDefinition;
use aonw_domain::{MatchRules, PaceProfile, PlayerCountry, PlayerId, TurnMode};
use serde_json::json;

use super::{
    DRAVONIA, Opening, STARTER, ai_match,
    full_matches::{Finish, Series},
    load_scenario,
    settler_visibility::survey_duel,
};

#[path = "starter_order/departure.rs"]
mod departure;
#[path = "starter_order/routing.rs"]
mod routing;

const EXPANSION_WORLDS: [Range<u64>; 2] = [500..540, 540..580];
const CAPITAL_WORLDS: Range<u64> = 400..440;
const ROTATION: Range<u64> = 0..5;
const VALIDATION: Range<u64> = 20..30;
const EXTRA_WORLDS: [Range<u64>; 2] = [30..70, 200..240];

#[test]
#[ignore = "track the first two turns of new settlers on eighty mirrored Starter worlds"]
fn expansion_departure() {
    for worlds in [1900..1940, 2000..2040] {
        check_rotations(STARTER, worlds.clone());
        compare_orders(STARTER, Opening::SwapSeats, worlds, &[false], true);
    }
}

#[test]
#[ignore = "trace production and third city approaches on forty additional Starter worlds"]
fn expansion_balance() {
    let worlds = 900..940;
    check_rotations(STARTER, worlds.clone());
    compare_orders(STARTER, Opening::SwapSeats, worlds, &[false], true);
}

#[test]
#[ignore = "compare initiative and settler casualties on two sets of forty Starter worlds"]
fn settler_defense() {
    // Keep the worlds used to compare policies separate from the confirmation set.
    for worlds in [700..740, 800..840] {
        check_rotations(STARTER, worlds.clone());
        compare_orders(STARTER, Opening::SwapSeats, worlds, &[false], true);
    }
}

#[test]
#[ignore = "trace pending founding orders on forty fresh Starter worlds"]
fn founder_protection() {
    let worlds = 600..640;
    check_rotations(STARTER, worlds.clone());
    compare_orders(STARTER, Opening::SwapSeats, worlds, &[false], true);
}

#[test]
#[ignore = "trace expansion under ordinary fog on eighty additional Starter worlds"]
fn expansion_safety() {
    for worlds in EXPANSION_WORLDS {
        check_rotations(STARTER, worlds.clone());
        compare_orders(STARTER, Opening::SwapSeats, worlds, &[false], true);
    }
}

#[test]
#[ignore = "160 Starter duels on fresh worlds with city production and settler readiness"]
fn capital_openings() {
    check_rotations(STARTER, CAPITAL_WORLDS);
    compare_orders(STARTER, Opening::SwapSeats, CAPITAL_WORLDS, &[false], false);
}

#[test]
#[ignore = "320 Starter duels with fixed countries and independent position and turn order"]
fn starter_openings() {
    for worlds in EXTRA_WORLDS {
        check_rotations(STARTER, worlds.clone());
        compare_orders(STARTER, Opening::SwapSeats, worlds, &[false], false);
    }
}

#[test]
#[ignore = "80 simultaneous Starter matches with mirrored starting positions"]
fn paired_turn_order() {
    compare_orders(STARTER, Opening::SwapCoordinates, 0..20, &[false], false);
}

#[test]
#[ignore = "80 simultaneous duels with independent seat, country and planning order changes"]
fn rotated_duels() {
    for map in [STARTER, DRAVONIA] {
        check_rotations(map, ROTATION);
        compare_orders(map, Opening::SwapSeats, ROTATION, &[false, true], false);
    }
}

#[test]
#[ignore = "80 simultaneous duels on fresh worlds with fixed countries"]
fn validation_duels() {
    for map in [STARTER, DRAVONIA] {
        check_rotations(map, VALIDATION);
        compare_orders(map, Opening::SwapSeats, VALIDATION, &[false], false);
    }
}

pub(super) fn compare_orders(
    (map_id, scenario_id, _): (&'static str, &'static str, usize),
    swapped: Opening,
    seeds: Range<u64>,
    country_swaps: &[bool],
    trace_stops: bool,
) {
    // Limit the roster to the first two seats even on four-seat maps.
    let duel = (map_id, scenario_id, 2);
    let mut totals = Totals::default();
    let mut later = [ThirdCity::default(), ThirdCity::default()];
    let rotation = swapped == Opening::SwapSeats;
    for &swap_countries in country_swaps {
        // Four independent batches keep the simulation bounded and the output ordered.
        let batches = [Opening::Authored, swapped].map(|opening| {
            [false, true].map(|reverse_order| {
                let offsets = seeds.clone();
                std::thread::spawn(move || {
                    let series = Series::Paired {
                        opening,
                        swap_countries,
                        reverse_order,
                    };
                    offsets
                        .map(|offset| survey_duel(duel, offset, series, trace_stops))
                        .collect::<Vec<_>>()
                })
            })
        });
        for (swap_starts, batch) in [false, true].into_iter().zip(batches) {
            let [forward, reverse] = batch.map(|games| games.join().expect("duel simulation"));
            for ((a, sites_a), (b, sites_b)) in forward.iter().zip(&reverse) {
                assert_eq!(a.seed, b.seed);
                assert_eq!(a.initial, b.initial, "{map_id} seed {}", a.seed);
                assert_eq!(a.last_actor.as_str(), "player-2");
                assert_eq!(b.last_actor.as_str(), "player-1");
                totals.pairs += 1;
                // Draws can change a result without either planning slot winning twice.
                if let (Some(first), Some(reverse)) =
                    (a.outcome.winner_player_id(), b.outcome.winner_player_id())
                {
                    totals.first_wins_both +=
                        u32::from(first != &a.last_actor && reverse != &b.last_actor);
                    totals.last_wins_both +=
                        u32::from(first == &a.last_actor && reverse == &b.last_actor);
                }
                totals.departure_changes += u32::from(a.events.departures != b.events.departures);
                totals.second_city_changes +=
                    u32::from(a.events.second_city_turn != b.events.second_city_turn);
                totals.winner_changes +=
                    u32::from(a.outcome.winner_player_id() != b.outcome.winner_player_id());
                for (game, settlers) in [(a, sites_a), (b, sites_b)] {
                    let mut row = totals.record(game, swap_starts, swap_countries);
                    if trace_stops {
                        row["newSettlers"] = game.events.departures_after_second_city(settlers);
                        for (index, player) in ["player-1", "player-2"].into_iter().enumerate() {
                            let position = if swap_starts { 1 - index } else { index };
                            later[position].record(
                                game,
                                player,
                                &settlers[player]["thirdStops"],
                                &row["newSettlers"][player],
                            );
                        }
                    }
                    row["settlers"] = settlers.clone();
                    if rotation {
                        row["map"] = map_id.into();
                        row["swappedCountries"] = swap_countries.into();
                    }
                    println!("{row}");
                }
            }
        }
    }
    let mut summary = json!({
        "pairs": totals.pairs, "winnerChanges": totals.winner_changes,
        "firstPlannerWinsBoth": totals.first_wins_both, "lastPlannerWinsBoth": totals.last_wins_both,
        "firstWins": totals.pairs * 2 - totals.second_wins - totals.draws,
        "settlerDepartureChanges": totals.departure_changes,
        "secondCityTurnChanges": totals.second_city_changes,
        "workerFinishGaps": totals.worker_gaps, "settlerFinishGaps": totals.settler_gaps,
        "settlerLossByTurn30": totals.early_losses,
        "secondAttacksFirst": totals.second_attacks_first, "secondWins": totals.second_wins,
        "noAttacks": totals.no_attacks, "draws": totals.draws, "verifiedCommands": totals.commands,
    });
    if trace_stops {
        summary["thirdCityByStart"] = json!({
            "first": later[0].report(),
            "second": later[1].report(),
        });
    }
    if rotation {
        summary["map"] = map_id.into();
        summary["firstStartByPlanningOrder"] = json!({
            "first": totals.first_start[0].report(),
            "second": totals.first_start[1].report(),
        });
        summary["firstStartWins"] = totals.first_start_wins.into();
        summary["firstStartAttacksFirst"] = totals.first_start_attacks_first.into();
        summary["polandWins"] = totals.poland_wins.into();
        summary["polandAttacksFirst"] = totals.poland_attacks_first.into();
    }
    println!("{summary}");
}

// Count games per starting position. A replacement settler and repeated
// visits to a site should not multiply the number of openings.
#[derive(Default)]
struct ThirdCity {
    ready: u32,
    known: u32,
    reachable: u32,
    returns: u32,
    routing: routing::Returns,
    departures: [departure::Departures; 2],
    consolidation: [super::consolidation::Totals; 2],
    founded: u32,
    lost: u32,
}

impl ThirdCity {
    fn record(
        &mut self,
        game: &Finish,
        player: &str,
        stops: &serde_json::Value,
        recruit: &serde_json::Value,
    ) {
        let order = usize::from(game.last_actor.as_str() == player);
        self.departures[order].record(recruit, stops);
        self.consolidation[order].record(&game.consolidation[player]);
        let by_turn_45 = |turn: Option<&u64>| u32::from(turn.is_some_and(|&n| n <= 45));
        self.founded += by_turn_45(game.events.third_city_turn.get(player));
        self.lost += by_turn_45(game.events.settler_loss_turns.get(player));
        let Some(stops) = stops.as_array() else {
            return;
        };
        self.ready += u32::from(!stops.is_empty());
        self.known += u32::from(stops.iter().any(|stop| {
            stop["candidates"]
                .as_array()
                .is_some_and(|sites| !sites.is_empty())
        }));
        self.reachable += u32::from(stops.iter().any(|stop| {
            stop["visibleSites"].as_u64().expect("visible sites")
                > stop["blockedSites"].as_u64().expect("blocked sites")
        }));
        self.returns += u32::from(stops.windows(3).any(backtrack));
        self.routing.record(stops);
    }

    fn report(&self) -> serde_json::Value {
        json!({
            "readyByTurn45": self.ready,
            "knownSiteByTurn45": self.known,
            "safeReachableSiteByTurn45": self.reachable,
            "backtrackedByTurn45": self.returns,
            "returnsByTurn45": self.routing.report(),
            "newSettlersByPlanningOrder": {
                "first": self.departures[0].report(), "second":self.departures[1].report(),
            },
            "consolidationByPlanningOrder": {
                "first": self.consolidation[0].report(), "second":self.consolidation[1].report(),
            },
            "thirdCityByTurn45": self.founded,
            "settlerLossByTurn45": self.lost,
        })
    }
}

fn backtrack(stops: &[serde_json::Value]) -> bool {
    let first = &stops[0];
    let start = first["turn"].as_u64().expect("turn");
    first["at"] == stops[2]["at"]
        && first["at"] != stops[1]["at"]
        && stops.iter().zip(start..).all(|(stop, turn)| {
            stop["unit"] == first["unit"]
                && stop["turn"] == turn
                && stop["discovered"] == first["discovered"]
                && stop["candidates"].as_array().is_some_and(Vec::is_empty)
        })
}

#[test]
fn backtracking_requires_the_same_settler_on_consecutive_turns_without_discovery() {
    let stop = |turn, col| {
        json!({
            "unit":"s","turn":turn,"at":[col,1],"discovered":18,"candidates":[],
        })
    };
    let stops = [stop(30, 2), stop(31, 3), stop(32, 2)];
    assert!(backtrack(&stops));
    for (field, value) in [
        ("unit", json!("replacement")),
        ("turn", json!(33)),
        ("discovered", json!(19)),
        ("candidates", json!([{"at":[5,1]}])),
        ("at", json!([3, 1])),
    ] {
        let mut changed = stops.clone();
        changed[2][field] = value;
        assert!(!backtrack(&changed), "{field}");
    }
}

#[derive(Default)]
struct Expansion {
    outcomes: routing::Outcomes,
    orders: u32,
    cities: u32,
    losses: u32,
    losses_by_second_city: u32,
    interrupted: u32,
}

impl Expansion {
    fn record(&mut self, game: &Finish, player: &str) {
        let early = |turn: Option<&u64>| u32::from(turn.is_some_and(|&n| n <= 30));
        self.outcomes.record(game, player);
        self.orders += early(game.events.second_founding_order.get(player));
        let city = game.events.second_city_turn.get(player);
        let loss = game.events.settler_loss_turns.get(player);
        self.cities += early(city);
        self.losses += early(loss);
        self.losses_by_second_city +=
            early(loss.filter(|turn| city.is_none_or(|end| *turn <= end)));
        self.interrupted += early(game.events.interrupted_founders.get(player));
    }

    fn report(&self) -> serde_json::Value {
        json!({
            "outcomes": self.outcomes.report(),
            "secondOrderByTurn30": self.orders,
            "secondCityByTurn30": self.cities,
            "settlerLossByTurn30": self.losses,
            "settlerLossByTurn30BeforeOrOnSecondCity": self.losses_by_second_city,
            "foundingInterruptedByTurn30": self.interrupted,
        })
    }
}

#[derive(Default)]
struct Totals {
    first_start: [Expansion; 2],
    pairs: u32,
    winner_changes: u32,
    first_wins_both: u32,
    last_wins_both: u32,
    departure_changes: u32,
    second_city_changes: u32,
    worker_gaps: BTreeMap<u64, u32>,
    settler_gaps: BTreeMap<u64, u32>,
    early_losses: u32,
    second_attacks_first: u32,
    second_wins: u32,
    no_attacks: u32,
    draws: u32,
    commands: u64,
    first_start_wins: u32,
    first_start_attacks_first: u32,
    poland_wins: u32,
    poland_attacks_first: u32,
}

impl Totals {
    fn record(
        &mut self,
        game: &Finish,
        swap_starts: bool,
        swap_countries: bool,
    ) -> serde_json::Value {
        let second = game.last_actor.as_str();
        let winner = game.outcome.winner_player_id().map(PlayerId::as_str);
        let attacker = game.events.first_attacker.as_deref();
        let first_start = if swap_starts { "player-2" } else { "player-1" };
        let poland = if swap_countries {
            "player-2"
        } else {
            "player-1"
        };
        self.first_start[usize::from(first_start == second)].record(game, first_start);
        let (worker, settler) = game.events.completion_gaps();
        if let Some(gap) = worker {
            *self.worker_gaps.entry(gap).or_default() += 1;
        }
        if let Some(gap) = settler {
            *self.settler_gaps.entry(gap).or_default() += 1;
        }
        self.early_losses +=
            u32::from(game.events.first_settler_loss_turn.is_some_and(|t| t <= 30));
        self.commands += game.verified_commands;
        self.second_attacks_first += u32::from(attacker == Some(second));
        self.second_wins += u32::from(winner == Some(second));
        self.first_start_attacks_first += u32::from(attacker == Some(first_start));
        self.first_start_wins += u32::from(winner == Some(first_start));
        self.poland_attacks_first += u32::from(attacker == Some(poland));
        self.poland_wins += u32::from(winner == Some(poland));
        self.no_attacks += u32::from(attacker.is_none());
        self.draws += u32::from(winner.is_none());
        json!({
            "seed": game.seed, "swappedStarts": swap_starts, "secondPlanner": second,
            "firstAttacker": attacker, "winner": winner, "turn": game.turn,
            "firstAttackTurn": game.events.first_attack_turn,
            "firstAttackKilledSettler": game.events.first_attack_killed_settler,
            "capitalProduction": game.events.capital_production(),
            "settlerDepartures": game.events.departures,
            "firstFortifyTurn": game.events.first_fortify_turn,
            "firstSettlerLossTurn": game.events.first_settler_loss_turn,
            "firstSettlerLossOwner": game.events.first_settler_loss_owner,
            "settlerLossTurns": game.events.settler_loss_turns,
            "earlySettlerLosses": game.events.early_settler_losses(),
            "secondFoundingOrder": game.events.second_founding_order,
            "interruptedFounders": game.events.interrupted_founders,
            "founderAttackers": game.events.founder_attackers,
            "secondCityTurn": game.events.second_city_turn,
            "thirdCityTurn": game.events.third_city_turn,
            "thirdExpansion": game.events.third_expansion(),
            "consolidation":game.consolidation,
            "artifactDeliveries":game.events.artifact_deliveries,
            "priorities":game.events.priorities,
            "workers":game.events.workers.report(),
            "condition": format!("{:?}", game.outcome.condition()),
            "verifiedCommands": game.verified_commands,
        })
    }
}

#[test]
fn rotations_preserve_ai_seeds_and_world_generation() {
    for map in [STARTER, DRAVONIA] {
        check_rotations(map, ROTATION.chain(VALIDATION));
    }
}

pub(super) fn check_rotations(
    (map_id, scenario_id, _): (&str, &str, usize),
    offsets: impl Iterator<Item = u64>,
) {
    let identity = |swap| {
        ai_match(
            2,
            TurnMode::Simultaneous,
            MatchRules::for_pace_profile(PaceProfile::Normal90),
            false,
            swap,
        )
    };
    let original = identity(false);
    let reversed = identity(true);
    let countries = [PlayerCountry::Poland, PlayerCountry::Germany];
    for (index, seat) in original.participants().iter().enumerate() {
        let other = &reversed.participants()[index];
        assert_eq!(seat.id(), other.id());
        assert_eq!(seat.ai(), other.ai());
        assert_eq!(seat.country(), countries[index]);
        assert_eq!(other.country(), countries[1 - index]);
    }
    for offset in offsets {
        let world = |opening, identity| {
            let (map, scenario, _) = load_scenario(map_id, scenario_id, offset, opening);
            scenario
                .bootstrap_for_match(&map, RulesetDefinition::standard(), identity)
                .expect("generated duel")
        };
        let authored = world(Opening::Authored, &original);
        let rotated = world(Opening::SwapSeats, &original);
        assert_eq!(authored, world(Opening::Authored, &reversed));
        assert_eq!(rotated, world(Opening::SwapSeats, &reversed));
        assert_eq!(authored.economy(), rotated.economy());
        assert_eq!(authored.artifacts(), rotated.artifacts());
        assert_eq!(authored.units().len(), 4);
        for unit in authored.units() {
            let moved = rotated.unit(unit.id()).expect("same unit");
            assert_eq!(moved.owner_player_id(), unit.owner_player_id());
            let counterpart = authored
                .units()
                .iter()
                .find(|other| {
                    other.kind() == unit.kind() && other.owner_player_id() != unit.owner_player_id()
                })
                .expect("matching unit on other seat");
            assert_eq!(moved.position(), counterpart.position());
        }
    }
}

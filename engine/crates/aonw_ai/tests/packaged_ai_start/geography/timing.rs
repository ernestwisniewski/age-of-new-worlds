//! Match ready settlers to their own replay orders, even if a replacement
//! reaches the third site first. Only the observer sees the full land graph.
use serde_json::{Value, json};

use super::{
    DuelEvents, Opening, STARTER, Series, access::before, position, positions, survey_duel,
};
use crate::starter_order::check_rotations;

const THROUGH: u32 = 60;

#[derive(Default)]
struct Activity {
    ready: u32,
    moving: u32,
    waiting: u32,
    uncharted: u32,
    disconnected: u32,
    threatened: u32,
}

impl Activity {
    fn record(&mut self, stop: &Value, connected: bool, events: &DuelEvents) {
        let turn = stop["turn"].as_u64().expect("ready turn");
        let unit = stop["unit"].as_str().expect("ready settler");
        self.ready += 1;
        if events
            .settler_moves
            .get(unit)
            .is_some_and(|turns| turns.contains(&turn))
        {
            self.moving += 1;
        } else if !events
            .founding_orders
            .get(unit)
            .is_some_and(|turns| turns.contains(&turn))
        {
            self.waiting += 1;
            if !connected {
                self.disconnected += 1;
            } else if stop["candidates"].as_array().expect("sites").is_empty() {
                self.uncharted += 1;
            }
        }
        if stop["underAttack"] == true || stop["nearestPatrol"].as_u64().is_some_and(|d| d <= 2) {
            self.threatened += 1;
        }
    }

    fn report(&self) -> Value {
        json!({
            "ready": self.ready, "moving": self.moving, "waiting": self.waiting,
            "waitingWithoutLandRoute": self.disconnected,
            "waitingWithRouteButNoKnownSite": self.uncharted,
            "threatened": self.threatened,
        })
    }
}

fn play(offset: u64, opening: Opening, reverse_order: bool) -> Value {
    let series = Series::Geography {
        opening,
        reverse_order,
        chart_after: None,
        through: THROUGH,
    };
    let (game, sample) = survey_duel(STARTER, offset, series, true);
    let mut row = json!({
        "seed":game.seed, "swappedStarts":opening == Opening::SwapSeats,
        "secondPlanner": game.last_actor.as_str(), "turn":game.turn,
        "winner":game.outcome.winner_player_id().map(aonw_domain::PlayerId::as_str),
        "verifiedCommands":game.verified_commands,
    });
    for (side, player) in ["first", "second"].into_iter().zip(positions(opening)) {
        let mut data = position(&game, &sample, player);
        let mut activity = Activity::default();
        for stop in sample[player]["thirdStops"]
            .as_array()
            .into_iter()
            .flatten()
        {
            let turn = stop["turn"].as_u64().expect("turn");
            let area = before(&game.access, side, turn).expect("earlier borders");
            let connected = area["currentBorders"].as_u64().expect("sites") > 0;
            activity.record(stop, connected, &game.events);
        }
        // An order after moving can precede any turn-start preview.
        let first = [data["preview"].as_u64(), data["order"].as_u64()]
            .into_iter()
            .flatten()
            .min();
        let ready = data["ready"].as_u64();
        data["firstOpportunity"] = json!(first);
        data["delay"] = json!(
            ready
                .zip(first)
                .and_then(|(start, end)| end.checked_sub(start))
        );
        data["second"] = json!(game.events.second_city_turn.get(player));
        data["activity"] = activity.report();
        row[side] = data;
    }
    row
}

// Keep games without an observed opportunity out of the median and
// report the denominator. The interval belongs to the player, since a
// replacement can issue the first order after another settler is lost.
fn summary(games: &[Value], side: &str) -> Value {
    let mut delays = games
        .iter()
        .filter_map(|row| row[side]["delay"].as_f64())
        .collect::<Vec<_>>();
    delays.sort_unstable_by(f64::total_cmp);
    let median = (!delays.is_empty()).then(|| {
        let n = delays.len();
        delays[(n - 1) / 2].midpoint(delays[n / 2])
    });
    let count = |field: &str| {
        games
            .iter()
            .map(|g| g[side]["activity"][field].as_u64().expect("count"))
            .sum::<u64>()
    };
    let by = |limit| {
        games
            .iter()
            .filter(|g| g[side]["third"].as_u64().is_some_and(|t| t <= limit))
            .count()
    };
    json!({
        "observedDelays":delays.len(), "medianDelay":median,
        "thirdBy45":by(45), "thirdBy60":by(60),
        "waiting":count("waiting"), "threatened":count("threatened"),
        "waitingWithoutLandRoute":count("waitingWithoutLandRoute"),
        "waitingWithRouteButNoKnownSite":count("waitingWithRouteButNoKnownSite"),
    })
}

#[test]
#[ignore = "measure third city timing in two sets of mirrored Starter duels"]
fn compare_timing() {
    let mut games = Vec::new();
    for worlds in [1500..1540, 1600..1640] {
        check_rotations(STARTER, worlds.clone());
        let batches = [Opening::Authored, Opening::SwapSeats].map(|opening| {
            [false, true].map(|reverse| {
                let offsets = worlds.clone();
                std::thread::spawn(move || {
                    offsets
                        .map(|offset| play(offset, opening, reverse))
                        .collect::<Vec<_>>()
                })
            })
        });
        for handles in batches {
            let [a, b] = handles.map(|h| h.join().expect("games"));
            assert_eq!(a.len(), b.len());
            for (left, right) in a.into_iter().zip(b) {
                assert_eq!(left["seed"], right["seed"]);
                assert_ne!(left["secondPlanner"], right["secondPlanner"]);
                println!("{left}");
                println!("{right}");
                games.extend([left, right]);
            }
        }
    }
    println!(
        "{}",
        json!({
            "games":games.len(), "first":summary(&games,"first"), "second":summary(&games,"second"),
        })
    );
}

#[test]
fn an_order_or_move_only_accounts_for_the_settler_that_acted() {
    let mut events = DuelEvents::default();
    events
        .settler_moves
        .entry("active".into())
        .or_default()
        .insert(31);
    events
        .founding_orders
        .entry("active".into())
        .or_default()
        .extend([31, 32]);
    let mut activity = Activity::default();
    for (unit, turn, connected) in [
        ("active", 31, true),
        ("reserve", 31, true),
        ("active", 32, true),
        ("reserve", 32, false),
    ] {
        activity.record(
            &json!({"unit":unit,"turn":turn,"candidates":[]}),
            connected,
            &events,
        );
    }
    assert_eq!(activity.ready, 4);
    assert_eq!(activity.moving, 1);
    assert_eq!(activity.waiting, 2);
    assert_eq!(activity.uncharted, 1);
    assert_eq!(activity.disconnected, 1);
}

#[test]
fn delays_exclude_missing_opportunities_and_keep_immediate_orders() {
    let row = |delay: Option<u32>| json!({"first":{"delay":delay,"activity":Activity::default().report()}});
    let games = [row(None), row(Some(3)), row(Some(0))];
    assert!(summary(&games[..1], "first")["medianDelay"].is_null());
    let totals = summary(&games, "first");
    assert_eq!(totals["observedDelays"], 2);
    assert_eq!(totals["medianDelay"], 1.5);
}

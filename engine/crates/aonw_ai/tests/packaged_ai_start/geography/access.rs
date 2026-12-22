//! Compare complete games under ordinary fog. Only the observer can see
//! whether borders prevented a connection to an undiscovered site.

use serde_json::{Value, json};

use super::super::{DRAVONIA, STARTER, duel_events::DuelEvents, starter_order::check_rotations};
use super::{Opening, Series, position, positions, second_round, survey_duel};

fn blocked(area: &Value) -> bool {
    area["currentBorders"] == 0 && area["throughTerritory"].as_u64().is_some_and(|n| n > 0)
}

// Access is recorded after settlement, while readiness is recorded before
// planning. A claim during the ready turn cannot block that turn's start.
pub(super) fn before<'a>(changes: &'a [Value], side: &str, turn: u64) -> Option<&'a Value> {
    changes
        .iter()
        .rev()
        .find(|entry| entry["round"].as_u64().expect("round") < turn)
        .map(|entry| &entry[side])
}

fn first_barrier(changes: &[Value], side: &str, events: &DuelEvents) -> Option<Value> {
    let both = u64::from(second_round(events)?);
    let third = events
        .third_city_turn
        .values()
        .min()
        .copied()
        .unwrap_or(u64::MAX);
    for pair in changes.windows(2) {
        let turn = pair[1]["round"].as_u64().expect("round");
        let prior = &pair[0][side];
        let now = &pair[1][side];
        if turn < both || turn >= third || prior["currentBorders"] == 0 || !blocked(now) {
            continue;
        }
        let was_closed = prior["closed"].as_array().expect("previous border");
        let closed = now["closed"].as_array().expect("current border");
        let new_claims = events
            .claims
            .get(&turn)
            .into_iter()
            .flatten()
            .filter(|claim| closed.contains(&claim["at"]) && !was_closed.contains(&claim["at"]))
            .collect::<Vec<_>>();
        return Some(json!({"turn":turn,"claims":new_claims}));
    }
    None
}

fn play(map: (&str, &str, usize), offset: u64, opening: Opening, reverse_order: bool) -> Value {
    let series = Series::Geography {
        opening,
        reverse_order,
        chart_after: None,
        through: 45,
    };
    let (game, stops) = survey_duel((map.0, map.1, 2), offset, series, true);
    let mut row = json!({
        "map":map.0, "seed":game.seed, "swappedStarts":opening==Opening::SwapSeats,
        "secondPlanner":game.last_actor.as_str(),
        "winner":game.outcome.winner_player_id().map(aonw_domain::PlayerId::as_str),
        "turn":game.turn, "verifiedCommands":game.verified_commands,
        "capitalProduction":game.events.capital_production(),
    });
    for (side, player) in ["first", "second"].into_iter().zip(positions(opening)) {
        let mut sample = position(&game, &stops, player);
        let ready = sample["ready"]
            .as_u64()
            .and_then(|turn| before(&game.access, side, turn));
        sample["second"] = json!(game.events.second_city_turn.get(player));
        sample["blockedAtReady"] = json!(ready.map(blocked));
        sample["accessAtReady"] = json!(ready.map(|area| &area["currentBorders"]));
        sample["barrier"] = json!(first_barrier(&game.access, side, &game.events));
        row[side] = sample;
    }
    row
}

#[test]
#[ignore = "ordinary expansion with mirrored seats and planning order on two maps"]
fn compare_openings() {
    compare(STARTER, 1100..1140);
    compare(DRAVONIA, 1100..1110);
}

#[test]
#[ignore = "confirm the selected expansion policy on forty additional Starter worlds"]
fn confirm_starter_access() {
    compare(STARTER, 1200..1240);
}

fn compare(map: (&'static str, &'static str, usize), offsets: std::ops::Range<u64>) {
    check_rotations(map, offsets.clone());
    let mut batches = Vec::new();
    for opening in [Opening::Authored, Opening::SwapSeats] {
        for reverse in [false, true] {
            let worlds = offsets.clone();
            batches.push(std::thread::spawn(move || {
                worlds
                    .map(|offset| play(map, offset, opening, reverse))
                    .collect::<Vec<_>>()
            }));
        }
    }
    let mut counts = [[0_u32; 5]; 2];
    for batch in batches {
        for row in batch.join().expect("batch") {
            for (side, count) in ["first", "second"].into_iter().zip(&mut counts) {
                let sample = &row[side];
                let [ready, connected, blocked, closed, third] = count;
                *ready += u32::from(sample["ready"].is_number());
                *connected += u32::from(sample["accessAtReady"].as_u64().is_some_and(|n| n > 0));
                *blocked += u32::from(sample["blockedAtReady"] == true);
                *closed += u32::from(sample["barrier"].is_object());
                *third += u32::from(sample["third"].as_u64().is_some_and(|t| t <= 45));
            }
            println!("{row}");
        }
    }
    let [first, second] = counts.map(|[ready, connected, blocked, closed, third]| {
        json!({
            "readyByTurn45":ready,"connectedAtReady":connected,"blockedAtReady":blocked,
            "lostAccess":closed,"thirdByTurn45":third
        })
    });
    println!(
        "{}",
        json!({"map":map.0,"offset":offsets.start,"first":first,"second":second})
    );
}

#[test]
fn a_new_border_only_affects_subsequent_planning_and_only_counts_new_claims() {
    let changes = json!([
        {"round":17,"first":{"currentBorders":2,"throughTerritory":2,"closed":[[2,0]]}},
        {"round":20,"first":{"currentBorders":0,"throughTerritory":2,"closed":[[2,0],[2,1]]}}
    ]);
    let trace = changes.as_array().expect("changes");
    let mut events = DuelEvents::default();
    events
        .second_city_turn
        .extend([("player-1".into(), 17), ("player-2".into(), 16)]);
    events.claims.insert(
        20,
        vec![
            json!({"city":"other","at":[1,1]}),
            json!({"city":"crossing","at":[2,1]}),
        ],
    );
    assert!(!blocked(before(trace, "first", 20).expect("before")));
    assert!(blocked(before(trace, "first", 21).expect("after")));
    assert!(!blocked(&json!({"currentBorders":0,"throughTerritory":0})));
    assert_eq!(
        first_barrier(trace, "first", &events),
        Some(json!({"turn":20,"claims":[{"city":"crossing","at":[2,1]}]}))
    );
    events.third_city_turn.insert("player-1".into(), 20);
    assert_eq!(first_barrier(trace, "first", &events), None);
}

//! Pair identical openings and change discovery only after both second cities settle.

use aonw_content::{MapDefinition, RulesetDefinition};
use aonw_contract_mapping::decode_game_state;
use aonw_contracts::SaveGameDto;
use aonw_domain::PlayerId;
use aonw_local_runtime::{LocalRuntime, OpenSession};
use serde_json::{Value, json};

use super::{
    Opening, STARTER,
    duel_events::DuelEvents,
    full_matches::{Finish, Series},
    settler_visibility::{Area, chart, survey_duel},
};

#[path = "geography/access.rs"]
mod access;
#[path = "geography/layout.rs"]
mod layout;
#[path = "geography/timing.rs"]
mod timing;

const PLAYERS: [&str; 2] = ["player-1", "player-2"];

pub(super) fn positions(opening: Opening) -> [&'static str; 2] {
    let mut seats = PLAYERS;
    if opening == Opening::SwapSeats {
        seats.reverse();
    }
    seats
}

pub(super) fn second_round(events: &DuelEvents) -> Option<u32> {
    let second = &events.second_city_turn;
    let round = second.get(PLAYERS[0])?.max(second.get(PLAYERS[1])?);
    Some(u32::try_from(*round).expect("round"))
}

// The harness owns the verified save. The planner still gets the normal
// recipient view. Discovered cities can affect site exclusions under fog.
pub(super) fn discover_map(runtime: &mut LocalRuntime, map: &MapDefinition) {
    let input = runtime.export_save_json().expect("second cities");
    let save = SaveGameDto::from_json(&input).expect("canonical save");
    let before = decode_game_state(save.state).expect("state");
    let after = chart(&before, map, &PLAYERS, Area::WholeMap);
    for fog in after.fog_of_war().players() {
        let prior = before
            .fog_of_war()
            .players()
            .iter()
            .find(|f| f.player_id() == fog.player_id())
            .expect("player");
        assert_eq!(prior.visible_hexes(), fog.visible_hexes());
        assert_eq!(fog.discovered_hexes().len(), map.tiles().len());
    }
    assert_eq!(after.cities(), before.cities());
    // Activity history is tied to the old state stamp. Begin a fresh
    // journal at the verified event offset without changing the actor.
    let actor = PlayerId::new(save.actor_player_id).expect("player");
    let request = OpenSession::from_state(
        map.clone(),
        RulesetDefinition::standard().clone(),
        after,
        actor,
    )
    .with_event_offset(save.event_offset);
    runtime.open(request).expect("open charted state");
}

// Observe the same physical frontier in both arms. Chart a private copy for
// this calculation only. Never pass the result to the production planner.
pub(super) fn record_access(
    changes: &mut Vec<Value>,
    runtime: &LocalRuntime,
    map: &MapDefinition,
    opening: Opening,
    round: u32,
) {
    let input = runtime.export_save_json().expect("map checkpoint");
    let save = SaveGameDto::from_json(&input).expect("canonical save");
    let state = decode_game_state(save.state).expect("state");
    let full = chart(&state, map, &PLAYERS, Area::WholeMap);
    let seats = positions(opening);
    let [first, second] = seats.map(|id| {
        let actor = PlayerId::new(id.to_owned()).expect("player");
        layout::access(&full, map, &actor)
    });
    if changes
        .last()
        .is_none_or(|last| last["first"] != first || last["second"] != second)
    {
        changes.push(json!({"round":round, "first":first,"second":second}));
    }
}

// Stops are observations before planning. An accepted order also catches
// a settler that moves and completes a draft during a single planning turn.
fn position(game: &Finish, sample: &Value, player: &str) -> Value {
    let milestones = game.events.third_expansion();
    let data = &milestones[player];
    let stops = sample[player]["thirdStops"]
        .as_array()
        .map_or(&[][..], Vec::as_slice);
    let known = stops
        .iter()
        .find(|stop| !stop["candidates"].as_array().expect("sites").is_empty());
    let first_route = |require_safety: bool| {
        stops
            .iter()
            .find(|stop| {
                stop["candidates"]
                    .as_array()
                    .expect("sites")
                    .iter()
                    .any(|site| {
                        site["routeTurns"].is_number()
                            && (!require_safety
                                || (site["safeStep"] == true && site["exposed"] == false))
                    })
            })
            .map(|s| &s["turn"])
    };
    let reachable = stops.iter().find(|stop| {
        stop["visibleSites"].as_u64().expect("visible")
            > stop["blockedSites"].as_u64().expect("blocked")
    });
    let preview = stops.iter().find(|stop| stop["canFound"] == true);
    json!({
        "secondCity":data["secondCity"],"thirdCity":data["thirdCity"],
        "ready":stops.first().map(|s|&s["turn"]),
        "firstSites":known.map(|s|&s["candidates"]), "known":known.map(|s|&s["turn"]),
        "route":first_route(false),"progress":first_route(true),
        "safeReachable":reachable.map(|s|&s["turn"]), "preview":preview.map(|s|&s["turn"]),
        "moved":data["move"]["turn"],"order":data["order"]["turn"],
        "third":game.events.third_city_turn.get(player),
        "loss":game.events.settler_loss_turns.get(player),
    })
}

fn result(game: &Finish, sample: &Value, seats: [&str; 2]) -> Value {
    json!({
        "access":game.access,
        "first":position(game,sample,seats[0]),"second":position(game,sample,seats[1]),
        "verifiedCommands":game.verified_commands, "turn":game.turn,
        "winner":game.outcome.winner_player_id().map(aonw_domain::PlayerId::as_str)
    })
}

fn comparison(opening: Opening, reverse_order: bool, offset: u64) -> Value {
    let series = |chart_after| Series::Geography {
        opening,
        reverse_order,
        chart_after,
        through: 45,
    };
    let (base, stops) = survey_duel(STARTER, offset, series(None), true);
    let seats = positions(opening);
    let mut pair = json!({
        "seed":base.seed,"swappedStarts":opening==Opening::SwapSeats,"secondPlanner":base.last_actor.as_str(),
        "secondCityTurn":base.events.second_city_turn,
        "ordinary":result(&base,&stops,seats)
    });
    let Some(round) = second_round(&base.events) else {
        return pair;
    };
    if round >= base.turn
        || base
            .events
            .third_city_turn
            .values()
            .any(|&t| t <= u64::from(round))
    {
        return pair;
    }
    let (charted, observed) = survey_duel(STARTER, offset, series(Some(round)), true);
    assert_eq!(base.initial, charted.initial);
    assert_eq!(
        base.events.second_city_turn,
        charted.events.second_city_turn
    );
    // Discovery takes place after the access sample for this round.
    let prefix = |g: &Finish| {
        g.access
            .partition_point(|entry| entry["round"].as_u64().expect("round") <= u64::from(round))
    };
    assert_eq!(
        base.access[..prefix(&base)],
        charted.access[..prefix(&charted)]
    );
    let charted = result(&charted, &observed, seats);
    for position in ["first", "second"] {
        assert_eq!(
            pair["ordinary"][position]["secondCity"],
            charted[position]["secondCity"]
        );
    }
    pair["chartAfter"] = round.into();
    pair["charted"] = charted;
    pair
}

#[test]
#[ignore = "paired post-expansion discovery on forty Starter worlds"]
fn compare_discovery() {
    let batches = [Opening::Authored, Opening::SwapSeats]
        .into_iter()
        .flat_map(|opening| {
            [false, true].map(|reverse| {
                std::thread::spawn(move || {
                    (1000..1040)
                        .map(|offset| comparison(opening, reverse, offset))
                        .collect::<Vec<_>>()
                })
            })
        })
        .collect::<Vec<_>>();
    let mut pairs = 0;
    let mut skipped = 0;
    for batch in batches {
        for row in batch.join().expect("paired games") {
            if row["charted"].is_null() {
                skipped += 1;
            } else {
                pairs += 1;
            }
            println!("{row}");
        }
    }
    assert!(pairs > 0);
    println!("{}", json!({"paired":pairs,"skipped":skipped}));
}

#[test]
fn discovery_waits_for_both_completed_second_cities() {
    let mut events = DuelEvents::default();
    events.second_city_turn.insert(PLAYERS[1].into(), 22);
    events.second_founding_order.insert(PLAYERS[0].into(), 15);
    assert_eq!(second_round(&events), None);
    events.second_city_turn.insert(PLAYERS[0].into(), 19);
    assert_eq!(second_round(&events), Some(22));
}

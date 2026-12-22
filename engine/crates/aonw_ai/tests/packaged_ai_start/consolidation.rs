//! Measure the first ten turns after founding from the same point in
//! each round, irrespective of which player submitted last.
use std::collections::BTreeMap;

use aonw_domain::PlayerId;
use aonw_local_runtime::{LocalRuntime, PlayerViewSnapshot};
use serde_json::{Value, json};

use super::{Opening, STARTER, duel_events::DuelEvents, initiative, starter_order};

#[test]
#[ignore = "follow the first ten turns of third cities on eighty mirrored Starter worlds"]
fn compare_consolidation() {
    for worlds in [2500..2540, 2600..2640] {
        starter_order::check_rotations(STARTER, worlds.clone());
        starter_order::compare_orders(STARTER, Opening::SwapSeats, worlds, &[false], true);
    }
}

// Replay verification may happen many rounds after the city was founded.
// Keep one owner view per round until the receipts identify the window.
#[derive(Default)]
pub(super) struct History(BTreeMap<PlayerId, Vec<PlayerViewSnapshot>>);

impl History {
    pub(super) fn record(
        &mut self,
        runtime: &LocalRuntime,
        actors: &[&PlayerId],
        events: &DuelEvents,
    ) {
        let mut copy = None;
        for &actor in actors {
            let rounds = self.0.entry(actor.clone()).or_default();
            if events
                .third_city_turn
                .get(actor.as_str())
                .is_some_and(|&start| rounds.len() as u64 >= start + 10)
            {
                continue;
            }
            let copy = copy.get_or_insert_with(|| runtime.simulation_clone());
            copy.handoff_hot_seat_actor(actor.clone())
                .expect("city owner view");
            rounds.push(copy.snapshot().expect("after round"));
        }
    }

    pub(super) fn report(&self, events: &DuelEvents) -> Value {
        self.0
            .iter()
            .filter_map(|(actor, rounds)| {
                let owner = actor.as_str();
                let mut city = events.consolidation(owner);
                let start = usize::try_from(city["founded"].as_u64()?).expect("round");
                let lost = city["firstCapture"]
                    .as_u64()
                    .or_else(|| city["destroyed"].as_u64());
                let mut views = Vec::new();
                for (index, view) in rounds.iter().enumerate().skip(start - 1).take(11) {
                    let turn = index + 1;
                    let held = lost.is_none_or(|t| t > turn as u64);
                    views.push(observe(
                        view,
                        turn,
                        city["city"].as_str().expect("city"),
                        held,
                    ));
                }
                city["rounds"] = Value::Array(views);
                Some((owner, city))
            })
            .collect()
    }
}

fn observe(view: &PlayerViewSnapshot, turn: usize, id: &str, held: bool) -> Value {
    let actor = view.recipient_player_id();
    let mut territory = 0;
    let mut cities = Vec::new();
    for city in view
        .cities()
        .iter()
        .filter(|c| c.owner_player_id() == actor)
    {
        let at = city.center();
        let size = city.visible_controlled_hexes().len() + 1;
        territory += size;
        let cover = initiative::cover(view, at);
        let stationed = cover["guards"]
            .as_array()
            .expect("guards")
            .contains(&json!([at.col(), at.row()]));
        let details = city.owned_details().expect("owner");
        cities.push(json!({
            "city":city.id().as_str(),"at":[at.col(),at.row()],
            "centerGuard":stationed,"guards":cover["guards"],"patrols":cover["patrols"],
            "tiles":size,"population":details.population(),
            "buildings":details.buildings().len(),"hp":city.hit_points(),
        }));
    }
    let position = cities.iter().position(|c| c["city"] == id);
    // A recapture restores territory, but cannot start a second observation
    // window or turn the original third city into another city.
    let third = position.map(|index| cities.remove(index));
    let third = held.then(|| third.expect("third city still owned"));
    json!({"turn":turn,"settled":view.turn() as usize>turn, "third":third,"other":cities,"territory":territory})
}

#[test]
fn the_foundation_and_ten_following_rounds_share_the_owner_view() {
    let (game, _) = super::settler_visibility::survey_duel(
        STARTER,
        918,
        super::full_matches::Series::Paired {
            opening: Opening::Authored,
            swap_countries: false,
            reverse_order: false,
        },
        true,
    );
    let city = &game.consolidation["player-2"];
    assert_eq!(city["founded"], 34);
    let rounds = city["rounds"].as_array().unwrap();
    assert_eq!(rounds.len(), 11);
    for (index, round) in rounds.iter().enumerate() {
        assert_eq!(round["settled"], true);
        assert_eq!(round["turn"], 34 + index);
        assert_eq!(round["third"]["city"], city["city"]);
        assert_eq!(round["third"]["at"], json!([2, 6]));
        assert_eq!(round["third"]["tiles"], 3);
        assert_eq!(round["other"].as_array().unwrap().len(), 2);
        assert_eq!(round["territory"], 16);
    }
}

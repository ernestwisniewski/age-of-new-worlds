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
        let guard = view
            .units()
            .iter()
            .find(|unit| {
                unit.owner_player_id() == actor
                    && super::expansion::military(unit.kind())
                    && unit.col() == at.col()
                    && unit.row() == at.row()
            })
            .map(|unit| unit.id().as_str());
        let details = city.owned_details().expect("owner");
        cities.push(json!({
            "city":city.id().as_str(),"at":[at.col(),at.row()],
            "centerGuard":guard.is_some(),"centerGuardId":guard,"guards":cover["guards"],"patrols":cover["patrols"],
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
    // The guard stays in place as a third patrol enters view in the final round.
    for (index, patrols) in [(9, 2), (10, 3)] {
        let outpost = rounds[index]["other"]
            .as_array()
            .unwrap()
            .iter()
            .find(|city| city["at"] == json!([4, 4]))
            .expect("older city");
        assert_eq!(outpost["patrols"].as_array().unwrap().len(), patrols);
        assert_eq!(outpost["centerGuard"], true);
    }
}

#[derive(Default)]
pub(super) struct Totals {
    founded: u32,
    complete: u32,
    attacks: u32,
    captures: u32,
    destroyed: u32,
    other_attacks: u32,
    other_losses: u32,
    claims: u64,
    gains: u32,
    losses: u32,
    relief: super::relief::Totals,
    reinforcements: super::reinforcements::Totals,
    third: Cover,
    other: Cover,
}

#[derive(Default)]
struct Cover {
    patrol: u32,
    exposed: u32,
}

impl Cover {
    fn record(&mut self, city: &Value) {
        if city["patrols"].as_array().is_some_and(|p| !p.is_empty()) {
            self.patrol += 1;
            self.exposed += u32::from(city["guards"].as_array().expect("guards").is_empty());
        }
    }

    fn report(&self) -> Value {
        json!({"withPatrol":self.patrol, "withoutCover":self.exposed})
    }
}

impl Totals {
    pub(super) fn record(&mut self, city: &Value) {
        let Some(rounds) = city["rounds"].as_array() else {
            return;
        };
        self.founded += 1;
        self.relief.record(city);
        self.reinforcements.record(city);
        self.attacks += u32::from(!city["firstAttack"].is_null());
        self.captures += u32::from(!city["firstCapture"].is_null());
        self.destroyed += u32::from(!city["destroyed"].is_null());
        self.other_attacks += u32::from(!city["firstOtherAttack"].is_null());
        self.other_losses += u32::from(!city["firstOtherLoss"].is_null());
        self.claims += city["claims"].as_u64().expect("claims");
        // Compare equal observation periods. Keep partial event counts
        // above, but never treat an unfinished game as ten turns held.
        if rounds.len() != 11 || rounds[10]["settled"] != true {
            return;
        }
        self.complete += 1;
        let territory = |round: &Value| round["territory"].as_u64().expect("territory");
        let start = territory(&rounds[0]);
        let end = territory(&rounds[10]);
        self.gains += u32::from(end > start);
        self.losses += u32::from(end < start);
        for round in &rounds[1..] {
            self.third.record(&round["third"]);
            for other in round["other"].as_array().expect("other cities") {
                self.other.record(other);
            }
        }
    }

    pub(super) fn report(&self) -> Value {
        json!({
            "founded":self.founded, "attacked":self.attacks, "captured":self.captures,
            "destroyed":self.destroyed, "claims":self.claims,
            "otherAttacked":self.other_attacks, "otherLost":self.other_losses,
            "relief":self.relief.report(),
            "reinforcements":self.reinforcements.report(),
            "tenTurns": {
                "complete":self.complete, "moreTerritory":self.gains, "lessTerritory":self.losses,
                "thirdCityRounds":self.third.report(), "otherCityRounds":self.other.report(),
            }
        })
    }
}

#[test]
fn count_each_complete_window_once_and_skip_the_founding_round_for_cover() {
    let mut totals = Totals::default();
    let mut city = json!({"claims":1, "firstAttack":44, "rounds":[]});
    totals.record(&Value::Null);
    totals.record(&city);
    let at_risk = json!({"guards":[], "patrols":[[2,3]]});
    let mut rounds = vec![
        json!({"territory":16, "settled":true, "third":at_risk,
        "other":[at_risk,{"guards":[[3,4]],"patrols":[[5,3]]}]});
        11
    ];
    rounds[10]["territory"] = json!(17);
    rounds[10]["third"] = Value::Null;
    rounds[10]["settled"] = json!(false);
    city["rounds"] = json!(rounds);
    totals.record(&city);
    city["rounds"][10]["settled"] = json!(true);
    totals.record(&city);
    let result = totals.report();
    assert_eq!(result["founded"], 3);
    assert_eq!(result["attacked"], 3);
    assert_eq!(
        result["tenTurns"],
        json!({
            "complete":1,"moreTerritory":1,"lessTerritory":0,
            "thirdCityRounds":{"withPatrol":9,"withoutCover":9},
            "otherCityRounds":{"withPatrol":20,"withoutCover":10},
        })
    );
}

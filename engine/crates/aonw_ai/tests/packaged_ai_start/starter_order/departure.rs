//! Count the first recruit after the second city once per position and planning order.
use serde_json::{Value, json};

use super::{Opening, STARTER, Series, survey_duel};

#[derive(Default)]
pub(super) struct Departures {
    recruits: u32,
    observed: u32,
    threatened: u32,
    trapped: u32,
    attacks: u32,
    losses: u32,
    stationary_losses: u32,
}

impl Departures {
    pub(super) fn record(&mut self, recruit: &Value, stops: &Value) {
        let Some(finish) = recruit["finish"].as_u64() else {
            return;
        };
        self.recruits += 1;
        if let Some(first) = stops.as_array().and_then(|turns| {
            turns
                .iter()
                .find(|s| s["unit"] == recruit["unit"] && s["turn"] == finish + 1)
        }) {
            self.observed += 1;
            self.threatened += u32::from(first["underAttack"] == true);
            self.trapped += u32::from(
                first["safeExits"]
                    .as_array()
                    .expect("safe exits")
                    .is_empty(),
            );
        }
        self.attacks += u32::from(recruit["firstAttack"].is_number());
        if recruit["loss"].is_number() {
            self.losses += 1;
            self.stationary_losses += u32::from(
                recruit["movesBeforeAttack"]
                    .as_array()
                    .expect("moves")
                    .is_empty(),
            );
        }
    }

    pub(super) fn report(&self) -> Value {
        json!({
            "finishedByTurn43":self.recruits, "observedNextTurn":self.observed,
            "underAttackNextTurn":self.threatened, "noSafeExitNextTurn":self.trapped,
            "attackedInTwoTurns":self.attacks, "lostInTwoTurns":self.losses,
            "lostWithoutMoveBeforeAttack":self.stationary_losses,
        })
    }
}

#[test]
fn the_first_recruit_survives_the_patrol_and_founds_without_a_replacement() {
    let series = Series::Paired {
        opening: Opening::Authored,
        swap_countries: false,
        reverse_order: false,
    };
    for offset in [1703, 1717] {
        let (game, survey) = survey_duel(STARTER, offset, series, true);
        let north = "player-1";
        let recruit = &game.events.departures_after_second_city(&survey)[north];
        let expansion = &game.events.third_expansion()[north];
        let id = recruit["unit"].as_str().expect("recruit");
        assert_eq!(expansion["finish"]["city"], expansion["secondCity"]);
        assert!(recruit["loss"].is_null());
        assert_eq!(expansion["order"]["unit"], id);
        assert!(game.events.third_city_turn[north] <= 45);
        if offset == 1703 {
            // No safe exit on the first turn. This settler used to die before moving.
            let mut stats = Departures::default();
            stats.record(recruit, &survey[north]["thirdStops"]);
            assert_eq!(stats.trapped, 1);
            let mut turns = survey[north]["thirdStops"]
                .as_array()
                .unwrap()
                .iter()
                .filter(|s| s["unit"] == id);
            let wait = turns.next().expect("first ready turn");
            assert_eq!(wait["decision"]["action"], "wait");
            assert_eq!(wait["decision"]["safeExits"], json!([]));
            let leave = turns.next().expect("second ready turn");
            assert_eq!(leave["safeExits"], json!([]));
            let decision = &leave["decision"];
            assert_eq!(decision["action"], "move");
            let to = &recruit["movesBeforeAttack"][0]["to"];
            let exit = json!([to["col"], to["row"]]);
            assert!(decision["safeExits"].as_array().unwrap().contains(&exit));
            assert!(
                decision["militaryMoves"]
                    .as_array()
                    .unwrap()
                    .iter()
                    .any(|m| m["from"] == exit)
            );
            assert_eq!(
                recruit["movesBeforeAttack"][0]["turn"],
                recruit["finish"].as_u64().unwrap() + 2
            );
        }
    }
}

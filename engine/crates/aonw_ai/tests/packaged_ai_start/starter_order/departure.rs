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
    exits: ExitTurns,
    initiative: Initiative,
}

// The owner can lose a settler before the first ready view. Count the
// order of accepted commands independently of the deployment observation.
#[derive(Default)]
struct Initiative {
    observed: u32,
    threatened: u32,
    guarded: u32,
    attacks: u32,
    losses: u32,
    losses_outside_range: u32,
}

impl Initiative {
    fn record(&mut self, recruit: &Value) {
        let orders = &recruit["initiative"];
        let lost = orders["lossBeforeOwner"] == true;
        self.attacks += u32::from(orders["attackBeforeOwner"] == true);
        self.losses += u32::from(lost);
        let deployment = &recruit["deployment"];
        if let Some(threat) = deployment["underAttack"].as_bool() {
            self.observed += 1;
            self.threatened += u32::from(threat);
            self.guarded += u32::from(deployment["adjacentGuards"].as_u64().expect("count") > 0);
            self.losses_outside_range += u32::from(lost && !threat);
        }
    }

    fn report(&self) -> Value {
        json!({
            "observedDeployments":self.observed, "underAttackAtDeployment":self.threatened,
            "guardedAtDeployment":self.guarded, "attackedBeforeOwner":self.attacks,
            "lostBeforeOwner":self.losses, "lostFromOutsideAttackRangeBeforeOwner":self.losses_outside_range
        })
    }
}

// These counters describe ready turns. A recruit without a ready view
// can still count as a loss in the per-unit totals.
#[derive(Default)]
struct ExitTurns {
    ready: u32,
    blocked: u32,
    opened: u32,
    used_opening: u32,
    closed: u32,
    waited_with_exit: u32,
    followed_military: u32,
}

impl ExitTurns {
    fn record(&mut self, stop: &Value, recruit: &Value) {
        let decision = &stop["decision"];
        let Some(exits) = decision["safeExits"].as_array() else {
            return;
        };
        let blocked = stop["safeExits"]
            .as_array()
            .expect("start exits")
            .is_empty();
        let opened = blocked && !exits.is_empty();
        self.ready += 1;
        self.blocked += u32::from(blocked);
        self.opened += u32::from(opened);
        self.used_opening += u32::from(opened && decision["action"] == "move");
        self.closed += u32::from(!blocked && exits.is_empty());
        self.waited_with_exit += u32::from(!exits.is_empty() && decision["action"] == "wait");
        if let Some(step) = recruit["movesBeforeAttack"]
            .as_array()
            .expect("moves")
            .iter()
            .find(|m| m["turn"] == stop["turn"])
        {
            let at = json!([step["to"]["col"], step["to"]["row"]]);
            let vacated = decision["militaryMoves"]
                .as_array()
                .expect("military moves")
                .iter()
                .any(|m| m["from"] == at);
            self.followed_military += u32::from(vacated && exits.contains(&at));
        }
    }

    fn report(&self) -> Value {
        json!({
            "observed":self.ready, "blockedAtStart":self.blocked,
            "opened":self.opened, "movedAfterOpening":self.used_opening,
            "closed":self.closed, "waitedWithExit":self.waited_with_exit,
            "usedMilitaryExitBeforeAttack":self.followed_military,
        })
    }
}

impl Departures {
    pub(super) fn record(&mut self, recruit: &Value, stops: &Value) {
        let Some(finish) = recruit["finish"].as_u64() else {
            return;
        };
        self.recruits += 1;
        self.initiative.record(recruit);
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
        let ready = recruit["readyTurns"].as_array().expect("observed turns");
        for stop in stops.as_array().into_iter().flatten() {
            if stop["unit"] == recruit["unit"] && ready.contains(&stop["turn"]) {
                self.exits.record(stop, recruit);
            }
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
            "exitTurns": self.exits.report(),
            "initiative":self.initiative.report(),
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
            assert_eq!(stats.exits.ready, 2);
            assert_eq!(stats.exits.blocked, 2);
            assert_eq!(stats.exits.opened, 1);
            assert_eq!(stats.exits.used_opening, 1);
            assert_eq!(stats.exits.followed_military, 1);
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

#[test]
fn a_missing_view_is_neither_a_safe_deployment_nor_a_chance_to_move() {
    let mut totals = Departures::default();
    let mut recruit = json!({
        "unit":"s","finish":31,"loss":32,"firstAttack":32,
        "initiative":{"attackBeforeOwner":true,"lossBeforeOwner":true},
        "readyTurns":[],"movesBeforeAttack":[]
    });
    totals.record(&recruit, &json!([]));
    recruit["deployment"] = json!({"underAttack":false,"adjacentGuards":1});
    totals.record(&recruit, &json!([]));
    let report = totals.report();
    assert_eq!(report["observedNextTurn"], 0);
    assert_eq!(
        report["initiative"],
        json!({
            "observedDeployments":1, "underAttackAtDeployment":0,
            "guardedAtDeployment":1,"attackedBeforeOwner":2,
            "lostBeforeOwner":2,"lostFromOutsideAttackRangeBeforeOwner":1
        })
    );
}

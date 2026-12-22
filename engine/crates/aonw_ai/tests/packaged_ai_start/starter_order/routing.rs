//! Count turn-start returns even when the planner knows a site.
use std::collections::BTreeMap;

use serde_json::{Value, json};

use super::{Opening, STARTER, check_rotations, compare_orders};

#[test]
#[ignore = "trace third city routing in two sets of mirrored Starter duels"]
fn compare_routing() {
    for worlds in [1700..1740, 1800..1840] {
        check_rotations(STARTER, worlds.clone());
        compare_orders(STARTER, Opening::SwapSeats, worlds, &[false], true);
    }
}

#[derive(Default)]
pub(super) struct Returns {
    games: u32,
    small: u32,
    clear: u32,
    windows: u32,
}

impl Returns {
    pub(super) fn record(&mut self, stops: &[Value]) {
        let mut units = BTreeMap::<_, Vec<_>>::new();
        for stop in stops {
            let unit = stop["unit"].as_str().expect("settler");
            units.entry(unit).or_default().push(stop);
        }
        let mut any = false;
        let mut small = false;
        let mut clear = false;
        for turns in units.values() {
            for window in turns.windows(3) {
                let first = window[0];
                let start = first["turn"].as_u64().expect("turn");
                if first["at"] == window[1]["at"]
                    || first["at"] != window[2]["at"]
                    || !window.iter().zip(start..).all(|(stop, turn)| {
                        stop["turn"] == turn && stop["discovered"] == first["discovered"]
                    })
                {
                    continue;
                }
                any = true;
                if window.iter().all(|stop| {
                    let sites = stop["candidates"].as_array().expect("candidates");
                    sites.len() == 1
                        && sites[0]["growth"] == 2
                        && sites[0]["at"] == first["candidates"][0]["at"]
                }) {
                    small = true;
                    self.windows += 1;
                    clear |= window.iter().all(|stop| {
                        let site = &stop["candidates"][0];
                        site["occupied"] == false && site["exposed"] == false
                    });
                }
            }
        }
        self.games += u32::from(any);
        self.small += u32::from(small);
        self.clear += u32::from(clear);
    }

    pub(super) fn report(&self) -> Value {
        json!({
            "games":self.games, "singleSmallSite":self.small,
            "clearSingleSmallSite":self.clear, "smallSiteWindows":self.windows,
        })
    }
}

#[test]
fn returns_follow_one_settler_and_require_an_unchanged_small_site() {
    let stop = |unit: &str, turn, col| {
        json!({
            "unit":unit, "turn":turn, "at":[col,1], "discovered":18,
            "candidates":[{"at":[3,4],"growth":2,"occupied":false,"exposed":false}]
        })
    };
    let stops = [
        stop("a", 30, 1),
        stop("b", 30, 2),
        stop("a", 31, 2),
        stop("a", 32, 1),
        stop("a", 33, 2),
    ];
    let mut totals = Returns::default();
    totals.record(&stops);
    assert_eq!(
        (totals.games, totals.small, totals.clear, totals.windows),
        (1, 1, 1, 2)
    );
    for (field, value) in [
        ("unit", json!("c")),
        ("turn", json!(38)),
        ("discovered", json!(20)),
        ("at", json!([1, 1])),
    ] {
        let mut changed = stops.clone();
        changed[2][field] = value;
        let mut result = Returns::default();
        result.record(&changed);
        assert_eq!(result.games, 0, "{field}");
    }
    let mut changed = stops;
    changed[2]["candidates"][0]["exposed"] = json!(true);
    let mut result = Returns::default();
    result.record(&changed);
    assert_eq!((result.small, result.clear), (1, 0));
    changed[2]["candidates"][0]["at"] = json!([4, 3]);
    result.record(&changed);
    assert_eq!((result.games, result.small), (2, 1));
}

#[test]
fn the_southern_settler_finishes_the_third_city_instead_of_doubling_back() {
    let series = super::Series::Paired {
        opening: Opening::Authored,
        swap_countries: false,
        reverse_order: false,
    };
    let (game, survey) = super::survey_duel(STARTER, 510, series, true);
    let south = "player-2";
    let completion = game.events.third_city_turn[south];
    assert!(completion <= 45);
    let expansion = &game.events.third_expansion()[south];
    let founder = expansion["order"]["unit"].as_str().expect("founder");
    assert_eq!(expansion["finish"]["unit"], founder);
    assert_eq!(expansion["move"]["unit"], founder);
    assert!(
        game.events
            .settler_loss_turns
            .get(south)
            .is_none_or(|&turn| turn > completion)
    );
    let mut returns = Returns::default();
    returns.record(
        survey[south]["thirdStops"]
            .as_array()
            .expect("third city stops"),
    );
    assert_eq!(returns.small, 0);
}

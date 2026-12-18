use aonw_contract_mapping::{decode_game_state, encode_game_state};
use aonw_contracts::{CoordinateDto, GameStateDto};

use super::contract;

fn two_cities() -> GameStateDto {
    let mut source = contract();
    let mut second = source.cities[0].clone();
    "city-2".clone_into(&mut second.id);
    second.center = CoordinateDto { col: 4, row: 4 };
    second.controlled_hexes.clear();
    second.worked_hexes.clear();
    second.wonders.clear();
    second.preferred_expansion_hex = None;
    second.production_queue = None;
    source.cities.push(second);
    source
}

#[test]
fn founding_order_round_trips_independently_of_registry_order() {
    let mut source = two_cities();
    source.city_founding_order = Some(vec!["city-2".into(), "city-1".into()]);
    let json = source.to_json().expect("serialize");
    let parsed = GameStateDto::from_json(&json, json.len()).expect("parse");
    let state = decode_game_state(parsed).expect("decode");
    assert_eq!(state.cities()[0].id().as_str(), "city-1");
    assert_eq!(
        state.city_founding_order().expect("history")[0].as_str(),
        "city-2"
    );
    assert_eq!(
        encode_game_state(&state).city_founding_order,
        source.city_founding_order
    );
}

#[test]
fn older_snapshots_retain_the_absence_of_founding_history() {
    let json = contract().to_json().expect("serialize");
    assert!(!json.contains("cityFoundingOrder"));
    let parsed = GameStateDto::from_json(&json, json.len()).expect("parse");
    let state = decode_game_state(parsed).expect("decode");
    assert!(state.city_founding_order().is_none());
    assert!(encode_game_state(&state).city_founding_order.is_none());
}

#[test]
fn rejects_missing_repeated_unknown_and_invalid_city_ids() {
    for (order, path) in [
        (vec!["city-1"], "$.cityFoundingOrder"),
        (vec!["city-1", "city-1"], "$.cityFoundingOrder"),
        (vec!["city-2", "city-3"], "$.cityFoundingOrder"),
        (vec!["city-2", ""], "$.cityFoundingOrder[1]"),
    ] {
        let mut source = two_cities();
        source.city_founding_order = Some(order.into_iter().map(str::to_owned).collect());
        assert_eq!(
            decode_game_state(source)
                .expect_err("invalid sequence")
                .path(),
            path
        );
    }
}

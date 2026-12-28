use super::{UnitKindDto, contract, decode_game_state, encode_game_state};

#[test]
fn only_tanks_can_restore_a_fuel_limit_and_the_default_stays_implicit() {
    let mut data = contract();
    let original = serde_json::to_value(&data.units[0]).unwrap();
    assert!(original.get("fuelLimited").is_none());
    data.units[0].fuel_limited = true;
    assert!(decode_game_state(data.clone()).is_err());
    data.units[0].kind = UnitKindDto::Tank;
    let tank = serde_json::to_value(&data.units[0]).unwrap();
    assert_eq!(tank["fuelLimited"], true);
    let restored = decode_game_state(data).expect("fuel-limited tank");
    assert!(restored.units()[0].fuel_limited());
    assert!(encode_game_state(&restored).units[0].fuel_limited);
}

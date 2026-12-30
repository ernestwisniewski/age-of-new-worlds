use super::{OpenSession, PlayerId, SaveGameDto, content, decode_game_state, request};
use aonw_domain::{HexCoord, UnitId};
use aonw_local_runtime::{LocalRuntime, MoveUnitRequest, PersistenceError, UnitActionRequest};
use sha2::{Digest, Sha256};

fn record(session: OpenSession) -> String {
    let mut runtime = LocalRuntime::default();
    runtime.open(session).expect("open");
    let unit_id = UnitId::new("unit-1").expect("unit id");
    runtime
        .dispatch(&MoveUnitRequest {
            expected_revision: 0,
            unit_id: unit_id.clone(),
            target: HexCoord::new(1, 0),
        })
        .expect("move");
    runtime
        .dispatch(&MoveUnitRequest {
            expected_revision: 0,
            unit_id: unit_id.clone(),
            target: HexCoord::new(2, 0),
        })
        .expect("typed stale rejection");
    runtime
        .fortify_unit(&UnitActionRequest {
            expected_revision: 1,
            unit_id,
        })
        .expect("fortify");

    runtime.export_replay_json().expect("replay")
}

// Movement and fortification here leave production and turn resets untouched.
// With each original header, the bytes must still match the archived signature.
fn assert_historical_replay(replay: &str, behavior: u8, signature: &str) {
    let current = r#""behaviorFingerprint":"aonw-engine/0.1.0/behavior-12""#;
    assert_eq!(replay.matches(current).count(), 1);
    let archived = replay.replacen(
        current,
        &format!(r#""behaviorFingerprint":"aonw-engine/0.1.0/behavior-{behavior}""#),
        1,
    );
    assert_eq!(
        format!("{:x}", Sha256::digest(archived.as_bytes())),
        signature
    );
    let (map, rules) = content();
    assert!(matches!(
        LocalRuntime::verify_replay_json(map, rules, &archived),
        Err(PersistenceError::BehaviorFingerprintMismatch)
    ));
}

#[test]
fn new_world_replay_authenticates_the_founding_sequence() {
    let replay = record(request());
    assert!(replay.contains(r#""cityFoundingOrder":[]"#));
    assert_eq!(
        format!("{:x}", Sha256::digest(replay.as_bytes())),
        "c79df68e638ac6b6204bede6d62ab60680bebbd067c71ffd17bd208e1d338358"
    );
    assert_historical_replay(
        &replay,
        11,
        "ba8d617f486bef3581f1e20fdc125de664e87382d83e47d17bc34eeeb7ee721b",
    );
    assert_historical_replay(
        &replay,
        10,
        "649092a14441bb71b704c2536b3a70c31e0def8e04aecc88ada6e56f903de161",
    );
    assert_historical_replay(
        &replay,
        9,
        "434e38e3de6d4f1c6f996ef2cfc49aa44ae1a8fe96091c8a35b980df35423229",
    );
    assert_historical_replay(
        &replay,
        8,
        "b8d585b7bb0a675e56d6e02c78a6e5d5169aa63accf387bee011c771aa0224c3",
    );
    assert_historical_replay(
        &replay,
        7,
        "77cb695de74953918a57f50f2a40ea379aa027fa195f113e7d06a05d90b43e71",
    );
    assert_historical_replay(
        &replay,
        6,
        "6ae556881d506de0d0302ff6460273d3f7610a165fb1e1a606de2cd3acb50f89",
    );
    assert_historical_replay(
        &replay,
        5,
        "692c5e791852b3580138a412e72a4dc2ce38be2cf5eb7f7ea9271dcec236d90e",
    );
    let (map, rules) = content();
    LocalRuntime::verify_replay_json(map, rules, &replay).expect("new replay");
    let stripped = replay.replace(r#""cityFoundingOrder":[],"#, "");
    let (map, rules) = content();
    assert!(LocalRuntime::verify_replay_json(map, rules, &stripped).is_err());
}

#[test]
fn deterministic_replay_signature_is_stable() {
    // Bootstrap the old canonical shape, then verify every pre-chronology signature unchanged.
    let mut runtime = LocalRuntime::default();
    runtime.open(request()).expect("open");
    let mut save =
        SaveGameDto::from_json(&runtime.export_save_json().expect("save")).expect("contract");
    save.state.city_founding_order = None;
    let (map, rules) = content();
    let replay_json = record(OpenSession::from_state(
        map,
        rules,
        decode_game_state(save.state).expect("legacy state"),
        PlayerId::new("player-1").expect("player id"),
    ));
    assert!(!replay_json.contains("rngState"));
    assert!(!replay_json.contains("initialRngState"));
    // Current, version-tagged receipts preserve every outcome independently
    // of the historical verifier. These three commands have identical payloads
    // under both projections and perform no turn reset.
    assert_eq!(
        format!("{:x}", Sha256::digest(replay_json.as_bytes())),
        "473bc5b1c87c24197a8bfd06942a283abb33dc3b0620bdcfd912c4cf79d7b846"
    );
    assert_historical_replay(
        &replay_json,
        11,
        "38655c028c7bbf14952d87f05289c111a2a70092294e9e55cf4813aca77ab1f4",
    );
    assert_historical_replay(
        &replay_json,
        10,
        "e1b93d3c813847fce9856a9b7ef8b3ced2049c5dd7619eca11db6522f48a49d1",
    );
    assert_historical_replay(
        &replay_json,
        9,
        "16bf738ed2c622756497c33e3f9f687481f6362ba72eec29c707cd897e9ed50e",
    );
    assert_historical_replay(
        &replay_json,
        8,
        "960cd97c263e8041540480b7a4de69dd5f88c93c9d32090fec7dabcd69b01773",
    );
    assert_historical_replay(
        &replay_json,
        7,
        "0e3f40e0486918a77ca1a350ad8ae18956db329cafeb2fba981c67a4a2259484",
    );
    assert_historical_replay(
        &replay_json,
        6,
        "9c76a03b773a775ee19a28ad3bcd75e6fe6f22ded9e5e52418ddefb2e5041d87",
    );
    assert_historical_replay(
        &replay_json,
        5,
        "9c2a7a050935d5531aac3814b59a631039670a67273117be3ffaf94a2b2c3ba9",
    );
    let untagged = replay_json.replace(
        r#""recipientResultHash":"projection-2:"#,
        r#""recipientResultHash":""#,
    );
    let (map, rules) = content();
    LocalRuntime::verify_replay_json(map, rules, &untagged).expect("untagged receipts");
    assert_historical_replay(
        &untagged,
        4,
        "6d3b49bced756abd9dc9fb64cfeb6150e9afd2859f14c99811801d7e0745bd64",
    );
    assert_historical_replay(
        &untagged,
        5,
        "b2c8ebc10de9446ed5379fadd330dfbecfed88cbea236aa5b842fb3813b11a52",
    );
}

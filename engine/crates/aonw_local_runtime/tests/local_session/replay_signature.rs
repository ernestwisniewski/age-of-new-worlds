use super::{OpenSession, PlayerId, SaveGameDto, content, decode_game_state, request};
use aonw_domain::{HexCoord, UnitId};
use aonw_local_runtime::{LocalRuntime, MoveUnitRequest, UnitActionRequest};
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

#[test]
fn new_world_replay_authenticates_the_founding_sequence() {
    let replay = record(request());
    assert!(replay.contains(r#""cityFoundingOrder":[]"#));
    assert_eq!(
        format!("{:x}", Sha256::digest(replay.as_bytes())),
        "692c5e791852b3580138a412e72a4dc2ce38be2cf5eb7f7ea9271dcec236d90e"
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
        "9c2a7a050935d5531aac3814b59a631039670a67273117be3ffaf94a2b2c3ba9"
    );
    let historical = replay_json.replace(
        r#""recipientResultHash":"projection-2:"#,
        r#""recipientResultHash":""#,
    );
    let (map, rules) = content();
    LocalRuntime::verify_replay_json(map, rules, &historical).expect("untagged behavior-5 replay");
    let current_header = "\"behaviorFingerprint\":\"aonw-engine/0.1.0/behavior-5\"";
    assert_eq!(replay_json.matches(current_header).count(), 1);
    let previous = historical.replacen(
        current_header,
        "\"behaviorFingerprint\":\"aonw-engine/0.1.0/behavior-4\"",
        1,
    );
    assert_eq!(
        format!("{:x}", Sha256::digest(previous.as_bytes())),
        "6d3b49bced756abd9dc9fb64cfeb6150e9afd2859f14c99811801d7e0745bd64"
    );
    // The original behavior-5 signature remains a separate golden check.
    assert_eq!(
        format!("{:x}", Sha256::digest(historical.as_bytes())),
        "b2c8ebc10de9446ed5379fadd330dfbecfed88cbea236aa5b842fb3813b11a52"
    );
}

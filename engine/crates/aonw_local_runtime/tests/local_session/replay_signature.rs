use super::{content, request};
use aonw_domain::{HexCoord, UnitId};
use aonw_local_runtime::{LocalRuntime, MoveUnitRequest, UnitActionRequest};
use sha2::{Digest, Sha256};

#[test]
fn deterministic_replay_signature_is_stable() {
    let mut runtime = LocalRuntime::default();
    runtime.open(request()).expect("open");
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

    let replay_json = runtime.export_replay_json().expect("replay");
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

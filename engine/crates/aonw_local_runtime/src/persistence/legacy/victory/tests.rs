use sha2::{Digest, Sha256};

use super::{Facts, Kind, project};

fn facts() -> Facts {
    let source = include_str!(concat!(
        env!("CARGO_MANIFEST_DIR"),
        "/../../fixtures/client_protocol/observed_replay_frame_response.json"
    ));
    let mut frame: serde_json::Value = serde_json::from_str(source).unwrap();
    serde_json::from_value(frame["outcome"]["response"]["snapshot"]["victory"].take()).unwrap()
}

#[test]
fn historical_replay_frame_retains_the_exact_victory_digest() {
    let encoded = serde_json::to_vec(&project("human", &facts())).unwrap();
    // SHA-256 of the original serialized victory subobject before the HUD split.
    assert_eq!(
        format!("{:x}", Sha256::digest(encoded)),
        "4d085badfb97a82992c1daaf9d26adda8cb69acee2d9fb1b7a7618cfcf80cbfe"
    );
}

#[test]
fn historical_deadlines_and_culture_keep_their_priority_and_tie_breaks() {
    let mut current = facts();
    current.own_cultural.unique_stored_artifacts = 6;
    current.own_cultural.hold_turns = 3;
    let rival = &mut current.domination[0];
    rival.target_progress_percent = 100;
    rival.missing_control_hexes = 0;
    rival.controlled_passable_hexes = 36;
    rival.hold_turns = 3;
    assert_eq!(project("human", &current).status.kind, Kind::Domination);
    current.own_cultural.hold_turns = 4;
    let culture = project("human", &current);
    assert_eq!(culture.status.kind, Kind::Culture);
    assert_eq!(culture.guidance.goal, "holdArtifacts");
    assert_eq!(culture.guidance.remaining, 1);
    current.remaining_turns = Some(5);
    current.score_by_player_id.insert("human".to_owned(), 60);
    let deadline = project("human", &current);
    assert_eq!(deadline.status.kind, Kind::Score);
    assert!(deadline.status.critical);
    assert_eq!(deadline.status.leader_player_id, None);
    assert_eq!(deadline.guidance.goal, "awaitScore");
    assert_eq!(deadline.guidance.remaining, 5);
}

#[test]
fn historical_rival_warning_uses_exact_fractions_and_ignores_stale_holds() {
    for (required, percent, held, expected) in [
        (2, 89, 0, None),
        (2, 90, 99, Some(("approaching", 2))),
        (3, 94, 0, None),
        (3, 95, 99, Some(("approaching", 3))),
        (3, 100, 1, Some(("imminent", 2))),
        (5, 100, 2, Some(("holding", 3))),
        (5, 100, 4, Some(("imminent", 1))),
    ] {
        let mut current = facts();
        current.domination_required_hold_turns = required;
        current.domination[0].target_progress_percent = percent;
        current.domination[0].hold_turns = held;
        let old = project("human", &current);
        assert_eq!(
            old.guidance
                .threat
                .map(|value| (value.level, value.remaining_hold_turns)),
            expected,
        );
        assert_eq!(
            old.status.critical,
            expected.is_some_and(|(level, _)| level != "holding")
        );
    }
}

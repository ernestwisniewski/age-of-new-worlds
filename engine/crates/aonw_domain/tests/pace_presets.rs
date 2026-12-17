//! Keep the SDK's static transport data in sync with the canonical presets.

use aonw_domain::{GameLengthKind, MatchRules, PaceProfile};

const SDK_PRESETS: &str =
    include_str!("../../../../packages/aonw_engine_client/lib/src/protocol_pace_presets.dart");

#[test]
fn unlimited_preserves_the_existing_match_defaults() {
    assert_eq!(
        MatchRules::for_pace_profile(PaceProfile::Unlimited),
        MatchRules::default()
    );
}

#[test]
fn sdk_pace_table_matches_the_domain() {
    let mut rows = SDK_PRESETS
        .lines()
        .map(str::trim)
        .filter(|line| line.starts_with("AonwPaceProfile."));
    for (profile, key) in [
        (PaceProfile::Standard60, "standard60"),
        (PaceProfile::Normal90, "normal90"),
        (PaceProfile::Long120, "long120"),
    ] {
        let rules = MatchRules::for_pace_profile(profile);
        let length = rules.game_length();
        let victory = rules.victory();
        assert_eq!(length.kind(), GameLengthKind::TargetMinutes);
        assert_eq!(length.pace_profile(), profile);
        assert_eq!(victory.turn_limit(), length.turn_limit());
        assert_eq!(
            victory.score_fallback_enabled(),
            length.score_fallback_enabled()
        );
        assert_eq!(victory.hard_time_limit_minutes(), None);
        let expected = format!(
            "AonwPaceProfile.{key}: ({}, {}, {}, {}, {}),",
            length.target_minutes().unwrap(),
            length.turn_limit().unwrap(),
            length.score_fallback_enabled(),
            victory.domination_control_percent().as_str(),
            victory.domination_hold_turns(),
        );
        assert_eq!(rows.next(), Some(expected.as_str()));
    }
    assert_eq!(rows.next(), None);
}

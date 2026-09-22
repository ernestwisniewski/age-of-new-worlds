use aonw_domain::RuleNumber;

use super::{DominationThreatLevel as Threat, VictoryGoal as Goal};
use crate::CulturalVictoryProgress;
use crate::outcome::victory_progress::test_support::{entry, player, progress};

#[test]
fn territorial_goal_uses_exact_integer_thresholds_instead_of_rounded_percentages() {
    let actor = player("a");
    for (threshold, total, controlled, missing) in [
        ("60", 3, 1, 1),
        ("60.00000000000000000001", 100, 60, 1),
        ("59.99999999999999999999", 100, 59, 1),
        ("0.000001", 100, 0, 1),
        ("100", u32::MAX, u32::MAX - 1, 1),
        ("0.000001", u32::MAX, 0, 43),
    ] {
        let mut view = progress();
        view.domination_required_control_percent = RuleNumber::new(threshold).unwrap();
        let mut own = entry("a", controlled, 99);
        own.total_passable_hexes = total;
        view.domination = Box::new([own]);
        let before = view.clone();
        let guidance = view.guidance(&actor);
        assert_eq!(
            guidance.goal(),
            Goal::ExpandTerritory,
            "{threshold}/{total}"
        );
        assert_eq!(guidance.remaining(), missing, "{threshold}/{total}");
        assert!(guidance.threat().is_none());
        assert_eq!(view, before, "guidance is read-only");
    }
}

#[test]
fn territory_hold_and_readiness_saturate_without_predicting_a_winner() {
    let actor = player("a");
    let mut view = progress();
    for (held, goal, remaining) in [
        (0, Goal::HoldTerritory, 5),
        (4, Goal::HoldTerritory, 1),
        (5, Goal::Ready, 0),
        (u32::MAX, Goal::Ready, 0),
    ] {
        view.domination = Box::new([entry("a", 60, held)]);
        let guidance = view.guidance(&actor);
        assert_eq!((guidance.goal(), guidance.remaining()), (goal, remaining));
    }
}

#[test]
fn cultural_guidance_uses_only_the_recipients_collection_and_shared_priority() {
    let actor = player("a");
    let mut view = progress();
    for (stored, held, goal, remaining) in [
        (1, 99, Goal::CollectArtifacts, 5),
        (6, 0, Goal::HoldArtifacts, 5),
        (6, 4, Goal::HoldArtifacts, 1),
        (6, 5, Goal::Ready, 0),
        (u32::MAX, u32::MAX, Goal::Ready, 0),
    ] {
        view.own_cultural = CulturalVictoryProgress {
            unique_stored_artifacts: stored,
            hold_turns: held,
        };
        let guidance = view.guidance(&actor);
        assert_eq!((guidance.goal(), guidance.remaining()), (goal, remaining));
    }
    view.remaining_turns = Some(5);
    let guidance = view.guidance(&actor);
    assert_eq!(
        (guidance.goal(), guidance.remaining()),
        (Goal::AwaitScore, 5)
    );
    view.remaining_turns = Some(0);
    assert_eq!(view.guidance(&actor).remaining(), 0);
}

#[test]
fn threat_levels_share_the_compact_warning_and_discard_below_threshold_hold() {
    let actor = player("a");
    for (required, controlled, held, expected) in [
        (2, 53, 0, None),
        (2, 54, 99, Some((Threat::Approaching, 6, 2))),
        (3, 57, 99, Some((Threat::Approaching, 3, 3))),
        (3, 60, 0, Some((Threat::Imminent, 0, 3))),
        (5, 60, 2, Some((Threat::Holding, 0, 3))),
        (5, 60, 4, Some((Threat::Imminent, 0, 1))),
        (5, 60, u32::MAX, Some((Threat::Imminent, 0, 0))),
    ] {
        let mut view = progress();
        view.domination_required_hold_turns = required;
        view.domination = Box::new([entry("a", 10, 0), entry("b", controlled, held)]);
        let guidance = view.guidance(&actor);
        assert_eq!(
            guidance.threat().map(|value| (
                value.level(),
                value.missing_control_hexes(),
                value.remaining_hold_turns(),
            )),
            expected
        );
        if let Some(threat) = guidance.threat() {
            assert_eq!(threat.player_id(), &player("b"));
            assert_eq!(
                view.status(&actor).critical(),
                threat.level() != Threat::Holding
            );
        }
        assert!(view.guidance(&player("b")).threat().is_none());
    }
}

#[test]
fn own_priority_and_public_threat_remain_independent_with_deterministic_ties() {
    let mut view = progress();
    view.domination = Box::new([entry("c", 60, 3), entry("b", 60, 3)]);
    view.own_cultural = CulturalVictoryProgress {
        unique_stored_artifacts: 6,
        hold_turns: 4,
    };
    let guidance = view.guidance(&player("a"));
    assert_eq!(guidance.goal(), Goal::HoldArtifacts);
    assert_eq!(guidance.remaining(), 1);
    assert_eq!(guidance.threat().unwrap().player_id(), &player("b"));
}

#[test]
fn disabled_conditions_empty_maps_and_inactive_actors_do_not_invent_goals() {
    let actor = player("a");
    let mut view = progress();
    view.domination = Box::new([entry("b", 60, 4)]);
    assert_eq!(view.guidance(&actor).goal(), Goal::None);
    view.domination[0].total_passable_hexes = 0;
    assert_eq!(view.guidance(&actor).goal(), Goal::AwaitScore);
    assert!(view.guidance(&actor).threat().is_none());
    view.remaining_turns = None;
    assert_eq!(view.guidance(&actor).goal(), Goal::Conquest);
    view.conquest_enabled = false;
    view.domination_enabled = false;
    view.cultural_enabled = false;
    view.own_cultural.unique_stored_artifacts = 6;
    assert_eq!(view.guidance(&actor).goal(), Goal::None);
    assert!(view.guidance(&actor).threat().is_none());
}

use super::{CulturalVictoryProgress, DominationVictoryProgress, VictoryProgress};
use aonw_domain::{PlayerId, RuleNumber};
use std::collections::BTreeMap;

pub(super) fn player(id: &str) -> PlayerId {
    PlayerId::new(id).unwrap()
}

pub(super) fn progress() -> VictoryProgress {
    VictoryProgress {
        conquest_enabled: true,
        domination_enabled: true,
        domination_required_control_percent: RuleNumber::new("60").unwrap(),
        domination_required_hold_turns: 5,
        cultural_enabled: true,
        cultural_required_artifacts: 6,
        cultural_required_hold_turns: 5,
        score_fallback_enabled: true,
        turn_limit: Some(100),
        remaining_turns: Some(10),
        score_by_player_id: BTreeMap::from([(player("a"), 20), (player("b"), 30)]),
        domination: Box::new([entry("a", 10, 0), entry("b", 20, 0)]),
        own_cultural: CulturalVictoryProgress::default(),
        map_objectives: Box::new([]),
    }
}

pub(super) fn entry(id: &str, controlled: u32, hold: u32) -> DominationVictoryProgress {
    DominationVictoryProgress {
        player_id: player(id),
        controlled_passable_hexes: controlled,
        total_passable_hexes: 100,
        hold_turns: hold,
    }
}

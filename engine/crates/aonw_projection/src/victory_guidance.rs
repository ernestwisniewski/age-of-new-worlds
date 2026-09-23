use aonw_domain::PlayerId;
use aonw_engine::{DominationThreatLevel, VictoryGoal, VictoryGuidance};

/// Owned recipient-safe guidance from the shared engine policy.
#[derive(Clone, Debug, Default, Eq, PartialEq)]
pub struct PlayerVictoryGuidanceView {
    goal: VictoryGoal,
    remaining: u32,
    threat: Option<PlayerDominationThreatView>,
}

/// Public territorial threat; never includes a foreign cultural collection.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct PlayerDominationThreatView {
    player_id: PlayerId,
    level: DominationThreatLevel,
    missing_control_hexes: u32,
    remaining_hold_turns: u32,
}

impl From<VictoryGuidance<'_>> for PlayerVictoryGuidanceView {
    fn from(value: VictoryGuidance<'_>) -> Self {
        Self {
            goal: value.goal(),
            remaining: value.remaining(),
            threat: value.threat().map(|threat| PlayerDominationThreatView {
                player_id: threat.player_id().clone(),
                level: threat.level(),
                missing_control_hexes: threat.missing_control_hexes(),
                remaining_hold_turns: threat.remaining_hold_turns(),
            }),
        }
    }
}

impl PlayerVictoryGuidanceView {
    /// Returns the condition-specific recipient goal.
    #[must_use]
    pub const fn goal(&self) -> VictoryGoal {
        self.goal
    }
    /// Returns the engine-computed remaining hexes, artifacts or turns.
    #[must_use]
    pub const fn remaining(&self) -> u32 {
        self.remaining
    }
    /// Returns a disclosed rival territorial threat, if any.
    #[must_use]
    pub const fn threat(&self) -> Option<&PlayerDominationThreatView> {
        self.threat.as_ref()
    }
}

impl PlayerDominationThreatView {
    /// Returns the disclosed participant creating territorial pressure.
    #[must_use]
    pub const fn player_id(&self) -> &PlayerId {
        &self.player_id
    }
    /// Returns urgency from the shared engine warning policy.
    #[must_use]
    pub const fn level(&self) -> DominationThreatLevel {
        self.level
    }
    /// Returns exact additional controlled passable hexes needed.
    #[must_use]
    pub const fn missing_control_hexes(&self) -> u32 {
        self.missing_control_hexes
    }
    /// Returns remaining consecutive hold turns, or the full requirement below threshold.
    #[must_use]
    pub const fn remaining_hold_turns(&self) -> u32 {
        self.remaining_hold_turns
    }
}

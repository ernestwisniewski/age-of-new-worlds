use aonw_domain::PlayerId;

use super::{DominationVictoryProgress, VictoryProgress, VictoryStatusKind};

/// Recipient's next objective for the condition selected by the shared HUD policy.
#[derive(Clone, Copy, Debug, Default, Eq, PartialEq)]
pub enum VictoryGoal {
    /// No applicable condition or active recipient progress.
    #[default]
    None,
    /// Eliminate remaining opponents through the authoritative conquest rules.
    Conquest,
    /// Gain the remaining number of passable controlled hexes.
    ExpandTerritory,
    /// Keep territorial control for the remaining consecutive turns.
    HoldTerritory,
    /// Store the remaining number of distinct artifact types.
    CollectArtifacts,
    /// Keep the full collection for the remaining consecutive turns.
    HoldArtifacts,
    /// Reach the public score deadline in the remaining turns.
    AwaitScore,
    /// The selected threshold and hold duration are already satisfied.
    Ready,
}

/// Public territorial pressure relative to the configured victory threshold.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum DominationThreatLevel {
    /// Close to the threshold under the shared short-hold warning policy.
    Approaching,
    /// Above the threshold, with more time than the critical warning permits.
    Holding,
    /// Above the threshold under the shared critical warning policy.
    Imminent,
}

/// A public rival threat. No foreign cultural or private economic state is read.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct DominationThreat<'a> {
    player_id: &'a PlayerId,
    level: DominationThreatLevel,
    missing_control_hexes: u32,
    remaining_hold_turns: u32,
}

impl<'a> DominationThreat<'a> {
    /// Returns the public participant creating territorial pressure.
    #[must_use]
    pub const fn player_id(self) -> &'a PlayerId {
        self.player_id
    }
    /// Returns the engine-owned urgency category.
    #[must_use]
    pub const fn level(self) -> DominationThreatLevel {
        self.level
    }
    /// Returns the exact additional passable hexes required to meet the threshold.
    #[must_use]
    pub const fn missing_control_hexes(self) -> u32 {
        self.missing_control_hexes
    }
    /// Returns remaining hold turns, or the full requirement while below threshold.
    #[must_use]
    pub const fn remaining_hold_turns(self) -> u32 {
        self.remaining_hold_turns
    }
}

/// Detailed recipient guidance computed from the same progress as compact status.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct VictoryGuidance<'a> {
    goal: VictoryGoal,
    remaining: u32,
    threat: Option<DominationThreat<'a>>,
}

impl<'a> VictoryGuidance<'a> {
    /// Returns the recipient's next objective.
    #[must_use]
    pub const fn goal(self) -> VictoryGoal {
        self.goal
    }
    /// Returns remaining hexes, artifact types, or turns according to the goal.
    /// None, conquest and ready carry zero rather than a fabricated estimate.
    #[must_use]
    pub const fn remaining(self) -> u32 {
        self.remaining
    }
    /// Returns a disclosed territorial threat independently of the recipient goal.
    #[must_use]
    pub const fn threat(self) -> Option<DominationThreat<'a>> {
        self.threat
    }
}

impl VictoryProgress {
    /// Explains the next goal and public territorial pressure without new game rules.
    #[must_use]
    pub fn guidance(&self, actor: &PlayerId) -> VictoryGuidance<'_> {
        let (goal, remaining) = match self.status(actor).kind() {
            VictoryStatusKind::None => (VictoryGoal::None, 0),
            VictoryStatusKind::Conquest => (VictoryGoal::Conquest, 0),
            VictoryStatusKind::Score => (
                VictoryGoal::AwaitScore,
                self.remaining_turns.unwrap_or_default(),
            ),
            VictoryStatusKind::Culture => self.cultural_goal(),
            VictoryStatusKind::Domination => self.territorial_goal(actor),
        };
        VictoryGuidance {
            goal,
            remaining,
            threat: self.territorial_threat(actor),
        }
    }

    fn cultural_goal(&self) -> (VictoryGoal, u32) {
        let missing = self
            .cultural_required_artifacts
            .saturating_sub(self.own_cultural.unique_stored_artifacts);
        if missing > 0 {
            return (VictoryGoal::CollectArtifacts, missing);
        }
        hold_goal(
            VictoryGoal::HoldArtifacts,
            self.cultural_required_hold_turns,
            self.own_cultural.hold_turns,
        )
    }

    fn territorial_goal(&self, actor: &PlayerId) -> (VictoryGoal, u32) {
        let Some(own) = self
            .domination
            .iter()
            .find(|entry| &entry.player_id == actor && entry.total_passable_hexes > 0)
        else {
            return (VictoryGoal::None, 0);
        };
        let missing = self.missing_control_hexes(own);
        if missing > 0 {
            return (VictoryGoal::ExpandTerritory, missing);
        }
        hold_goal(
            VictoryGoal::HoldTerritory,
            self.domination_required_hold_turns,
            own.hold_turns,
        )
    }

    fn territorial_threat(&self, actor: &PlayerId) -> Option<DominationThreat<'_>> {
        let rival = self.domination_leader(Some(actor))?;
        let at_threshold = self.at_domination_threshold(rival);
        let critical = self.opponent_threat(rival);
        let level = match (at_threshold, critical) {
            (true, true) => DominationThreatLevel::Imminent,
            (true, false) => DominationThreatLevel::Holding,
            (false, true) => DominationThreatLevel::Approaching,
            (false, false) => return None,
        };
        Some(DominationThreat {
            player_id: &rival.player_id,
            level,
            missing_control_hexes: self.missing_control_hexes(rival),
            remaining_hold_turns: self
                .domination_required_hold_turns
                .saturating_sub(if at_threshold { rival.hold_turns } else { 0 }),
        })
    }

    fn missing_control_hexes(&self, entry: &DominationVictoryProgress) -> u32 {
        // A bounded lower-bound search uses the exact same decimal comparison
        // as settlement. No rounded percentage can cross a fractional threshold.
        let mut low = 0;
        let mut high = entry.total_passable_hexes;
        while low < high {
            let mid = low + (high - low) / 2;
            if self
                .domination_required_control_percent
                .percent_requirement_met(mid, entry.total_passable_hexes)
            {
                high = mid;
            } else {
                low = mid + 1;
            }
        }
        low.saturating_sub(entry.controlled_passable_hexes)
    }
}

fn hold_goal(goal: VictoryGoal, required: u32, held: u32) -> (VictoryGoal, u32) {
    let remaining = required.saturating_sub(held);
    if remaining == 0 {
        (VictoryGoal::Ready, 0)
    } else {
        (goal, remaining)
    }
}

#[cfg(test)]
mod tests;

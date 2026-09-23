use serde::{Deserialize, Serialize};

/// Next recipient objective chosen by the engine's victory priority policy.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Default, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum VictoryGoalDto {
    #[default]
    None,
    Conquest,
    ExpandTerritory,
    HoldTerritory,
    CollectArtifacts,
    HoldArtifacts,
    AwaitScore,
    Ready,
}

/// Urgency of a disclosed territorial threat.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum DominationThreatLevelDto {
    Approaching,
    Holding,
    Imminent,
}

/// Detailed public rival threat without private cultural or economic data.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct DominationThreatDto {
    /// Disclosed participant creating territorial pressure.
    pub player_id: String,
    /// Engine-owned urgency category.
    pub level: DominationThreatLevelDto,
    /// Exact additional controlled passable hexes needed to meet the threshold.
    pub missing_control_hexes: u32,
    /// Remaining consecutive hold turns, or the full requirement below threshold.
    pub remaining_hold_turns: u32,
}

/// Goal and counts computed by Rust; clients only format these values.
#[derive(Clone, Debug, Default, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct VictoryGuidanceDto {
    /// Condition-specific objective.
    pub goal: VictoryGoalDto,
    /// Remaining hexes, distinct artifact types, or turns according to the goal.
    pub remaining: u32,
    /// Public territorial pressure independent of the recipient's own goal.
    #[serde(deserialize_with = "Option::deserialize")]
    pub threat: Option<DominationThreatDto>,
}

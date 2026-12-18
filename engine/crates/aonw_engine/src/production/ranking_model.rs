use aonw_domain::{CityBuildingType, CityId};

/// Recipient-owned building scores in canonical content order.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ProductionBuildingRanks {
    /// Canonical revision used for both output and completion estimates.
    pub revision: u64,
    /// Controlled city whose territory and production determine the scores.
    pub city_id: CityId,
    /// One score set per building, independent of current command availability.
    pub buildings: Box<[ProductionBuildingRank]>,
}

/// Independent strategic scores for a single building.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct ProductionBuildingRank {
    /// Stable content identity.
    pub building: CityBuildingType,
    /// Completion-time tie breaker; unavailable output uses the reference sentinel.
    pub turns_for_score: i64,
    /// Combined strategic output, return and speed.
    pub recommended: i64,
    /// Strategic output per production turn.
    pub best_return: i64,
    /// Growth-focused priority.
    pub growth: i64,
    /// Industry-focused priority.
    pub industry: i64,
    /// Science-focused priority.
    pub science: i64,
    /// Defense-focused priority.
    pub defense_military: i64,
    /// Economy-focused priority.
    pub economy: i64,
}

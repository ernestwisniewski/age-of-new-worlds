use aonw_domain::{CityId, UnitId, UnitKind};

use crate::UnitWorkState;

/// Read-only request for the authenticated recipient's complete empire.
#[derive(Clone, Copy, Debug)]
pub struct EmpireOverviewQuery {
    pub(super) expected_revision: u64,
}

impl EmpireOverviewQuery {
    /// Binds inspection to a canonical revision.
    #[must_use]
    pub const fn new(expected_revision: u64) -> Self {
        Self { expected_revision }
    }
}

/// Aggregate own-empire evidence for overview and comparison interfaces.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct EmpireOverview {
    /// Revision whose state was inspected.
    pub revision: u64,
    /// Exact checked totals, without client-side rule reconstruction.
    pub statistics: EmpireStatistics,
    /// Owned units in canonical state order.
    pub units: Box<[EmpireUnitSummary]>,
    /// Owned cities ordered by population, production, name and ID.
    pub cities: Box<[EmpireCitySummary]>,
}

/// Counts are scoped to owned entities, including those outside current visibility.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Default, Eq, PartialEq)]
pub struct EmpireStatistics {
    pub units: u64,
    pub ready_units: u64,
    pub ordered_units: u64,
    pub waiting_units: u64,
    pub cities: u64,
    pub population: i64,
    pub buildings: u64,
    pub territory_hexes: u64,
    pub producing_cities: u64,
    pub stored_artifacts: u64,
}

/// An owned unit's current attention state; selection still uses the recipient map.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct EmpireUnitSummary {
    pub unit_id: UnitId,
    pub kind: UnitKind,
    pub work: UnitWorkState,
}

/// Current city comparison values from authoritative settlement calculations.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct EmpireCitySummary {
    pub city_id: CityId,
    pub population: i64,
    pub buildings: u64,
    pub territory_hexes: u64,
    pub stored_artifacts: u64,
    pub producing: bool,
    /// Actual amount deposited in food storage, including stability effects.
    pub food: i64,
    /// Base city production; target-specific bonuses remain in production inspection.
    pub production: i64,
    /// City income including its active wealth project, before empire upkeep.
    pub gold: i64,
    pub defense: i64,
    /// Current science including artifacts, wonders and the active research project.
    pub science: i64,
}

use serde::{Deserialize, Serialize};

/// Recipient-owned empire totals.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct EmpireStatisticsDto {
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

/// Recipient-owned city comparison from canonical settlement.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct EmpireCitySummaryDto {
    pub city_id: String,
    pub population: i64,
    pub buildings: u64,
    pub territory_hexes: u64,
    pub stored_artifacts: u64,
    pub producing: bool,
    pub food: i64,
    pub production: i64,
    pub gold: i64,
    pub defense: i64,
    pub science: i64,
}

/// Recipient-owned unit work summary.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct EmpireUnitSummaryDto {
    pub unit_id: String,
    pub kind: crate::UnitKindDto,
    pub work: UnitWorkStateDto,
}

/// Canonical unit work, independent of session command availability.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum UnitWorkStateDto {
    Ready,
    Ordered,
    Waiting,
}

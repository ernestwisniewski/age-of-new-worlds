use crate::CoordinateDto;
use serde::{Deserialize, Serialize};

/// Explicit, read-only territory selection for a founding preview.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct CityFoundingPreviewDto {
    /// An empty selection explicitly overrides the saved draft.
    pub selected_controlled_hexes: Vec<CoordinateDto>,
    /// One proposed change, or null to validate the selection as supplied.
    #[serde(deserialize_with = "Option::deserialize")]
    pub toggle: Option<CoordinateDto>,
}

/// Read-only queries available to local clients.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(
    tag = "type",
    rename_all = "camelCase",
    rename_all_fields = "camelCase",
    deny_unknown_fields
)]
pub enum ClientQueryDto {
    /// Recipient-owned durable milestones, filtered and newest first.
    ActivityHistory {
        expected_revision: u64,
        #[serde(deserialize_with = "Option::deserialize")]
        before_sequence: Option<u64>,
        #[serde(deserialize_with = "Option::deserialize")]
        category: Option<crate::activity::ActivityCategoryDto>,
    },
    /// Per-turn counts across the entire retained recipient journal.
    ActivityTimeline { expected_revision: u64 },
    /// Resource choices scoped to the authenticated recipient and a known contact.
    ResourceTradeOffers {
        expected_revision: u64,
        counterpart_player_id: String,
    },
    /// Bounded bilateral history belonging to the authenticated recipient.
    DiplomacyHistory {
        expected_revision: u64,
        counterpart_player_id: String,
        #[serde(deserialize_with = "Option::deserialize")]
        before_ordinal: Option<u64>,
    },
    /// Recipient-owned empire census and city comparison.
    EmpireOverview { expected_revision: u64 },
    /// Discovered city-site and growth markings.
    CityPlanning { expected_revision: u64 },
    /// Ordered manual work for the authenticated actor.
    PendingTurnActions { expected_revision: u64 },
    /// Returns the actor-filtered profile of one map hex.
    HexInspection {
        expected_revision: u64,
        coordinate: CoordinateDto,
    },
    /// Returns every technology with current availability, cost, and progress.
    ResearchOptions { expected_revision: u64 },
    /// Returns legal initial territory choices for one founder.
    CityFoundingOptions {
        /// Revision observed by the client.
        expected_revision: u64,
        /// Controlled settler or commander carrying settlers.
        founder_unit_id: String,
        /// Omit or set to null to restore the founder's saved selection.
        #[serde(skip_serializing_if = "Option::is_none")]
        draft: Option<CityFoundingPreviewDto>,
    },
    /// Returns controlled, manual, and effective worked coordinates.
    CityWorkedHexOptions {
        /// Revision observed by the client.
        expected_revision: u64,
        /// Controlled city.
        city_id: String,
    },
    /// Returns deterministically ranked territory-expansion candidates.
    CityExpansionOptions {
        /// Revision observed by the client.
        expected_revision: u64,
        /// Controlled city.
        city_id: String,
    },
    /// Returns a complete display-ready tile yield for one city.
    CityYield {
        /// Revision observed by the client.
        expected_revision: u64,
        /// Controlled city.
        city_id: String,
    },
    /// Returns the complete current economy of one controlled city.
    CityEconomyDetails {
        expected_revision: u64,
        city_id: String,
    },
    /// Returns actor-owned strategic resource output after technology gates.
    StrategicResourceProjection {
        /// Revision observed by the client.
        expected_revision: u64,
    },
    /// Returns complete production choices and blockers for one city.
    ProductionOptions {
        expected_revision: u64,
        city_id: String,
    },
    /// Returns effects of a selected target for a controlled city.
    ProductionDetails {
        expected_revision: u64,
        city_id: String,
        target: crate::CityProductionTargetDto,
    },
    /// Returns authoritative priorities for every building.
    ProductionBuildingRanks {
        expected_revision: u64,
        city_id: String,
    },
    /// Returns routine actions for one recipient-owned selected unit.
    UnitActionOptions {
        expected_revision: u64,
        unit_id: String,
    },
    /// Returns current worker actions and an engine-selected automation target.
    WorkerOptions {
        expected_revision: u64,
        unit_id: String,
    },
    /// Returns effective combat stats and damage bounds without RNG evidence.
    CombatPreview {
        /// Revision observed by the client.
        expected_revision: u64,
        /// Controlled attacking unit.
        attacker_unit_id: String,
        /// Visible target coordinate.
        defender: CoordinateDto,
    },
    /// Returns every current-turn reachable coordinate.
    Reachable {
        /// Revision observed by the client.
        expected_revision: u64,
        /// Unit inspected by the query.
        unit_id: String,
    },
    /// Plans a deterministic route toward one coordinate.
    RoutePlan {
        /// Revision observed by the client.
        expected_revision: u64,
        /// Unit inspected by the query.
        unit_id: String,
        /// Requested target.
        target: CoordinateDto,
    },
    /// Returns engine-owned logistics options for one controlled unit.
    UnitLogisticsOptions {
        /// Revision observed by the client.
        expected_revision: u64,
        /// Unit inspected by the query.
        unit_id: String,
    },
}

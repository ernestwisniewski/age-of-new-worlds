use serde::{Deserialize, Serialize};

use super::WorkerJobViewDto;
use crate::{
    ArmyTroopDto, BypassStopDto, CoordinateDto, MovementStepDto, SupplyReturnStopDto, UnitKindDto,
    UnitPostureDto,
};

/// Recipient-safe unit read model.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct PlayerUnitViewDto {
    /// Unit identifier.
    pub id: String,
    /// Visible owning player.
    pub owner_player_id: String,
    /// Stable unit kind.
    pub kind: UnitKindDto,
    /// Authored display name.
    pub name: String,
    /// Current map coordinate.
    pub coordinate: CoordinateDto,
    /// Fixed-point movement balance.
    pub movement_units: u32,
    /// Persistent unit posture.
    pub posture: UnitPostureDto,
    /// Public combat health when the unit type uses explicit health.
    pub hit_points: Option<u32>,
    /// Authoritative maximum combat health in the unit's current progression state.
    pub maximum_hit_points: Option<u32>,
    /// Publicly visible carried artifact, when present.
    pub carried_artifact_id: Option<String>,
    /// Exact recipient-inspectable coordinates currently threatened by this unit.
    pub threatened_hexes: Vec<CoordinateDto>,
    /// Complete private command and progression state for a recipient-owned unit.
    #[serde(default, deserialize_with = "OwnedUnitDetailsViewDto::read_private")]
    pub owned_details: Option<OwnedUnitDetailsViewDto>,
}

/// Complete unit state disclosed only to the owning recipient.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
#[expect(
    clippy::struct_excessive_bools,
    reason = "The wire contract exposes independent unit capabilities and supply."
)]
pub struct OwnedUnitDetailsViewDto {
    /// Omitted unless supplies currently reach this owner's unit.
    #[serde(
        default,
        skip_serializing_if = "std::ops::Not::not",
        deserialize_with = "crate::supplied"
    )]
    pub has_army_supply: bool,
    /// Omitted unless a unit that can receive supplies currently lacks them.
    #[serde(
        default,
        skip_serializing_if = "std::ops::Not::not",
        deserialize_with = "crate::supplied"
    )]
    pub needs_army_supply: bool,
    /// Last return interruption, only while still out of supply and without a new order.
    #[serde(
        default,
        skip_serializing_if = "Option::is_none",
        deserialize_with = "SupplyReturnStopDto::when_present"
    )]
    pub supply_return_stop: Option<SupplyReturnStopDto>,
    /// Interrupted road bypass, disclosed only to the worker's owner.
    #[serde(
        default,
        skip_serializing_if = "Option::is_none",
        deserialize_with = "BypassStopDto::when_present"
    )]
    pub bypass_stop: Option<BypassStopDto>,
    /// Interrupted road repair, disclosed only to the worker's owner.
    #[serde(
        default,
        skip_serializing_if = "Option::is_none",
        deserialize_with = "BypassStopDto::repair_when_present"
    )]
    pub repair_stop: Option<BypassStopDto>,
    /// Interrupted field improvement repair, disclosed only to the worker's owner.
    #[serde(
        default,
        skip_serializing_if = "Option::is_none",
        deserialize_with = "BypassStopDto::repair_when_present"
    )]
    pub improvement_repair_stop: Option<BypassStopDto>,
    /// Authoritative canOfferCityFounding affordance.
    pub can_offer_city_founding: bool,
    /// Authoritative canExcavateArtifact affordance.
    pub can_excavate_artifact: bool,
    /// Authoritative canStoreArtifact affordance.
    pub can_store_artifact: bool,

    /// Army composition in canonical troop order.
    pub army: Vec<ArmyTroopDto>,
    /// Persisted manual route, when one is queued.
    pub queued_path: Option<QueuedRouteViewDto>,
    /// Persisted merchant route, when assigned.
    pub merchant_trade_route: Option<MerchantRouteViewDto>,
    /// Current worker construction.
    pub worker_job: Option<WorkerJobViewDto>,
    /// Current city-founding work.
    pub city_founding_job: Option<CityFoundingJobViewDto>,
    /// Current worker assignment.
    pub worker_assignment: Option<CoordinateDto>,
    /// Artifact currently being excavated.
    pub excavating_artifact_id: Option<String>,
    /// Remaining improvement charges for workers.
    pub worker_build_charges: u32,
    /// Accumulated unit experience.
    pub experience_points: u32,
}

impl OwnedUnitDetailsViewDto {
    fn read_private<'de, D: serde::Deserializer<'de>>(
        deserializer: D,
    ) -> Result<Option<Self>, D::Error> {
        let details = Option::<Self>::deserialize(deserializer)?;
        if details.as_ref().is_some_and(|unit| {
            let busy = unit.queued_path.is_some()
                || unit.merchant_trade_route.is_some()
                || unit.city_founding_job.is_some()
                || unit.worker_job.is_some()
                || unit.worker_assignment.is_some()
                || unit.excavating_artifact_id.is_some();
            let worker_stops = [
                unit.bypass_stop,
                unit.repair_stop,
                unit.improvement_repair_stop,
            ]
            .into_iter()
            .flatten()
            .count();
            (unit.supply_return_stop.is_some()
                && (busy || !unit.needs_army_supply || unit.has_army_supply))
                || (worker_stops > 0 && (busy || unit.needs_army_supply || unit.has_army_supply))
                || worker_stops > 1
        }) {
            return Err(serde::de::Error::custom("inconsistent supply stop"));
        }
        Ok(details)
    }
}

/// Recipient-owned city-founding activity retained by a settler.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct CityFoundingJobViewDto {
    /// Planned city center.
    pub center: CoordinateDto,
    /// Canonically ordered planned non-center territory.
    pub controlled_hexes: Vec<CoordinateDto>,
    /// Turns still required.
    pub remaining_turns: u32,
    /// Original activity duration.
    pub total_turns: u32,
}

/// A recipient-owned queued path with current authoritative presentation.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct QueuedRouteViewDto {
    /// True only for an explicitly confirmed return to supply.
    #[serde(
        default,
        skip_serializing_if = "std::ops::Not::not",
        deserialize_with = "crate::supplied"
    )]
    pub supply_recovery: bool,
    /// Target column.
    pub target_col: i32,
    /// Target row.
    pub target_row: i32,
    /// Unchanged persisted movement steps.
    pub steps: Vec<MovementStepDto>,
    /// Calendar turns, with zero for the traversed prefix.
    pub step_turns: Vec<u32>,
    /// Destination-step indices of recipient-known operational road edges.
    pub road_step_indices: Vec<u32>,
}

/// A recipient-owned merchant itinerary with current authoritative presentation.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct MerchantRouteViewDto {
    /// Origin city identity.
    pub origin_city_id: String,
    /// Destination city identity.
    pub destination_city_id: String,
    /// Unchanged persisted movement steps.
    pub steps: Vec<MovementStepDto>,
    /// Persisted transport identity, which may precede a future replan.
    pub transport_network_fingerprint: String,
    /// Calendar turns, with zero for the traversed prefix.
    pub step_turns: Vec<u32>,
    /// Destination-step indices of recipient-known operational road edges.
    pub road_step_indices: Vec<u32>,
}

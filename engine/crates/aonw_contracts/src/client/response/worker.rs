use serde::{Deserialize, Serialize};

use crate::{CoordinateDto, FieldImprovementKindDto, TransportConditionDto};

/// Recipient-safe dynamic field improvement.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(remote = "Self", rename_all = "camelCase", deny_unknown_fields)]
pub struct FieldImprovementViewDto {
    /// Improved coordinate.
    pub coordinate: CoordinateDto,
    /// Improvement identity.
    pub improvement: FieldImprovementKindDto,
    /// Whether this improvement belongs to the current recipient.
    pub owned_by_recipient: bool,
    /// Present only on damaged improvements. Omitted on all historical states.
    #[serde(
        default,
        skip_serializing_if = "std::ops::Not::not",
        deserialize_with = "crate::supplied"
    )]
    pub pillaged: bool,
}

impl Serialize for FieldImprovementViewDto {
    fn serialize<S: serde::Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        Self::serialize(self, serializer)
    }
}

impl<'de> Deserialize<'de> for FieldImprovementViewDto {
    fn deserialize<D: serde::Deserializer<'de>>(input: D) -> Result<Self, D::Error> {
        let field = Self::deserialize(input)?;
        if field.pillaged && !field.improvement.can_be_pillaged() {
            return Err(serde::de::Error::custom("unsupported pillaged improvement"));
        }
        Ok(field)
    }
}

/// Recipient-safe dynamic road segment.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(remote = "Self", rename_all = "camelCase", deny_unknown_fields)]
pub struct RoadViewDto {
    /// Road coordinate.
    pub coordinate: CoordinateDto,
    /// Current operational condition.
    pub condition: TransportConditionDto,
    /// Absent for another player's roads and non-operational segments.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub network: Option<RoadNetworkStatusDto>,
    /// Present only on the builder's damaged road, including outside current sight.
    #[serde(
        default,
        skip_serializing_if = "std::ops::Not::not",
        deserialize_with = "crate::supplied"
    )]
    pub owned_damage: bool,
}

impl Serialize for RoadViewDto {
    fn serialize<S: serde::Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        Self::serialize(self, serializer)
    }
}

impl<'de> Deserialize<'de> for RoadViewDto {
    fn deserialize<D: serde::Deserializer<'de>>(input: D) -> Result<Self, D::Error> {
        let road = Self::deserialize(input)?;
        let invalid = match road.condition {
            TransportConditionDto::Operational => road.owned_damage,
            TransportConditionDto::Pillaged => road.network.is_some(),
        };
        if invalid {
            return Err(serde::de::Error::custom("inconsistent road condition"));
        }
        Ok(road)
    }
}

/// Role of an owned operational road in the current player's network.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum RoadNetworkStatusDto {
    /// A component serving at least two cities.
    Connected,
    /// An enemy land force currently blocks this segment.
    Blockaded,
    /// This road currently provides no intercity connection.
    Isolated,
}

/// Current worker job visible to its recipient.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(
    tag = "type",
    rename_all = "camelCase",
    rename_all_fields = "camelCase",
    deny_unknown_fields
)]
pub enum WorkerJobViewDto {
    /// Field-improvement construction.
    FieldImprovement {
        /// Job coordinate.
        target: CoordinateDto,
        /// Improvement being built.
        improvement: FieldImprovementKindDto,
        /// Turns remaining.
        remaining_turns: u32,
        /// Original duration.
        total_turns: u32,
    },
    /// The approved route suffix to the owner's damaged field improvement.
    #[serde(deserialize_with = "crate::canonical::repair::read_job")]
    ImprovementRepair {
        /// Worker's current site.
        target: CoordinateDto,
        /// Approved route suffix ending on the damaged improvement.
        path: Vec<CoordinateDto>,
        /// Turns until the repair settles.
        remaining_turns: u32,
        /// Original turn estimate.
        total_turns: u32,
        /// Original improvement to repair at the destination.
        improvement: FieldImprovementKindDto,
    },
    /// The remaining route to an owned damaged road, including the current hex.
    RoadRepair {
        /// Worker's current site.
        target: CoordinateDto,
        /// Approved route suffix ending on the damaged road.
        #[serde(deserialize_with = "crate::canonical::repair::repair_path")]
        path: Vec<CoordinateDto>,
        /// Turns until the repair settles.
        remaining_turns: u32,
        /// Original turn estimate.
        total_turns: u32,
    },
    /// Road construction.
    RoadConstruction {
        /// Destination city or anchor city of an ongoing bypass.
        #[serde(default, skip_serializing_if = "Option::is_none")]
        destination: Option<String>,
        /// Final construction site of an ongoing supply bypass.
        #[serde(
            default,
            skip_serializing_if = "Option::is_none",
            deserialize_with = "CoordinateDto::road_site_when_present"
        )]
        bypass: Option<CoordinateDto>,
        /// Remaining corridor, beginning at the worker.
        #[serde(default, skip_serializing_if = "Vec::is_empty")]
        path: Vec<CoordinateDto>,
        /// Job coordinate.
        target: CoordinateDto,
        /// Turns remaining.
        remaining_turns: u32,
        /// Original duration.
        total_turns: u32,
    },
}

/// Why the owner may wish to review the current road order.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum BypassReviewReasonDto {
    /// The approved corridor is still useful.
    OnTrack,
    /// The remaining corridor has a known obstacle or threat.
    Unsafe,
    /// The bypass no longer restores a lost connection.
    Unneeded,
    /// A more useful route can replace the current one.
    BetterRoute,
}

/// Remaining work and projected benefit of the approved bypass.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct BypassReviewDto {
    /// Assessment at the queried revision.
    pub reason: BypassReviewReasonDto,
    /// Remaining duration including work in progress.
    pub turns: u32,
    /// Cut units expected to regain supply.
    pub restored_units: u32,
    /// Road segments still to build.
    pub segments: u32,
}

impl BypassReviewDto {
    pub(super) fn when_present<'de, D: serde::Deserializer<'de>>(
        input: D,
    ) -> Result<Option<Self>, D::Error> {
        let review: Self =
            crate::canonical::deserialize_object(input, "a road bypass review object")?;
        if review.turns == 0
            || !usize::try_from(review.segments)
                .is_ok_and(|n| n <= crate::MAX_QUEUED_PATH_STEP_COUNT)
            || !usize::try_from(review.restored_units)
                .is_ok_and(|n| n <= crate::MAX_GAME_STATE_UNIT_COUNT)
        {
            return Err(serde::de::Error::custom("invalid road bypass review"));
        }
        Ok(Some(review))
    }
}

/// A safe, revision-bound worker route and the supply restored by its repair.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct RoadRepairPlanDto {
    /// Current position through the owned damaged road, inclusive.
    #[serde(deserialize_with = "crate::canonical::repair::repair_path")]
    pub path: Vec<CoordinateDto>,
    /// Expected turn advances until the segment opens.
    pub turns: u32,
    /// Cities regaining a connection bonus.
    pub cities: u32,
    /// Units regaining delivery at their current positions.
    pub units: u32,
}

pub(super) fn repair_plans<'de, D: serde::Deserializer<'de>>(
    input: D,
) -> Result<Vec<RoadRepairPlanDto>, D::Error> {
    let plans = Vec::<RoadRepairPlanDto>::deserialize(input)?;
    if plans.is_empty() || plans.len() > 8 {
        return Err(serde::de::Error::custom("invalid repair plan count"));
    }
    let mut endpoints = std::collections::BTreeSet::new();
    for plan in &plans {
        let Some(end) = plan.path.last() else {
            return Err(serde::de::Error::custom("empty repair route"));
        };
        if !endpoints.insert((end.col, end.row))
            || usize::try_from(plan.turns).ok() != Some(plan.path.len() - 1)
            || !usize::try_from(plan.units).is_ok_and(|n| n <= crate::MAX_GAME_STATE_UNIT_COUNT)
        {
            return Err(serde::de::Error::custom("invalid road repair plan"));
        }
    }
    Ok(plans)
}

/// A server-computed city route or supply bypass. City centers are not built on.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct RoadPlanDto {
    /// City identifier accepted by the build command.
    pub destination: String,
    /// Final construction site for a supply bypass only.
    #[serde(
        default,
        skip_serializing_if = "Option::is_none",
        deserialize_with = "CoordinateDto::road_site_when_present"
    )]
    pub bypass: Option<CoordinateDto>,
    /// Cut units expected to regain supply, including zero for a bypass without cut units.
    #[serde(
        default,
        skip_serializing_if = "Option::is_none",
        deserialize_with = "restored_units_when_present"
    )]
    pub restored_units: Option<u32>,
    /// Worker coordinate through the final approach or bypass site.
    pub path: Vec<CoordinateDto>,
    /// Coordinates that need new road segments.
    pub build_hexes: Vec<CoordinateDto>,
    /// Expected duration including travel.
    pub turns: u32,
    /// Marginal recurring income of newly connected cities.
    pub gold: i64,
    /// Marginal supply capacity before the map limit.
    pub supply: i64,
}

fn restored_units_when_present<'de, D: serde::Deserializer<'de>>(
    input: D,
) -> Result<Option<u32>, D::Error> {
    let count = u32::deserialize(input)?;
    if !usize::try_from(count).is_ok_and(|n| n <= crate::MAX_GAME_STATE_UNIT_COUNT) {
        return Err(serde::de::Error::custom("invalid restored unit count"));
    }
    Ok(Some(count))
}

pub(super) fn road_plans<'de, D: serde::Deserializer<'de>>(
    input: D,
) -> Result<Vec<RoadPlanDto>, D::Error> {
    let plans = Vec::<RoadPlanDto>::deserialize(input)?;
    for plan in &plans {
        if plan.bypass.is_some() != plan.restored_units.is_some()
            || plan.bypass.is_some_and(|site| {
                plan.path.last() != Some(&site) || plan.build_hexes.last() != Some(&site)
            })
        {
            return Err(serde::de::Error::custom("inconsistent road bypass preview"));
        }
    }
    Ok(plans)
}

/// One currently legal field improvement.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct WorkerImprovementOptionDto {
    /// Improvement identity.
    pub improvement: FieldImprovementKindDto,
    /// Paced construction duration.
    pub build_turns: u32,
    /// Full bonus to the tile before city labor and passive scaling.
    pub yield_delta: super::YieldValueDto,
    /// Preferred legal choice on this tile, independent of automatic travel.
    pub recommended: bool,
}

/// Closed list of recipient-safe impediments to field work.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum WorkerImprovementBlockerDto {
    Unavailable,
    NotControlled,
    CityCenter,
    AlreadyImproved,
    RequiresResearch,
    RequiresTerrain,
    RequiresRiver,
    RequiresResource,
}

/// Disabled choices with the same disclosed blocker, in ruleset order.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct BlockedWorkerImprovementDto {
    /// First unsatisfied requirement that can be shown to this player.
    pub reason: WorkerImprovementBlockerDto,
    /// Improvements that share this requirement.
    pub improvements: Vec<FieldImprovementKindDto>,
}

/// Worker action selected by automation.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(
    tag = "type",
    rename_all = "camelCase",
    rename_all_fields = "camelCase",
    deny_unknown_fields
)]
pub enum WorkerAutomationActionDto {
    /// Build an improvement.
    Improve {
        /// Improvement to build.
        improvement: FieldImprovementKindDto,
    },
    /// Work an existing improvement.
    Assign,
}

/// Bounded deterministic planner counters.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct WorkerAutomationMetricsDto {
    /// Controlled tiles inspected.
    pub tiles_examined: u32,
    /// Shared-rule evaluations performed.
    pub legality_evaluations: u32,
    /// Complete routes planned.
    pub routes_planned: u32,
}

/// Engine-selected worker automation option.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct WorkerAutomationOptionDto {
    /// Selected coordinate.
    pub target: CoordinateDto,
    /// Action performed at the target.
    pub action: WorkerAutomationActionDto,
    /// Fixed-point complete route cost.
    pub movement_cost_units: u32,
    /// Bounded work evidence.
    pub metrics: WorkerAutomationMetricsDto,
}

/// Successful worker construction kind.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(
    tag = "type",
    rename_all = "camelCase",
    rename_all_fields = "camelCase",
    deny_unknown_fields
)]
pub enum WorkerJobCompletionDto {
    /// A field improvement completed.
    FieldImprovement {
        /// Completed improvement.
        improvement: FieldImprovementKindDto,
    },
    /// A road segment completed.
    Road,
}

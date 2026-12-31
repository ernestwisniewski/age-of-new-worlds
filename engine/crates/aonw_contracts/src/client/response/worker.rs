use serde::{Deserialize, Serialize};

use crate::{CoordinateDto, FieldImprovementKindDto, TransportConditionDto};

/// Recipient-safe dynamic field improvement.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct FieldImprovementViewDto {
    /// Improved coordinate.
    pub coordinate: CoordinateDto,
    /// Improvement identity.
    pub improvement: FieldImprovementKindDto,
    /// Whether this improvement belongs to the current recipient.
    pub owned_by_recipient: bool,
}

/// Recipient-safe dynamic road segment.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct RoadViewDto {
    /// Road coordinate.
    pub coordinate: CoordinateDto,
    /// Current operational condition.
    pub condition: TransportConditionDto,
    /// Absent for another player's roads and non-operational segments.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub network: Option<RoadNetworkStatusDto>,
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
    /// Road construction.
    RoadConstruction {
        /// Destination city or anchor city of an ongoing bypass.
        #[serde(default, skip_serializing_if = "Option::is_none")]
        destination: Option<String>,
        /// Final construction site of an ongoing supply bypass.
        #[serde(
            default,
            skip_serializing_if = "Option::is_none",
            deserialize_with = "CoordinateDto::bypass_when_present"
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
        deserialize_with = "CoordinateDto::bypass_when_present"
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

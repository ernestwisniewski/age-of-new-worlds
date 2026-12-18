use std::collections::BTreeMap;
use std::num::NonZeroU32;

use serde::{Deserialize, Serialize};

use crate::{
    CityBuildingTypeDto, FieldImprovementKindDto, ResourceTypeDto, TechnologyIdDto, UnitKindDto,
    WonderTypeDto,
};

/// Research era of a technology or the highest era completed by the recipient.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum TechnologyEraDto {
    Foundation,
    Settlement,
    Expansion,
    Specialization,
    Industry,
    Strategy,
}

/// Current engine-owned availability of one technology.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum TechnologyAvailabilityDto {
    Unlocked,
    Active,
    Available,
    LockedByPrerequisites,
    LockedByTechnology,
}

/// One typed capability unlocked by research.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(
    tag = "kind",
    rename_all = "camelCase",
    rename_all_fields = "camelCase",
    deny_unknown_fields
)]
pub enum TechnologyUnlockDto {
    Building {
        building_type: CityBuildingTypeDto,
    },
    Improvement {
        improvement: FieldImprovementKindDto,
    },
    ResourceVisibility {
        resource: ResourceTypeDto,
    },
    Unit {
        unit_type: UnitKindDto,
    },
    Wonder {
        wonder_type: WonderTypeDto,
    },
}

/// Stable source category for one engine-owned science contribution.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum ScienceYieldSourceKindDto {
    CityScience,
    CityResearchProject,
    WorldArtifact,
    WorldWonder,
}

/// One display-ready per-turn science contribution.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ScienceYieldSourceDto {
    /// Contributing city.
    pub city_id: String,
    /// Exact non-negative contribution.
    pub amount: i64,
    /// Stable contribution category.
    pub kind: ScienceYieldSourceKindDto,
}

/// Complete engine-owned science preview for the authenticated participant.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ScienceYieldBreakdownDto {
    /// Exact science produced by all current sources.
    pub total: i64,
    /// Combined contributions in stable city-id order.
    pub by_city_id: BTreeMap<String, i64>,
    /// Source details in canonical calculation order.
    pub sources: Vec<ScienceYieldSourceDto>,
}

/// One completed technology and its authored catalog position.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct CompletedTechnologyDto {
    /// Completed technology identity.
    pub technology_id: TechnologyIdDto,
    /// Zero-based column in the content catalog.
    pub catalog_column: u8,
}

/// Recipient-owned active research progress and current science forecast.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct PlayerResearchViewDto {
    /// Highest era among completed technologies, or foundation before research.
    pub dominant_era: TechnologyEraDto,
    /// Completed technologies belonging only to this recipient, in canonical identity order.
    pub completed_technologies: Vec<CompletedTechnologyDto>,
    /// Selected technology, when research is active.
    pub active_technology_id: Option<TechnologyIdDto>,
    /// Persisted progress for the active technology.
    pub active_progress: Option<i64>,
    /// Current pace-, city-, and boost-adjusted active cost.
    pub active_effective_cost: Option<u32>,
    /// Stored science available after choosing a technology.
    pub science_overflow: i64,
    /// Complete engine-owned next-turn science forecast.
    pub science_yield: ScienceYieldBreakdownDto,
}

/// Passive modifier granted by a completed technology.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(
    tag = "kind",
    rename_all = "camelCase",
    rename_all_fields = "camelCase",
    deny_unknown_fields
)]
pub enum TechnologyEffectDto {
    StrategicResourceProduction {
        resource: ResourceTypeDto,
        amount: i32,
    },
    GlobalGoldMultiplier {
        basis_points: u32,
    },
    CityDefenseBonus {
        amount: i32,
    },
    ArmyProductionMultiplier {
        basis_points: u32,
    },
    ArmyStrengthMultiplier {
        basis_points: u32,
    },
    ArmyCombatStatsBonus {
        attack: i32,
        defense: i32,
        hit_points: i32,
    },
    MaxControlledHexesBonus {
        amount: i32,
    },
    CityScienceBonus {
        amount: i32,
    },
}

/// Authored condition for a research discount, independent of current progress.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(
    tag = "kind",
    rename_all = "camelCase",
    rename_all_fields = "camelCase",
    deny_unknown_fields
)]
pub enum TechnologyBoostConditionDto {
    ImprovementCount {
        improvement: FieldImprovementKindDto,
        count: u32,
    },
    ControlsAnyResource {
        resources: Vec<ResourceTypeDto>,
    },
}

/// A discount opportunity from the active ruleset.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct TechnologyBoostDto {
    /// Condition evaluated by the engine.
    pub condition: TechnologyBoostConditionDto,
    /// Potential reduction in basis points when this condition is met.
    pub discount_basis_points: u32,
}

/// Complete selection view of one technology.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ResearchOptionDto {
    /// Stable technology identity.
    pub technology_id: TechnologyIdDto,
    /// Era assigned by the active research catalog.
    pub era: TechnologyEraDto,
    /// Current engine-owned availability.
    pub availability: TechnologyAvailabilityDto,
    /// Exact pace-, city-, and boost-adjusted cost.
    pub effective_cost: u32,
    /// Persisted science progress.
    pub progress: i64,
    /// Positive ticks at current yield, including capped stored science when
    /// selecting an available choice now. Active progress already includes that
    /// transfer. At least one positive tick is needed; locked/completed choices
    /// and non-positive yield have no estimate.
    #[serde(deserialize_with = "deserialize_turns_remaining")]
    pub turns_remaining: Option<i64>,
    /// Best currently fulfilled boost discount.
    pub boost_discount_basis_points: u32,
    /// Required technologies in catalog order.
    pub prerequisites: Vec<TechnologyIdDto>,
    /// Mutually exclusive completed technologies.
    pub blocked_by: Vec<TechnologyIdDto>,
    /// Capabilities granted on completion.
    pub unlocks: Vec<TechnologyUnlockDto>,
    /// Passive modifiers in definition order.
    pub effects: Vec<TechnologyEffectDto>,
    /// Authored discount opportunities, including unmet conditions.
    pub boosts: Vec<TechnologyBoostDto>,
}

/// Positive contribution to an authoritative research recommendation.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum ResearchRecommendationReasonDto {
    Boost,
    WorkerYields,
    Unlocks,
    Effects,
    NearCompletion,
}

/// Strategic facts for an available research choice.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ResearchRecommendationDto {
    /// Available technology identity.
    pub technology_id: TechnologyIdDto,
    /// Column in the authored technology catalog.
    pub catalog_column: u8,
    /// Row in the authored technology catalog.
    pub catalog_row: u8,
    /// Deterministic recommendation score.
    pub score: i64,
    /// Same current-rate estimate as the corresponding available research option.
    #[serde(deserialize_with = "deserialize_turns_remaining")]
    pub turns_remaining: Option<i64>,
    /// Positive contributions in stable reason-code order.
    pub reasons: Vec<ResearchRecommendationReasonDto>,
}

fn deserialize_turns_remaining<'de, D>(deserializer: D) -> Result<Option<i64>, D::Error>
where
    D: serde::Deserializer<'de>,
{
    Option::<NonZeroU32>::deserialize(deserializer)
        .map(|turns| turns.map(|value| i64::from(value.get())))
}

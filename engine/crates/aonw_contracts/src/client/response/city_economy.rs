use super::{CityYieldContributionDto, YieldValueDto};
use crate::CityProjectTypeDto;
use serde::{Deserialize, Serialize};

/// Current-rate settlement evidence for one controlled city.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct CityEconomyDetailsDto {
    pub tile_contributions: Vec<CityYieldContributionDto>,
    pub tile_yield: YieldValueDto,
    pub sources: Vec<CityEconomySourceDto>,
    pub gross_yield: YieldValueDto,
    pub net_yield: YieldValueDto,
    pub growth: CityGrowthDetailsDto,
    pub science: CityScienceDetailsDto,
    pub cohesion: CityCohesionDetailsDto,
    pub max_controlled_hexes: i64,
    #[serde(deserialize_with = "Option::deserialize")]
    pub project: Option<CityEconomyProjectDto>,
}

/// One additive contribution or exact rounded adjustment.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct CityEconomySourceDto {
    /// Stable source classification for localized presentation.
    pub kind: CityEconomySourceKindDto,
    /// Count of contributing tiles or completed buildings when applicable.
    pub count: u32,
    /// Signed contribution to the final city yield.
    pub value: YieldValueDto,
}

/// Stable classifications in the order used by settlement.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub enum CityEconomySourceKindDto {
    /// The city center.
    Center,
    /// Fields worked by population.
    Population,
    /// Assigned workers.
    Worker,
    /// Passive field improvements.
    PassiveImprovement,
    /// Stored artifacts' tile yields.
    Artifact,
    /// Completed buildings, including limited river applications.
    Buildings,
    /// Flat host and empire wonder yields.
    Wonders,
    /// Persistent technology yields.
    Technology,
    /// Flat city specialization yields.
    Specialization,
    /// Rounded technology gold bonus.
    TechnologyGoldBonus,
    /// Rounded wonder gold bonus.
    WonderGoldBonus,
    /// Stability's gold and production adjustments.
    Stability,
    /// Wonder production bonus after stability.
    WonderProductionBonus,
    /// Food actually consumed by population, limited to available gross food.
    PopulationUpkeep,
    /// Gold converted by the active wealth project.
    WealthProject,
    /// Flat income from a connected road network.
    RoadConnection,
}

/// Actual food storage rules and a conditional estimate, without mutating a city.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct CityGrowthDetailsDto {
    /// Current stored food.
    pub stored_food: i64,
    /// Paced threshold for the next population increase.
    pub growth_cost: i64,
    /// Population's full nominal food requirement.
    pub population_upkeep: i64,
    /// Surplus food after upkeep and the zero clamp.
    pub net_food: i64,
    /// Surplus after sequential building multipliers, or zero while growth is halted.
    pub food_after_buildings: i64,
    /// Food adjustment granted by the current stability band, if growth is active.
    pub stability_food_bonus: i64,
    /// Amount actually added to storage per settlement.
    pub food_deposit: i64,
    /// Whether stability suppresses additional food deposits.
    pub growth_halted: bool,
    /// Settlements until growth at this rate; at least one, or no finite estimate.
    #[serde(deserialize_with = "Option::deserialize")]
    pub estimated_turns: Option<u64>,
}

/// Science subtotal and exact additive sources, with the city's cap separated.
#[derive(Clone, Copy, Debug, Default, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct CityScienceDetailsDto {
    /// Base science for an owned city.
    pub base: i64,
    /// Completed building science after diminishing multipliers and rounding.
    pub buildings: i64,
    /// Science specialization bonus.
    pub specialization: i64,
    /// Persistent technology science.
    pub technology: i64,
    /// Non-positive adjustment imposed on the preceding four sources by the cap.
    pub cap_adjustment: i64,
    /// Stored artifact science, applied after the city cap.
    pub artifacts: i64,
    /// Empire wonder science, applied after the city cap.
    pub wonders: i64,
    /// Output of the active research project.
    pub project: i64,
    /// Exact sum of all reported sources and adjustments.
    pub total: i64,
}

/// Own-city stability evidence shared with empire settlement.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct CityCohesionDetailsDto {
    /// The actor's core city chosen by canonical ownership rules.
    pub core_city_id: String,
    /// Exact hex distance to that core city.
    pub distance: u64,
    /// Whether this city's controlled territory forms one connected component.
    pub connected: bool,
    /// This city's total frontier and disconnected-territory stability charge.
    pub cost: i64,
}

/// Current continuous project conversion, independent of passive city income.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct CityEconomyProjectDto {
    /// Selected project type.
    pub kind: CityProjectTypeDto,
    /// Current production after target-specific bonuses.
    pub production: i64,
    /// Exact gold or science conversion amount.
    pub output: i64,
}

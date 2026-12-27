use aonw_domain::{CityId, CityProjectType};

use super::{CityYieldBreakdown, YieldValue};

/// Complete current-rate economy inspection for one controlled city.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct CityEconomyDetails {
    /// Canonical revision used for this inspection.
    pub revision: u64,
    /// Controlled city identity.
    pub city_id: CityId,
    /// Original coordinate-level contribution evidence.
    pub tiles: CityYieldBreakdown,
    /// Ordered sources and adjustments that reconcile to `net_yield`.
    pub sources: Box<[CityEconomySource]>,
    /// Yield before population upkeep and percentage adjustments.
    pub gross_yield: YieldValue,
    /// Food after population upkeep, effective production/gold and defense.
    /// Gold includes the active wealth project; food storage is reported separately.
    pub net_yield: YieldValue,
    /// Storage progression at the current city's output.
    pub growth: CityGrowthDetails,
    /// Science sources including the currently selected research project.
    pub science: CityScienceDetails,
    /// Core-city relationship using settlement's cohesion rules.
    pub cohesion: CityCohesionDetails,
    /// Capacity including persistent technology effects.
    pub max_controlled_hexes: i64,
    /// Current continuous project and its exact conversion output, if any.
    pub project: Option<CityEconomyProject>,
}

/// One additive contribution or exact rounded adjustment.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct CityEconomySource {
    /// Stable source classification for localized presentation.
    pub kind: CityEconomySourceKind,
    /// Number of contributing tiles, buildings or qualifying city connections.
    pub count: u32,
    /// Signed contribution to the final city yield.
    pub value: YieldValue,
}

/// Stable classifications in the order used by settlement.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum CityEconomySourceKind {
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
    /// Flat income from a road connection to another controlled city.
    RoadConnection,
}

/// Actual food storage rules and a conditional estimate, without mutating a city.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct CityGrowthDetails {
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
    pub estimated_turns: Option<u64>,
}

/// Science subtotal and exact additive sources, with the city's cap separated.
#[derive(Clone, Copy, Debug, Default, Eq, PartialEq)]
pub struct CityScienceDetails {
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
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct CityCohesionDetails {
    /// The actor's core city chosen by canonical ownership rules.
    pub core_city_id: CityId,
    /// Exact hex distance to that core city.
    pub distance: u64,
    /// Whether this city's controlled territory forms one connected component.
    pub connected: bool,
    /// This city's total frontier and disconnected-territory stability charge.
    pub cost: i64,
}

/// Current continuous project conversion, independent of passive city income.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct CityEconomyProject {
    /// Selected project type.
    pub kind: CityProjectType,
    /// Current production after target-specific bonuses.
    pub production: i64,
    /// Exact gold or science conversion amount.
    pub output: i64,
}

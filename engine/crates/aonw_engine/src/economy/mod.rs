mod city_details;
mod city_details_model;
mod city_details_rows;
pub use city_details_model::{
    CityCohesionDetails, CityEconomyDetails, CityEconomyProject, CityEconomySource,
    CityEconomySourceKind, CityGrowthDetails, CityScienceDetails,
};
pub(crate) mod deposits;
mod forecast;
mod forecast_rules;
mod inventory;
mod inventory_model;
mod model;
pub use inventory::strategic_resource_inventory;
pub use inventory_model::{
    StrategicResourceAllocation, StrategicResourceBalance, StrategicResourceDeposit,
    StrategicResourceInventory, StrategicResourceUpkeep,
};
mod shortage;
pub use shortage::strategic_resource_shortages;
pub(crate) mod rules;
pub(crate) mod tile_output;
mod turn;
mod unit_resources;
pub(crate) use unit_resources::settle_unit_resource_upkeep;

/// Flat gold received once per connected city after all percentage adjustments.
pub const ROAD_GOLD_PER_CITY: i64 = 1;
/// Unit supply from each connected city before applying the map limit.
pub const ROAD_SUPPLY_PER_CITY: i64 = 1;

pub use forecast::{
    CityGoldIncomeSource, EconomyForecast, EconomyForecastQuery, StabilityBreakdown,
    UnitUpkeepBreakdown, UnitUpkeepSource, WealthProjectGoldIncomeSource,
};
pub use model::{
    CityYieldBreakdown, CityYieldContribution, CityYieldContributionKind, CityYieldQuery,
    StrategicResourceProjection, StrategicResourceProjectionQuery, StrategicResourceSource,
    YieldValue,
};
pub use rules::EconomyQueryError;

pub(crate) use forecast_rules::query_economy_forecast;
pub(crate) use rules::{query_city_yield, query_strategic_resource_projection};
pub(crate) use turn::{
    CityTurnCalculation, CombatEconomyOwnerIndex, PreparedEconomyTurn, WarWearinessEventCounts,
    advance_turn_stability, building_yield_for, city_cohesion_details, city_river_hex_count,
    city_supply_food, city_turn_calculation, city_turn_output, current_stability_breakdown,
    prepare_turn_economy, settle_turn_income_and_upkeep, unit_upkeep_breakdown,
};

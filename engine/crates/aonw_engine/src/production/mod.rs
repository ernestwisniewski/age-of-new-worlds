mod availability;
mod commands;
mod details;
mod details_model;
mod error;
pub use details_model::{
    BuildingProductionDetails, ProductionCityOutput, ProductionDetails, ProductionDetailsQuery,
    ProductionRequirementStatus, ProductionTargetEffects, UnitProductionDetails,
    WonderProductionDetails,
};
mod forecast;
mod model;
mod options;
mod ranking;
mod ranking_model;
pub use ranking_model::{ProductionBuildingRank, ProductionBuildingRanks};
mod rules;
mod rush;
mod rush_quote;
mod spawn;
mod supply;
mod support;
mod turn;
mod wonder;
mod yield_rules;

pub use availability::ProductionAvailability;
pub use error::ProductionError;
pub use forecast::ProductionForecast;
pub use model::{
    CitySpecializationOption, ProductionOption, ProductionOptions, ProductionOptionsQuery,
    RushProductionCommand, SetCitySpecializationCommand, StartBuildingCommand,
    StartCityProjectCommand, StartUnitProductionCommand, StartWonderCommand, UnitProductionOption,
};
pub use rush_quote::ProductionRushQuote;

pub(crate) use commands::{
    ProductionMutation, apply_set_specialization, apply_start_building, apply_start_project,
    apply_start_unit, apply_start_wonder,
};
pub(crate) use options::query_options;
pub(crate) use rush::apply_rush;
pub(crate) use turn::{
    ResearchProjectScience, advance_turn_production, city_economy_project,
    selected_research_project_science, selected_wealth_project_gold,
};
pub(crate) use wonder::active_wonders;

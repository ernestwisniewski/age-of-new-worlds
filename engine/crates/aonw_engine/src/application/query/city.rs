use aonw_domain::GameState;

use super::{CanonicalQueryError, GameQuery, QueryResult};
use crate::{EngineContext, GameEngine};

pub(super) fn query(
    state: &GameState,
    context: EngineContext<'_>,
    query: GameQuery<'_>,
) -> Result<QueryResult, CanonicalQueryError> {
    match query {
        GameQuery::CityFoundingOptions(query) => crate::city::query_founding(state, context, query)
            .map(QueryResult::CityFoundingOptions)
            .map_err(city_query_error),
        GameQuery::CityWorkedHexOptions(query) => {
            crate::city::query_worked_hexes(state, context, query)
                .map(QueryResult::CityWorkedHexOptions)
                .map_err(city_query_error)
        }
        GameQuery::CityExpansionOptions(query) => {
            crate::city::query_expansion(state, context, query)
                .map(QueryResult::CityExpansionOptions)
                .map_err(city_query_error)
        }
        GameQuery::CityYield(query) => crate::economy::query_city_yield(state, context, query)
            .map(QueryResult::CityYield)
            .map_err(CanonicalQueryError::Economy),
        GameQuery::CityEconomyDetails(query) => {
            GameEngine::city_economy_details(state, context, query)
                .map(Box::new)
                .map(QueryResult::CityEconomyDetails)
                .map_err(CanonicalQueryError::Economy)
        }
        GameQuery::ProductionOptions(query) => {
            crate::production::query_options(state, context, query)
                .map(QueryResult::ProductionOptions)
                .map_err(CanonicalQueryError::Production)
        }
        GameQuery::ProductionDetails(query) => {
            GameEngine::production_details(state, context, query)
                .map(QueryResult::ProductionDetails)
                .map_err(CanonicalQueryError::Production)
        }
        GameQuery::ProductionBuildingRanks(query) => {
            GameEngine::production_building_ranks(state, context, query)
                .map(QueryResult::ProductionBuildingRanks)
                .map_err(CanonicalQueryError::Production)
        }
        _ => unreachable!("city dispatcher accepts only city and production queries"),
    }
}

fn city_query_error(error: crate::city::CityRuleError) -> CanonicalQueryError {
    match error {
        crate::city::CityRuleError::Rejected(code) => CanonicalQueryError::City(code),
        crate::city::CityRuleError::Technology(error) => CanonicalQueryError::Technology(error),
        crate::city::CityRuleError::Economy(error) => CanonicalQueryError::Economy(error),
    }
}

use aonw_domain::{CityProjectType, GameState};

use super::{CityEconomyDetails, CityGrowthDetails, CityYieldQuery, EconomyQueryError, YieldValue};
use crate::road_network::RoadNetwork;
use crate::{CommandRejectionCode, EngineContext, GameEngine};

impl GameEngine {
    /// Inspects a controlled city's current income, storage, science and cohesion.
    /// All modifiers use the same checked calculations as turn settlement.
    ///
    /// # Errors
    ///
    /// Rejects stale revisions, inaccessible cities and invalid/overflowing content.
    pub fn city_economy_details(
        state: &GameState,
        context: EngineContext<'_>,
        query: CityYieldQuery<'_>,
    ) -> Result<CityEconomyDetails, EconomyQueryError> {
        let roads = RoadNetwork::for_player(state, context.actor_player_id(), context.ruleset());
        Self::city_economy_with_roads(state, context, query, &roads)
    }

    pub(crate) fn city_economy_with_roads(
        state: &GameState,
        context: EngineContext<'_>,
        query: CityYieldQuery<'_>,
        roads: &RoadNetwork,
    ) -> Result<CityEconomyDetails, EconomyQueryError> {
        let tiles = super::query_city_yield(state, context, query)?;
        let city = state
            .city(query.city_id())
            .ok_or(EconomyQueryError::Rejected(
                CommandRejectionCode::CityNotFound,
            ))?;
        let calculation =
            super::city_turn_calculation(state, context, city, tiles.total()).map_err(invalid)?;
        let output = calculation.output;
        let project =
            crate::production::city_economy_project(state, context, city, output.production)
                .map_err(invalid)?;
        let project_gold = project
            .filter(|value| value.kind == CityProjectType::Wealth)
            .map_or(0, |value| value.output);
        let project_science = project
            .filter(|value| value.kind == CityProjectType::Research)
            .map_or(0, |value| value.output);
        let city_gold = output.gold(city, roads).map_err(invalid)?;
        let gold = city_gold
            .checked_add(project_gold)
            .ok_or(EconomyQueryError::ArithmeticOverflow)?;
        let sources = super::city_details_rows::sources(
            &tiles,
            &calculation,
            city.buildings().len(),
            city_gold,
            project_gold,
        )?;
        Ok(CityEconomyDetails {
            revision: state.revision().get(),
            city_id: city.id().clone(),
            tiles,
            sources,
            gross_yield: output.gross_yield,
            net_yield: YieldValue::new(
                calculation.net_food,
                output.production,
                gold,
                output.gross_yield.defense,
            ),
            growth: growth(&calculation, city.stored_food()),
            science: crate::research::city_science_details(state, context, city, project_science)
                .map_err(invalid)?,
            cohesion: super::city_cohesion_details(state, context.ruleset(), city)
                .map_err(invalid)?,
            max_controlled_hexes: crate::city::territory_capacity(state, context, city)
                .map_err(|error| invalid(format!("{error:?}")))?,
            project,
        })
    }
}

fn growth(calculation: &super::CityTurnCalculation, stored_food: i64) -> CityGrowthDetails {
    let output = calculation.output;
    CityGrowthDetails {
        stored_food,
        growth_cost: output.growth_cost,
        population_upkeep: calculation.population_food,
        net_food: calculation.net_food,
        food_after_buildings: calculation.food_after_buildings,
        stability_food_bonus: calculation.stability_food_bonus,
        food_deposit: output.food_deposit,
        growth_halted: calculation.growth_halted,
        estimated_turns: growth_turns(stored_food, output.growth_cost, output.food_deposit),
    }
}

fn growth_turns(stored: i64, cost: i64, deposit: i64) -> Option<u64> {
    let remaining = u64::try_from(cost.saturating_sub(stored).max(0)).ok()?;
    if remaining == 0 {
        return stored
            .checked_add(deposit)
            .filter(|value| *value >= cost)
            .map(|_| 1);
    }
    let deposit = u64::try_from(deposit).ok().filter(|value| *value > 0)?;
    let turns = remaining.div_ceil(deposit);
    let storage = i128::from(stored) + i128::from(deposit) * i128::from(turns);
    (storage <= i128::from(i64::MAX)).then_some(turns)
}

fn invalid(error: impl core::fmt::Display) -> EconomyQueryError {
    EconomyQueryError::ProjectionInvalid(error.to_string().into_boxed_str())
}

#[cfg(test)]
mod tests {
    use super::growth_turns;

    #[test]
    fn growth_eta_matches_settlement_threshold_and_checked_integer_range() {
        assert_eq!(growth_turns(0, 10, 3), Some(4));
        assert_eq!(growth_turns(9, 10, 3), Some(1));
        assert_eq!(growth_turns(10, 10, 0), Some(1));
        assert_eq!(growth_turns(12, 10, -1), Some(1));
        assert_eq!(growth_turns(10, 10, -1), None);
        assert_eq!(growth_turns(9, 10, 0), None);
        assert_eq!(growth_turns(0, i64::MAX, 1), Some(i64::MAX as u64));
        assert_eq!(growth_turns(0, i64::MAX, i64::MAX), Some(1));
        assert_eq!(growth_turns(0, i64::MAX, i64::MAX - 1), None);
        assert_eq!(growth_turns(i64::MAX - 2, i64::MAX, 3), None);
    }
}

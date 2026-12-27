use aonw_domain::{City, CitySpecializationType, GameState};

use crate::road_network::RoadNetwork;
use crate::{CityYieldQuery, EngineContext, TechnologyUnlockQuery, YieldValue};

use super::EconomyTurnError;

const BASIS_POINTS: i64 = 10_000;

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub(crate) struct CityTurnOutput {
    pub(crate) gross_yield: YieldValue,
    pub(crate) food_deposit: i64,
    pub(crate) growth_cost: i64,
    pub(crate) gold_after_stability: i64,
    pub(crate) production: i64,
}

impl CityTurnOutput {
    // Production-only queries can skip the graph. Every gold consumer shares
    // this final step, using the same network for all cities of one player.
    pub(crate) fn gold(&self, city: &City, roads: &RoadNetwork) -> Result<i64, EconomyTurnError> {
        if !roads.connected(city.id()) {
            return Ok(self.gold_after_stability);
        }
        self.gold_after_stability
            .checked_add(crate::economy::ROAD_GOLD_PER_CITY)
            .ok_or_else(|| error("city road income overflow"))
    }
}

#[derive(Clone, Copy, Debug)]
pub(crate) struct CityTurnCalculation {
    pub(crate) output: CityTurnOutput,
    pub(crate) building: YieldValue,
    pub(crate) wonder: YieldValue,
    pub(crate) specialization: YieldValue,
    pub(crate) technology: YieldValue,
    pub(crate) gold_after_technology: i64,
    pub(crate) gold_after_wonders: i64,
    pub(crate) production_after_stability: i64,
    pub(crate) population_food: i64,
    pub(crate) net_food: i64,
    pub(crate) food_after_buildings: i64,
    pub(crate) stability_food_bonus: i64,
    pub(crate) growth_halted: bool,
}

pub(crate) fn city_turn_output(
    state: &GameState,
    context: EngineContext<'_>,
    city: &City,
) -> Result<CityTurnOutput, EconomyTurnError> {
    let tile = city_tile_yield(state, context, city)?;
    Ok(city_turn_calculation(state, context, city, tile)?.output)
}

// Supply counts the surplus before storage and stability modifiers. The
// original rules use an empty wonder registry for this calculation.
pub(crate) fn city_supply_food(
    state: &GameState,
    context: EngineContext<'_>,
    city: &City,
) -> Result<i64, EconomyTurnError> {
    let gross = checked_sum([
        city_tile_yield(state, context, city)?,
        building_yield(context, city)?,
        specialization_yield(city.specialization()),
    ])?;
    let (_, surplus) = food_after_upkeep(context, city, gross.food)?;
    Ok(surplus)
}

fn city_tile_yield(
    state: &GameState,
    context: EngineContext<'_>,
    city: &City,
) -> Result<YieldValue, EconomyTurnError> {
    let tiles = crate::economy::query_city_yield(
        state,
        context,
        CityYieldQuery::new(state.revision().get(), city.id()),
    )
    .map_err(error)?;
    Ok(tiles.total())
}

fn food_after_upkeep(
    context: EngineContext<'_>,
    city: &City,
    gross_food: i64,
) -> Result<(i64, i64), EconomyTurnError> {
    let population_food = context
        .ruleset()
        .economy()
        .food_upkeep_per_population()
        .checked_mul(city.population())
        .ok_or_else(|| error("population food upkeep overflow"))?;
    let net_food = gross_food
        .checked_sub(population_food)
        .ok_or_else(|| error("city food calculation overflow"))?
        .max(0);
    Ok((population_food, net_food))
}

pub(crate) fn city_turn_calculation(
    state: &GameState,
    context: EngineContext<'_>,
    city: &City,
    tile: YieldValue,
) -> Result<CityTurnCalculation, EconomyTurnError> {
    let building = building_yield(context, city)?;
    let (wonder, wonder_gold, wonder_production) = wonder_yield(state, context, city)?;
    let specialization = specialization_yield(city.specialization());
    let (technology, technology_gold) = technology_yield(state, context, city)?;
    let gross = checked_sum([tile, building, wonder, specialization, technology])?;
    let gold_after_technology = add_scaled(gross.gold, technology_gold)?;
    let gold_after_wonders = add_scaled(gold_after_technology, wonder_gold)?;
    let stability = state
        .economy()
        .player_stability_net()
        .get(city.owner_player_id())
        .copied()
        .unwrap_or_default();
    let modifier = context.ruleset().economy().stability_modifier(stability);
    let gold_after_stability =
        scale_floor(gold_after_wonders, i64::from(modifier.gold_basis_points()))?.max(0);
    let production_after_stability = scale_floor(
        gross.production.max(0),
        i64::from(modifier.production_basis_points()),
    )?;
    let production = add_scaled(production_after_stability, wonder_production)?;
    let (population_food, net_food) = food_after_upkeep(context, city, gross.food)?;
    let growth_halted = modifier.halts_growth();
    let (food_after_buildings, stability_food_bonus, food_deposit) = if growth_halted {
        (0, 0, 0)
    } else {
        let food = food_after_buildings(context, city, net_food)?;
        let deposit = food
            .checked_add(modifier.food_bonus())
            .ok_or_else(|| error("city food deposit overflow"))?;
        (food, modifier.food_bonus(), deposit)
    };
    let pace = state
        .match_lifecycle()
        .identity()
        .match_rules()
        .game_length()
        .pace_profile();
    let growth_cost = context
        .ruleset()
        .economy()
        .paced_growth_cost(city.population(), city.territory_hex_count(), pace)
        .ok_or_else(|| error("city growth cost overflow"))?;
    Ok(CityTurnCalculation {
        output: CityTurnOutput {
            gross_yield: gross,
            food_deposit,
            growth_cost,
            gold_after_stability,
            production,
        },
        building,
        wonder,
        specialization,
        technology,
        gold_after_technology,
        gold_after_wonders,
        production_after_stability,
        population_food,
        net_food,
        food_after_buildings,
        stability_food_bonus,
        growth_halted,
    })
}

pub(crate) fn city_river_hex_count(context: EngineContext<'_>, city: &City) -> usize {
    territory(city)
        .filter(|coordinate| {
            context.map().tile_at(*coordinate).is_some_and(|tile| {
                tile.terrain_tags()
                    .contains(&aonw_content::TerrainType::River)
            })
        })
        .count()
}

fn building_yield(context: EngineContext<'_>, city: &City) -> Result<YieldValue, EconomyTurnError> {
    let river_count = city_river_hex_count(context, city);
    city.buildings()
        .iter()
        .try_fold(YieldValue::default(), |total, building| {
            let definition = context
                .ruleset()
                .production()
                .building(*building)
                .ok_or_else(|| error("completed building is absent from production content"))?;
            checked_add(total, building_yield_for(definition, river_count)?)
        })
}

pub(crate) fn building_yield_for(
    definition: aonw_content::BuildingProductionDefinition,
    river_count: usize,
) -> Result<YieldValue, EconomyTurnError> {
    let applications = river_count.min(definition.max_river_applications() as usize);
    let river = scale_whole(
        from_content(definition.river_yield_per_hex()),
        i64::try_from(applications).map_err(error)?,
    )?;
    checked_add(from_content(definition.yield_delta()), river)
}

fn wonder_yield(
    state: &GameState,
    context: EngineContext<'_>,
    city: &City,
) -> Result<(YieldValue, u32, u32), EconomyTurnError> {
    let mut value = YieldValue::default();
    let mut gold = 0_u32;
    let mut production = 0_u32;
    for (wonder, host) in crate::production::active_wonders(state, city.owner_player_id()) {
        let definition = context
            .ruleset()
            .production()
            .wonder(wonder)
            .ok_or_else(|| error("completed wonder is absent from production content"))?;
        value = checked_add(value, from_content(definition.empire_yield_per_city()))?;
        if host.id() == city.id() {
            value = checked_add(value, from_content(definition.host_yield()))?;
        }
        gold = gold
            .checked_add(definition.empire_gold_basis_points())
            .ok_or_else(|| error("wonder gold multiplier overflow"))?;
        production = production
            .checked_add(definition.empire_production_basis_points())
            .ok_or_else(|| error("wonder production multiplier overflow"))?;
    }
    Ok((value, gold, production))
}

fn technology_yield(
    state: &GameState,
    context: EngineContext<'_>,
    city: &City,
) -> Result<(YieldValue, u32), EconomyTurnError> {
    let empty = aonw_domain::PlayerResearchState::default();
    let research = state
        .research()
        .players()
        .get(city.owner_player_id())
        .unwrap_or(&empty);
    let effects = TechnologyUnlockQuery::new(context.ruleset(), research)
        .effect_summary()
        .map_err(error)?;
    let production = territory(city).try_fold(0_i64, |total, coordinate| {
        crate::economy::rules::resources_at(state, context, coordinate)
            .into_iter()
            .try_fold(total, |sum, resource| {
                sum.checked_add(i64::from(
                    effects
                        .strategic_resource_production
                        .get(&resource)
                        .copied()
                        .unwrap_or_default(),
                ))
                .ok_or_else(|| error("technology production overflow"))
            })
    })?;
    Ok((
        YieldValue::new(0, production, 0, i64::from(effects.city_defense_bonus)),
        effects.global_gold_multiplier_basis_points,
    ))
}

fn food_after_buildings(
    context: EngineContext<'_>,
    city: &City,
    mut food: i64,
) -> Result<i64, EconomyTurnError> {
    for building in city.buildings() {
        let basis_points = context
            .ruleset()
            .production()
            .building(*building)
            .ok_or_else(|| error("completed building is absent from production content"))?
            .food_deposit_basis_points();
        food = scale_floor(food, i64::from(basis_points))?;
    }
    Ok(food)
}

const fn specialization_yield(value: Option<CitySpecializationType>) -> YieldValue {
    match value {
        Some(CitySpecializationType::Growth) => YieldValue::new(2, 0, 0, 0),
        Some(CitySpecializationType::Industry) => YieldValue::new(0, 2, 0, 0),
        Some(CitySpecializationType::Commerce) => YieldValue::new(0, 0, 3, 0),
        Some(CitySpecializationType::Military) => YieldValue::new(0, 1, 0, 2),
        Some(CitySpecializationType::Science) | None => YieldValue::new(0, 0, 0, 0),
    }
}

fn territory(city: &City) -> impl Iterator<Item = aonw_domain::HexCoord> + '_ {
    std::iter::once(city.center()).chain(city.controlled_hexes().iter().copied())
}

const fn from_content(value: aonw_content::EconomyYield) -> YieldValue {
    YieldValue::new(
        value.food(),
        value.production(),
        value.gold(),
        value.defense(),
    )
}

fn checked_sum(
    values: impl IntoIterator<Item = YieldValue>,
) -> Result<YieldValue, EconomyTurnError> {
    values
        .into_iter()
        .try_fold(YieldValue::default(), checked_add)
}

fn checked_add(left: YieldValue, right: YieldValue) -> Result<YieldValue, EconomyTurnError> {
    Ok(YieldValue::new(
        left.food
            .checked_add(right.food)
            .ok_or_else(|| error("city food yield overflow"))?,
        left.production
            .checked_add(right.production)
            .ok_or_else(|| error("city production yield overflow"))?,
        left.gold
            .checked_add(right.gold)
            .ok_or_else(|| error("city gold yield overflow"))?,
        left.defense
            .checked_add(right.defense)
            .ok_or_else(|| error("city defense yield overflow"))?,
    ))
}

fn scale_whole(value: YieldValue, multiplier: i64) -> Result<YieldValue, EconomyTurnError> {
    Ok(YieldValue::new(
        value
            .food
            .checked_mul(multiplier)
            .ok_or_else(|| error("city food yield overflow"))?,
        value
            .production
            .checked_mul(multiplier)
            .ok_or_else(|| error("city production yield overflow"))?,
        value
            .gold
            .checked_mul(multiplier)
            .ok_or_else(|| error("city gold yield overflow"))?,
        value
            .defense
            .checked_mul(multiplier)
            .ok_or_else(|| error("city defense yield overflow"))?,
    ))
}

fn add_scaled(value: i64, basis_points: u32) -> Result<i64, EconomyTurnError> {
    value
        .checked_add(scale_floor(value, i64::from(basis_points))?)
        .ok_or_else(|| error("city multiplier overflow"))
}

fn scale_floor(value: i64, basis_points: i64) -> Result<i64, EconomyTurnError> {
    value
        .checked_mul(basis_points)
        .and_then(|numerator| numerator.checked_div(BASIS_POINTS))
        .ok_or_else(|| error("city multiplier overflow"))
}

fn error(value: impl core::fmt::Display) -> EconomyTurnError {
    EconomyTurnError::new(value)
}

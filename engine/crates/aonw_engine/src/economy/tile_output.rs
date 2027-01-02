//! Shared tile output rules for settlement, inspection, and worker planning.

use super::{EconomyQueryError, YieldValue};
use crate::EngineContext;
use aonw_content::{EconomyYield, TileDefinition};
use aonw_domain::{City, FieldImprovementKind, GameState, HexCoord};

pub(crate) fn effective_city_worked_hexes(
    state: &GameState,
    city: &City,
    context: EngineContext<'_>,
) -> Vec<HexCoord> {
    let limit = context.ruleset().city().worked_hex_limit(city.population());
    let manual = crate::city::normalized_manual_hexes(city, limit);
    crate::city::effective_worked_hexes(state, city, context, &manual, limit)
}

pub(super) fn worker_contribution(
    tile: YieldValue,
    population_worked: bool,
) -> Result<YieldValue, EconomyQueryError> {
    let full = if population_worked {
        YieldValue::default()
    } else {
        tile
    };
    checked_add(full, scaled_rounded_up(tile, 1, 2)?)
}

/// Increment over the existing tile contribution, including displaced passive output.
pub(crate) fn worker_assignment_gain(
    state: &GameState,
    context: EngineContext<'_>,
    coordinate: HexCoord,
    worked: &[HexCoord],
) -> Result<YieldValue, EconomyQueryError> {
    let population_worked = worked.binary_search(&coordinate).is_ok();
    let contribution =
        worker_contribution(tile_yield(state, context, coordinate)?, population_worked)?;
    if population_worked {
        return Ok(contribution);
    }
    let passive = match state
        .infrastructure()
        .field_improvement_at(coordinate)
        .filter(|field| field.is_operational())
    {
        Some(improvement) => {
            let (numerator, denominator) = context.ruleset().economy().passive_improvement_scale();
            scaled_rounded_up(
                improvement_yield(context, improvement.kind())?,
                numerator,
                denominator,
            )?
        }
        None => YieldValue::default(),
    };
    Ok(YieldValue::new(
        contribution
            .food
            .checked_sub(passive.food)
            .ok_or(EconomyQueryError::ArithmeticOverflow)?,
        contribution
            .production
            .checked_sub(passive.production)
            .ok_or(EconomyQueryError::ArithmeticOverflow)?,
        contribution
            .gold
            .checked_sub(passive.gold)
            .ok_or(EconomyQueryError::ArithmeticOverflow)?,
        contribution
            .defense
            .checked_sub(passive.defense)
            .ok_or(EconomyQueryError::ArithmeticOverflow)?,
    ))
}

pub(crate) fn tile_base_yield(
    state: &GameState,
    tile: &TileDefinition,
    balance: &aonw_content::EconomyBalance,
) -> Result<YieldValue, EconomyQueryError> {
    yield_with_resources(tile, balance, super::deposits::tile_resources(state, tile))
}

pub(crate) fn yield_with_resources(
    tile: &TileDefinition,
    balance: &aonw_content::EconomyBalance,
    resources: impl Iterator<Item = aonw_content::ResourceType>,
) -> Result<YieldValue, EconomyQueryError> {
    let mut value = from_content(balance.terrain_yield(tile.yield_terrain()));
    if tile
        .terrain_tags()
        .contains(&aonw_content::TerrainType::River)
    {
        value = checked_add(value, from_content(balance.river_yield()))?;
    }
    for resource in resources {
        value = checked_add(value, from_content(balance.resource_yield(resource)))?;
    }
    Ok(value)
}

pub(crate) fn tile_yield(
    state: &GameState,
    context: EngineContext<'_>,
    coordinate: HexCoord,
) -> Result<YieldValue, EconomyQueryError> {
    let mut value = context
        .map()
        .tile_at(coordinate)
        .map_or(Ok(YieldValue::default()), |tile| {
            tile_base_yield(state, tile, &context.ruleset().economy())
        })?;
    if let Some(improvement) = state.infrastructure().field_improvement_at(coordinate)
        && improvement.is_operational()
    {
        value = checked_add(value, improvement_yield(context, improvement.kind())?)?;
    }
    Ok(value)
}

pub(super) fn improvement_yield(
    context: EngineContext<'_>,
    kind: FieldImprovementKind,
) -> Result<YieldValue, EconomyQueryError> {
    let value = context
        .ruleset()
        .worker()
        .improvement(kind)
        .ok_or(EconomyQueryError::ArithmeticOverflow)?
        .yield_delta();
    Ok(value.into())
}

pub(crate) const fn from_content(value: EconomyYield) -> YieldValue {
    YieldValue::new(
        value.food(),
        value.production(),
        value.gold(),
        value.defense(),
    )
}

pub(crate) fn checked_add(
    left: YieldValue,
    right: YieldValue,
) -> Result<YieldValue, EconomyQueryError> {
    Ok(YieldValue::new(
        left.food
            .checked_add(right.food)
            .ok_or(EconomyQueryError::ArithmeticOverflow)?,
        left.production
            .checked_add(right.production)
            .ok_or(EconomyQueryError::ArithmeticOverflow)?,
        left.gold
            .checked_add(right.gold)
            .ok_or(EconomyQueryError::ArithmeticOverflow)?,
        left.defense
            .checked_add(right.defense)
            .ok_or(EconomyQueryError::ArithmeticOverflow)?,
    ))
}

pub(super) fn scaled_rounded_up(
    value: YieldValue,
    numerator: u32,
    denominator: u32,
) -> Result<YieldValue, EconomyQueryError> {
    if denominator == 0 {
        return Err(EconomyQueryError::ArithmeticOverflow);
    }
    Ok(YieldValue::new(
        scale_component(value.food, numerator, denominator)?,
        scale_component(value.production, numerator, denominator)?,
        scale_component(value.gold, numerator, denominator)?,
        scale_component(value.defense, numerator, denominator)?,
    ))
}

fn scale_component(value: i64, numerator: u32, denominator: u32) -> Result<i64, EconomyQueryError> {
    if value <= 0 || numerator == 0 {
        return Ok(0);
    }
    let numerator = i128::from(value)
        .checked_mul(i128::from(numerator))
        .ok_or(EconomyQueryError::ArithmeticOverflow)?;
    let rounded = numerator
        .checked_add(i128::from(denominator) - 1)
        .ok_or(EconomyQueryError::ArithmeticOverflow)?
        / i128::from(denominator);
    i64::try_from(rounded).map_err(|_| EconomyQueryError::ArithmeticOverflow)
}

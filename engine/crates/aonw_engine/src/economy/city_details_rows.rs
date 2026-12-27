use super::{
    CityEconomySource, CityEconomySourceKind as Kind, CityTurnCalculation, CityYieldBreakdown,
    CityYieldContributionKind as TileKind, EconomyQueryError, YieldValue,
};

pub(super) fn sources(
    tiles: &CityYieldBreakdown,
    calculation: &CityTurnCalculation,
    buildings: usize,
    city_gold: i64,
    project_gold: i64,
) -> Result<Box<[CityEconomySource]>, EconomyQueryError> {
    let mut rows = tile_sources(tiles)?;
    for (kind, value, count) in [
        (
            Kind::Buildings,
            calculation.building,
            u32::try_from(buildings).map_err(|_| EconomyQueryError::ArithmeticOverflow)?,
        ),
        (Kind::Wonders, calculation.wonder, 0),
        (Kind::Technology, calculation.technology, 0),
        (Kind::Specialization, calculation.specialization, 0),
    ] {
        rows.push(CityEconomySource { kind, count, value });
    }
    let output = calculation.output;
    let gross = output.gross_yield;
    for (kind, food, production, gold) in [
        (
            Kind::TechnologyGoldBonus,
            0,
            0,
            difference(calculation.gold_after_technology, gross.gold)?,
        ),
        (
            Kind::WonderGoldBonus,
            0,
            0,
            difference(
                calculation.gold_after_wonders,
                calculation.gold_after_technology,
            )?,
        ),
        (
            Kind::Stability,
            0,
            difference(calculation.production_after_stability, gross.production)?,
            difference(output.gold_after_stability, calculation.gold_after_wonders)?,
        ),
        (
            Kind::WonderProductionBonus,
            0,
            difference(output.production, calculation.production_after_stability)?,
            0,
        ),
        (
            Kind::PopulationUpkeep,
            difference(calculation.net_food, gross.food)?,
            0,
            0,
        ),
        (Kind::WealthProject, 0, 0, project_gold),
    ] {
        rows.push(CityEconomySource {
            kind,
            count: 0,
            value: YieldValue::new(food, production, gold, 0),
        });
    }
    let road_gold = difference(city_gold, output.gold_after_stability)?;
    rows.push(CityEconomySource {
        kind: Kind::RoadConnection,
        count: u32::from(road_gold > 0),
        value: YieldValue::new(0, 0, road_gold, 0),
    });
    Ok(rows.into_boxed_slice())
}

fn tile_sources(tiles: &CityYieldBreakdown) -> Result<Vec<CityEconomySource>, EconomyQueryError> {
    let mut rows = Vec::with_capacity(16);
    for (kind, tile_kind) in [
        (Kind::Center, TileKind::Center),
        (Kind::Population, TileKind::Population),
        (Kind::Worker, TileKind::Worker),
        (Kind::PassiveImprovement, TileKind::PassiveImprovement),
        (Kind::Artifact, TileKind::Artifact),
    ] {
        let mut source = CityEconomySource {
            kind,
            count: 0,
            value: YieldValue::default(),
        };
        for contribution in tiles
            .contributions()
            .iter()
            .filter(|value| value.kind() == tile_kind)
        {
            let value = contribution.value();
            source.count = source
                .count
                .checked_add(1)
                .ok_or(EconomyQueryError::ArithmeticOverflow)?;
            source.value = YieldValue::new(
                sum(source.value.food, value.food)?,
                sum(source.value.production, value.production)?,
                sum(source.value.gold, value.gold)?,
                sum(source.value.defense, value.defense)?,
            );
        }
        rows.push(source);
    }
    Ok(rows)
}

fn difference(value: i64, previous: i64) -> Result<i64, EconomyQueryError> {
    value
        .checked_sub(previous)
        .ok_or(EconomyQueryError::ArithmeticOverflow)
}

fn sum(first: i64, second: i64) -> Result<i64, EconomyQueryError> {
    first
        .checked_add(second)
        .ok_or(EconomyQueryError::ArithmeticOverflow)
}

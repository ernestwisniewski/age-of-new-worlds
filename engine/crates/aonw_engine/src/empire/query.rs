use std::collections::BTreeMap;

use aonw_domain::{City, GameState, WorldArtifactLocation};

use super::{
    EmpireCitySummary, EmpireOverview, EmpireOverviewQuery, EmpireStatistics, EmpireUnitSummary,
};
use crate::{CityYieldQuery, EconomyQueryError, EngineContext, GameEngine, UnitWorkState};

/// Failure from a recipient-owned empire inspection.
#[derive(Clone, Debug, Eq, PartialEq)]
pub enum EmpireQueryError {
    /// Query revision does not match the canonical state.
    StaleRevision,
    /// The context recipient is not a match participant.
    PlayerNotInMatch,
    /// Checked city settlement or aggregate arithmetic failed.
    Economy(EconomyQueryError),
}

impl EmpireQueryError {
    /// Stable error code shared by every client transport.
    #[must_use]
    pub const fn code(&self) -> &'static str {
        match self {
            Self::StaleRevision => "stale_revision",
            Self::PlayerNotInMatch => "empire_player_not_in_match",
            Self::Economy(error) => error.code(),
        }
    }
}
impl core::fmt::Display for EmpireQueryError {
    fn fmt(&self, formatter: &mut core::fmt::Formatter<'_>) -> core::fmt::Result {
        match self {
            Self::Economy(error) => error.fmt(formatter),
            _ => formatter.write_str(self.code()),
        }
    }
}
impl std::error::Error for EmpireQueryError {}
impl From<EconomyQueryError> for EmpireQueryError {
    fn from(error: EconomyQueryError) -> Self {
        Self::Economy(error)
    }
}

pub(super) fn overview(
    state: &GameState,
    context: EngineContext<'_>,
    query: EmpireOverviewQuery,
) -> Result<EmpireOverview, EmpireQueryError> {
    if query.expected_revision != state.revision().get() {
        return Err(EmpireQueryError::StaleRevision);
    }
    let actor = context.actor_player_id();
    if !state.match_lifecycle().identity().contains(actor) {
        return Err(EmpireQueryError::PlayerNotInMatch);
    }
    let units = state
        .units()
        .iter()
        .filter(|unit| unit.owner_player_id() == actor)
        .map(|unit| EmpireUnitSummary {
            unit_id: unit.id().clone(),
            kind: unit.kind(),
            work: crate::unit_work_state(unit),
        })
        .collect::<Box<[_]>>();
    let mut stored = BTreeMap::new();
    for artifact in state.artifacts() {
        if let WorldArtifactLocation::Stored(city_id) = artifact.location() {
            let count = stored.entry(city_id).or_insert(0_u64);
            *count = checked_sum(*count, 1)?;
        }
    }
    let mut cities = state
        .cities()
        .iter()
        .filter(|city| city.owner_player_id() == actor)
        .map(|city| {
            city_summary(state, context, city, *stored.get(city.id()).unwrap_or(&0))
                .map(|summary| (city.name(), summary))
        })
        .collect::<Result<Vec<_>, _>>()?;
    cities.sort_by(|(a_name, a), (b_name, b)| {
        b.population
            .cmp(&a.population)
            .then_with(|| b.production.cmp(&a.production))
            .then_with(|| a_name.cmp(b_name))
            .then_with(|| a.city_id.cmp(&b.city_id))
    });
    let cities = cities
        .into_iter()
        .map(|(_, summary)| summary)
        .collect::<Box<[_]>>();
    let statistics = statistics(&units, &cities)?;
    Ok(EmpireOverview {
        revision: state.revision().get(),
        statistics,
        units,
        cities,
    })
}

fn city_summary(
    state: &GameState,
    context: EngineContext<'_>,
    city: &City,
    stored_artifacts: u64,
) -> Result<EmpireCitySummary, EmpireQueryError> {
    let economy = GameEngine::city_economy_details(
        state,
        context,
        CityYieldQuery::new(state.revision().get(), city.id()),
    )?;
    Ok(EmpireCitySummary {
        city_id: city.id().clone(),
        population: city.population(),
        buildings: count(city.buildings().len())?,
        territory_hexes: count(city.territory_hex_count())?,
        stored_artifacts,
        producing: city.production_queue().is_some(),
        food: economy.growth.food_deposit,
        production: economy.net_yield.production,
        gold: economy.net_yield.gold,
        defense: economy.net_yield.defense,
        science: economy.science.total,
    })
}

pub(super) fn statistics(
    units: &[EmpireUnitSummary],
    cities: &[EmpireCitySummary],
) -> Result<EmpireStatistics, EmpireQueryError> {
    let mut result = EmpireStatistics {
        units: count(units.len())?,
        cities: count(cities.len())?,
        ..EmpireStatistics::default()
    };
    for unit in units {
        let bucket = match unit.work {
            UnitWorkState::Ready => &mut result.ready_units,
            UnitWorkState::Ordered => &mut result.ordered_units,
            UnitWorkState::Waiting => &mut result.waiting_units,
        };
        *bucket = checked_sum(*bucket, 1)?;
    }
    for city in cities {
        result.population = result
            .population
            .checked_add(city.population)
            .ok_or(EconomyQueryError::ArithmeticOverflow)?;
        result.buildings = checked_sum(result.buildings, city.buildings)?;
        result.territory_hexes = checked_sum(result.territory_hexes, city.territory_hexes)?;
        result.stored_artifacts = checked_sum(result.stored_artifacts, city.stored_artifacts)?;
        result.producing_cities = checked_sum(result.producing_cities, u64::from(city.producing))?;
    }
    Ok(result)
}

fn count(value: usize) -> Result<u64, EmpireQueryError> {
    u64::try_from(value).map_err(|_| EconomyQueryError::ArithmeticOverflow.into())
}

fn checked_sum(left: u64, right: u64) -> Result<u64, EmpireQueryError> {
    left.checked_add(right)
        .ok_or_else(|| EconomyQueryError::ArithmeticOverflow.into())
}

use aonw_contracts::client::{
    ClientQueryResultDto, EmpireCitySummaryDto, EmpireStatisticsDto, EmpireUnitSummaryDto,
    UnitWorkStateDto,
};
use aonw_engine::{EmpireOverview, UnitWorkState};
use aonw_projection::SessionStamp;

/// Encodes recipient-owned empire evidence without applying client policy.
#[must_use]
pub fn encode_empire_overview(stamp: SessionStamp, value: &EmpireOverview) -> ClientQueryResultDto {
    let statistics = value.statistics;
    ClientQueryResultDto::EmpireOverview {
        stamp: crate::encode_client_stamp(stamp),
        movement_units_per_point: aonw_domain::MovementUnits::PER_POINT,
        statistics: EmpireStatisticsDto {
            units: statistics.units,
            ready_units: statistics.ready_units,
            ordered_units: statistics.ordered_units,
            waiting_units: statistics.waiting_units,
            cities: statistics.cities,
            population: statistics.population,
            buildings: statistics.buildings,
            territory_hexes: statistics.territory_hexes,
            producing_cities: statistics.producing_cities,
            stored_artifacts: statistics.stored_artifacts,
        },
        units: value
            .units
            .iter()
            .map(|unit| EmpireUnitSummaryDto {
                unit_id: unit.unit_id.as_str().to_owned(),
                kind: crate::encode_unit_kind(unit.kind),
                work: match unit.work {
                    UnitWorkState::Ready => UnitWorkStateDto::Ready,
                    UnitWorkState::Ordered => UnitWorkStateDto::Ordered,
                    UnitWorkState::Waiting => UnitWorkStateDto::Waiting,
                },
            })
            .collect(),
        cities: value
            .cities
            .iter()
            .map(|city| EmpireCitySummaryDto {
                city_id: city.city_id.as_str().to_owned(),
                population: city.population,
                buildings: city.buildings,
                territory_hexes: city.territory_hexes,
                stored_artifacts: city.stored_artifacts,
                producing: city.producing,
                food: city.food,
                production: city.production,
                gold: city.gold,
                defense: city.defense,
                science: city.science,
            })
            .collect(),
    }
}

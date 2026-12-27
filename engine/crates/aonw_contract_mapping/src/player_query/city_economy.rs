use super::encode::{yield_kind, yield_value};
use crate::{encode_city_project, encode_client_stamp};
use aonw_contracts::client::{
    CityCohesionDetailsDto, CityEconomyDetailsDto, CityEconomyProjectDto, CityEconomySourceDto,
    CityEconomySourceKindDto, CityGrowthDetailsDto, CityScienceDetailsDto,
    CityYieldContributionDto, ClientQueryResultDto,
};
use aonw_engine::{CityEconomyDetails, CityEconomySourceKind};
use aonw_projection::SessionStamp;

/// Encodes owned city evidence identically for every session adapter.
#[must_use]
pub fn encode_city_economy_details(
    stamp: SessionStamp,
    value: &CityEconomyDetails,
) -> ClientQueryResultDto {
    ClientQueryResultDto::CityEconomyDetails {
        stamp: encode_client_stamp(stamp),
        city_id: value.city_id.as_str().to_owned(),
        details: Box::new(CityEconomyDetailsDto {
            tile_contributions: value
                .tiles
                .contributions()
                .iter()
                .map(|item| CityYieldContributionDto {
                    kind: yield_kind(item.kind()),
                    coordinate: aonw_contracts::CoordinateDto {
                        col: item.coordinate().col(),
                        row: item.coordinate().row(),
                    },
                    value: yield_value(item.value()),
                })
                .collect(),
            tile_yield: yield_value(value.tiles.total()),
            sources: value
                .sources
                .iter()
                .map(|item| CityEconomySourceDto {
                    kind: source_kind(item.kind),
                    count: item.count,
                    value: yield_value(item.value),
                })
                .collect(),
            gross_yield: yield_value(value.gross_yield),
            net_yield: yield_value(value.net_yield),
            growth: CityGrowthDetailsDto {
                stored_food: value.growth.stored_food,
                growth_cost: value.growth.growth_cost,
                population_upkeep: value.growth.population_upkeep,
                net_food: value.growth.net_food,
                food_after_buildings: value.growth.food_after_buildings,
                stability_food_bonus: value.growth.stability_food_bonus,
                food_deposit: value.growth.food_deposit,
                growth_halted: value.growth.growth_halted,
                estimated_turns: value.growth.estimated_turns,
            },
            science: CityScienceDetailsDto {
                base: value.science.base,
                buildings: value.science.buildings,
                specialization: value.science.specialization,
                technology: value.science.technology,
                cap_adjustment: value.science.cap_adjustment,
                artifacts: value.science.artifacts,
                wonders: value.science.wonders,
                project: value.science.project,
                total: value.science.total,
            },
            cohesion: CityCohesionDetailsDto {
                core_city_id: value.cohesion.core_city_id.as_str().to_owned(),
                distance: value.cohesion.distance,
                connected: value.cohesion.connected,
                cost: value.cohesion.cost,
            },
            max_controlled_hexes: value.max_controlled_hexes,
            project: value.project.map(|item| CityEconomyProjectDto {
                kind: encode_city_project(item.kind),
                production: item.production,
                output: item.output,
            }),
        }),
    }
}

const fn source_kind(value: CityEconomySourceKind) -> CityEconomySourceKindDto {
    match value {
        CityEconomySourceKind::Center => CityEconomySourceKindDto::Center,
        CityEconomySourceKind::Population => CityEconomySourceKindDto::Population,
        CityEconomySourceKind::Worker => CityEconomySourceKindDto::Worker,
        CityEconomySourceKind::PassiveImprovement => CityEconomySourceKindDto::PassiveImprovement,
        CityEconomySourceKind::Artifact => CityEconomySourceKindDto::Artifact,
        CityEconomySourceKind::Buildings => CityEconomySourceKindDto::Buildings,
        CityEconomySourceKind::Wonders => CityEconomySourceKindDto::Wonders,
        CityEconomySourceKind::Technology => CityEconomySourceKindDto::Technology,
        CityEconomySourceKind::Specialization => CityEconomySourceKindDto::Specialization,
        CityEconomySourceKind::TechnologyGoldBonus => CityEconomySourceKindDto::TechnologyGoldBonus,
        CityEconomySourceKind::WonderGoldBonus => CityEconomySourceKindDto::WonderGoldBonus,
        CityEconomySourceKind::Stability => CityEconomySourceKindDto::Stability,
        CityEconomySourceKind::WonderProductionBonus => {
            CityEconomySourceKindDto::WonderProductionBonus
        }
        CityEconomySourceKind::PopulationUpkeep => CityEconomySourceKindDto::PopulationUpkeep,
        CityEconomySourceKind::RoadConnection => CityEconomySourceKindDto::RoadConnection,
        CityEconomySourceKind::WealthProject => CityEconomySourceKindDto::WealthProject,
    }
}

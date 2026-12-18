//! Frozen pre-migration research bytes for historical replay verification only.
//! The field order and the tie order below are both part of the old digest.

use aonw_contract_mapping::encode_player_research;
use aonw_contracts::{
    TechnologyIdDto,
    client::{ScienceYieldBreakdownDto, TechnologyEraDto},
};
use aonw_domain::TechnologyId as Id;
use aonw_projection::PlayerResearchView;
use serde::Serialize;

#[derive(Debug, Eq, PartialEq, Serialize)]
#[serde(rename_all = "camelCase")]
pub(super) struct Research {
    dominant_era: TechnologyEraDto,
    city_architecture: &'static str,
    active_technology_id: Option<TechnologyIdDto>,
    active_progress: Option<i64>,
    active_effective_cost: Option<u32>,
    science_overflow: i64,
    science_yield: ScienceYieldBreakdownDto,
}

pub(super) fn project(view: &PlayerResearchView) -> Research {
    let current = encode_player_research(view);
    Research {
        dominant_era: current.dominant_era,
        city_architecture: legacy_value(view.completed_technologies()),
        active_technology_id: current.active_technology_id,
        active_progress: current.active_progress,
        active_effective_cost: current.active_effective_cost,
        science_overflow: current.science_overflow,
        science_yield: current.science_yield,
    }
}

fn legacy_value(completed: &[Id]) -> &'static str {
    const VALUES: [&str; 4] = [
        "growthCivic",
        "tradeKnowledgeMaritime",
        "militaryFortified",
        "industryModern",
    ];
    let mut scores = [0_u16; VALUES.len()];
    for &technology in completed {
        let column = aonw_content::technology_catalog_position(technology).0;
        scores[legacy_group(technology)] += 1 + u16::from(column);
    }
    let mut first = 0;
    for index in 1..scores.len() {
        if scores[index] > scores[first] {
            first = index;
        }
    }
    VALUES[first]
}

const fn legacy_group(technology: Id) -> usize {
    match technology {
        Id::Agriculture
        | Id::AnimalHusbandry
        | Id::Storage
        | Id::WaterEngineering
        | Id::Irrigation
        | Id::Construction
        | Id::Medicine
        | Id::Administration
        | Id::CivilService
        | Id::Law
        | Id::UrbanPlanning
        | Id::Bureaucracy
        | Id::Specialization
        | Id::Urbanization => 0,
        Id::Trade
        | Id::Writing
        | Id::AdvancedTrade
        | Id::Banking
        | Id::Economy
        | Id::Education
        | Id::Mathematics
        | Id::ScientificMethod
        | Id::Fishing
        | Id::Navigation
        | Id::Shipbuilding
        | Id::Cartography
        | Id::NavalDoctrine => 1,
        Id::Hunting
        | Id::MilitaryOrganization
        | Id::HorsebackRiding
        | Id::Logistics
        | Id::Tactics
        | Id::Fortifications
        | Id::Siegecraft
        | Id::Strategy
        | Id::Nationalism => 2,
        Id::Mining
        | Id::Woodworking
        | Id::Craftsmanship
        | Id::Stoneworking
        | Id::Metallurgy
        | Id::Engineering
        | Id::Guilds
        | Id::IronWorking
        | Id::CoalMining
        | Id::Machinery
        | Id::Steel
        | Id::SteamPower
        | Id::Electricity
        | Id::Combustion
        | Id::Flight
        | Id::MassProduction
        | Id::Radio
        | Id::NuclearPhysics => 3,
    }
}

#[cfg(test)]
mod tests {
    use super::{Id, legacy_value};

    #[test]
    fn legacy_bytes_retain_historical_ties_and_weights() {
        assert_eq!(legacy_value(&[]), "growthCivic");
        assert_eq!(legacy_value(&[Id::Agriculture, Id::Mining]), "growthCivic");
        assert_eq!(
            legacy_value(&[Id::Mining, Id::Hunting]),
            "militaryFortified"
        );
        assert_eq!(
            legacy_value(&[Id::Trade, Id::Woodworking]),
            "tradeKnowledgeMaritime"
        );
        assert_eq!(
            legacy_value(&[Id::Agriculture, Id::Storage, Id::Radio]),
            "industryModern"
        );
    }
}

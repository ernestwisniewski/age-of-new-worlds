use aonw_content::{TechnologyBoost, TechnologyBoostCondition, TechnologyEffect, TechnologyUnlock};
use aonw_contracts::client::{
    ClientQueryResultDto, ResearchOptionDto, ScienceYieldBreakdownDto, ScienceYieldSourceDto,
    ScienceYieldSourceKindDto, TechnologyAvailabilityDto, TechnologyBoostConditionDto,
    TechnologyBoostDto, TechnologyEffectDto, TechnologyUnlockDto,
};
use aonw_engine::{ResearchOptions, ScienceYieldSourceKind, TechnologyAvailability};
use aonw_projection::SessionStamp;

use crate::{
    encode_city_building, encode_city_wonder, encode_client_stamp, encode_improvement,
    encode_resource, encode_technology, encode_unit_kind,
};

/// Maps the same recipient research result for local and server transports.
#[must_use]
pub fn encode_research_options(
    stamp: SessionStamp,
    value: &ResearchOptions,
) -> ClientQueryResultDto {
    ClientQueryResultDto::ResearchOptions {
        stamp: encode_client_stamp(stamp),
        player_id: value.player_id().as_str().to_owned(),
        active_technology_id: value.active_technology().map(encode_technology),
        science_overflow: value.science_overflow(),
        science_yield: ScienceYieldBreakdownDto {
            total: value.science_yield().total(),
            by_city_id: value
                .science_yield()
                .by_city_id()
                .iter()
                .map(|(city, amount)| (city.as_str().to_owned(), *amount))
                .collect(),
            sources: value
                .science_yield()
                .sources()
                .iter()
                .map(|source| ScienceYieldSourceDto {
                    city_id: source.city_id().as_str().to_owned(),
                    amount: source.amount(),
                    kind: source_kind(source.kind()),
                })
                .collect(),
        },
        recommendations: encode_recommendations(value),
        options: value
            .options()
            .iter()
            .map(|option| ResearchOptionDto {
                technology_id: encode_technology(option.technology()),
                era: crate::client_projection::technology_era(option.era()),
                availability: availability(option.availability()),
                effective_cost: option.effective_cost(),
                progress: option.progress(),
                turns_remaining: option.turns_remaining(),
                boost_discount_basis_points: option.boost_discount_basis_points(),
                prerequisites: option
                    .prerequisites()
                    .iter()
                    .copied()
                    .map(encode_technology)
                    .collect(),
                blocked_by: option
                    .blocked_by()
                    .iter()
                    .copied()
                    .map(encode_technology)
                    .collect(),
                unlocks: option.unlocks().iter().copied().map(unlock).collect(),
                effects: option.effects().iter().copied().map(effect).collect(),
                boosts: option.boosts().iter().copied().map(boost).collect(),
            })
            .collect(),
    }
}

const fn source_kind(value: ScienceYieldSourceKind) -> ScienceYieldSourceKindDto {
    match value {
        ScienceYieldSourceKind::CityScience => ScienceYieldSourceKindDto::CityScience,
        ScienceYieldSourceKind::CityResearchProject => {
            ScienceYieldSourceKindDto::CityResearchProject
        }
        ScienceYieldSourceKind::WorldArtifact => ScienceYieldSourceKindDto::WorldArtifact,
        ScienceYieldSourceKind::WorldWonder => ScienceYieldSourceKindDto::WorldWonder,
    }
}

const fn availability(value: TechnologyAvailability) -> TechnologyAvailabilityDto {
    match value {
        TechnologyAvailability::Unlocked => TechnologyAvailabilityDto::Unlocked,
        TechnologyAvailability::Active => TechnologyAvailabilityDto::Active,
        TechnologyAvailability::Available => TechnologyAvailabilityDto::Available,
        TechnologyAvailability::LockedByPrerequisites => {
            TechnologyAvailabilityDto::LockedByPrerequisites
        }
        TechnologyAvailability::LockedByTechnology => TechnologyAvailabilityDto::LockedByTechnology,
    }
}

const fn unlock(value: TechnologyUnlock) -> TechnologyUnlockDto {
    match value {
        TechnologyUnlock::Building(building) => TechnologyUnlockDto::Building {
            building_type: encode_city_building(building.domain()),
        },
        TechnologyUnlock::Improvement(improvement) => TechnologyUnlockDto::Improvement {
            improvement: encode_improvement(improvement.domain()),
        },
        TechnologyUnlock::ResourceVisibility(resource) => TechnologyUnlockDto::ResourceVisibility {
            resource: encode_resource(resource.domain()),
        },
        TechnologyUnlock::Unit(unit) => TechnologyUnlockDto::Unit {
            unit_type: encode_unit_kind(unit.domain()),
        },
        TechnologyUnlock::Wonder(wonder) => TechnologyUnlockDto::Wonder {
            wonder_type: encode_city_wonder(wonder.domain()),
        },
    }
}

const fn effect(value: TechnologyEffect) -> TechnologyEffectDto {
    use TechnologyEffect as Source;
    use TechnologyEffectDto as Wire;
    match value {
        Source::StrategicResourceProduction { resource, amount } => {
            Wire::StrategicResourceProduction {
                resource: encode_resource(resource.domain()),
                amount,
            }
        }
        Source::GlobalGoldMultiplier { basis_points } => {
            Wire::GlobalGoldMultiplier { basis_points }
        }
        Source::CityDefenseBonus { amount } => Wire::CityDefenseBonus { amount },
        Source::ArmyProductionMultiplier { basis_points } => {
            Wire::ArmyProductionMultiplier { basis_points }
        }
        Source::ArmyStrengthMultiplier { basis_points } => {
            Wire::ArmyStrengthMultiplier { basis_points }
        }
        Source::ArmyCombatStatsBonus {
            attack,
            defense,
            hit_points,
        } => Wire::ArmyCombatStatsBonus {
            attack,
            defense,
            hit_points,
        },
        Source::MaxControlledHexesBonus { amount } => Wire::MaxControlledHexesBonus { amount },
        Source::CityScienceBonus { amount } => Wire::CityScienceBonus { amount },
    }
}

fn boost(value: TechnologyBoost) -> TechnologyBoostDto {
    use TechnologyBoostCondition as Source;
    use TechnologyBoostConditionDto as Wire;
    let condition = match value.condition() {
        Source::ImprovementCount { improvement, count } => Wire::ImprovementCount {
            improvement: encode_improvement(improvement.domain()),
            count,
        },
        Source::ControlsAnyResource { resources } => Wire::ControlsAnyResource {
            resources: resources
                .iter()
                .map(|resource| encode_resource(resource.domain()))
                .collect(),
        },
    };
    TechnologyBoostDto {
        condition,
        discount_basis_points: value.discount_basis_points(),
    }
}

fn encode_recommendations(
    value: &ResearchOptions,
) -> Vec<aonw_contracts::client::ResearchRecommendationDto> {
    value
        .recommendations()
        .iter()
        .map(|entry| aonw_contracts::client::ResearchRecommendationDto {
            technology_id: encode_technology(entry.technology()),
            catalog_column: entry.catalog_position().0,
            catalog_row: entry.catalog_position().1,
            score: entry.score(),
            turns_remaining: entry.turns_remaining(),
            reasons: entry.reasons().map(recommendation_reason).collect(),
        })
        .collect()
}

const fn recommendation_reason(
    value: aonw_engine::ResearchRecommendationReason,
) -> aonw_contracts::client::ResearchRecommendationReasonDto {
    use aonw_contracts::client::ResearchRecommendationReasonDto as Wire;
    use aonw_engine::ResearchRecommendationReason as Core;
    match value {
        Core::Boost => Wire::Boost,
        Core::WorkerYields => Wire::WorkerYields,
        Core::Unlocks => Wire::Unlocks,
        Core::Effects => Wire::Effects,
        Core::NearCompletion => Wire::NearCompletion,
    }
}

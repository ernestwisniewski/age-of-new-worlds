use serde::{Deserialize, Serialize};

use crate::{
    CityBuildingTypeDto, CityProductionTargetDto, CitySpecializationTypeDto,
    StrategicResourceStockpileDto, TechnologyIdDto,
};

use super::ClientCommandRejectionCodeDto;

/// One production target, exact cost, and first authoritative blocker.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ProductionOptionDto {
    pub target: CityProductionTargetDto,
    pub cost: i64,
    #[serde(deserialize_with = "Option::deserialize")]
    pub rejection: Option<ClientCommandRejectionCodeDto>,
    pub forecast: ProductionForecastDto,
    pub availability: ProductionAvailabilityDto,
}

/// Owner research and local completion, independently of other blockers.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ProductionAvailabilityDto {
    #[serde(deserialize_with = "Option::deserialize")]
    pub required_technology: Option<TechnologyIdDto>,
    pub technology_unlocked: bool,
    pub completed_in_city: bool,
}

/// Current-rate progress and output for one production target.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ProductionForecastDto {
    pub invested_production: i64,
    pub production_per_turn: i64,
    #[serde(deserialize_with = "Option::deserialize")]
    pub estimated_turns: Option<u64>,
    #[serde(deserialize_with = "Option::deserialize")]
    pub project_output: Option<i64>,
    pub spawn_blocked: bool,
}

/// Exact production increment, gold price and availability of a rush command.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ProductionRushQuoteDto {
    pub production: i64,
    pub gold_cost: i64,
    #[serde(deserialize_with = "Option::deserialize")]
    pub rejection: Option<ClientCommandRejectionCodeDto>,
}

pub(super) fn read_oil_upkeep<'de, D: serde::Deserializer<'de>>(
    input: D,
) -> Result<Option<i64>, D::Error> {
    let amount = i64::deserialize(input)?;
    if amount <= 0 {
        return Err(serde::de::Error::custom(
            "oil upkeep must be positive when present",
        ));
    }
    Ok(Some(amount))
}

/// Unit option including ordered strategic-resource alternatives.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct UnitProductionOptionDto {
    pub option: ProductionOptionDto,
    #[serde(
        default,
        skip_serializing_if = "Option::is_none",
        deserialize_with = "read_oil_upkeep"
    )]
    pub oil_upkeep: Option<i64>,
    pub resource_options: Vec<StrategicResourceStockpileDto>,
    pub affordable_resource_option_indices: Vec<u32>,
}

/// One city specialization and its prerequisite state.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct CitySpecializationOptionDto {
    pub specialization: CitySpecializationTypeDto,
    pub required_building: CityBuildingTypeDto,
    pub rejection: Option<ClientCommandRejectionCodeDto>,
}

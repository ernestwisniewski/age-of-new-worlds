use serde::{Deserialize, Serialize};

use crate::{CoordinateDto, FieldImprovementKindDto, ResourceTypeDto};

/// Complete recipient-owned strategic inventory, including zero balances.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct StrategicResourceInventoryDto {
    pub balances: [StrategicResourceBalanceDto; 7],
    pub available_type_count: u8,
    pub shortage_type_count: u8,
    pub attention_count: u32,
    pub expiring_trade_ids: Vec<String>,
    pub allocations: Vec<StrategicResourceAllocationDto>,
    pub deposits: Vec<StrategicResourceDepositDto>,
}

/// One checked resource balance; quantities and presence have distinct meanings.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct StrategicResourceBalanceDto {
    pub resource: ResourceTypeDto,
    pub stockpiled: bool,
    pub controlled_deposits: i64,
    pub available: i64,
    pub allocated: i64,
    pub stored_total: i64,
    pub domestic_production: i64,
    pub imports: i64,
    pub exports: i64,
    pub net_per_turn: i64,
    #[serde(
        default,
        skip_serializing_if = "Option::is_none",
        deserialize_with = "StrategicResourceUpkeepDto::present"
    )]
    pub unit_upkeep: Option<StrategicResourceUpkeepDto>,
    pub source_count: i64,
    pub shortage: bool,
    pub no_free_stock: bool,
}

/// Current movement effects and projected demand for deployed units.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct StrategicResourceUpkeepDto {
    /// Demand per settlement at the current army size.
    pub per_turn: i64,
    /// Expected unmet demand at the next settlement.
    pub shortfall: i64,
    /// Whole turns covered at current rates, null when supply meets demand.
    #[serde(deserialize_with = "Option::deserialize")]
    pub turns_covered: Option<i64>,
    /// Movement lost this turn after an actual fuel deficit at settlement.
    #[serde(
        default,
        skip_serializing_if = "Option::is_none",
        deserialize_with = "StrategicResourceUpkeepDto::movement_penalty"
    )]
    pub movement_penalty_units: Option<u32>,
}

impl StrategicResourceUpkeepDto {
    fn movement_penalty<'de, D: serde::Deserializer<'de>>(
        input: D,
    ) -> Result<Option<u32>, D::Error> {
        match u32::deserialize(input)? {
            2 => Ok(Some(2)),
            _ => Err(serde::de::Error::custom("invalid movement penalty")),
        }
    }

    fn present<'de, D: serde::Deserializer<'de>>(input: D) -> Result<Option<Self>, D::Error> {
        Self::deserialize(input).map(Some)
    }
}

/// One resource already reserved by a recipient-owned production queue.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct StrategicResourceAllocationDto {
    pub city_id: String,
    pub resource: ResourceTypeDto,
    pub amount: i64,
}

/// One revealed recipient-controlled deposit, with optional extraction.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct StrategicResourceDepositDto {
    pub city_id: String,
    pub coordinate: CoordinateDto,
    pub resource: ResourceTypeDto,
    #[serde(deserialize_with = "Option::deserialize")]
    pub improvement: Option<FieldImprovementKindDto>,
    #[serde(deserialize_with = "Option::deserialize")]
    pub amount_per_turn: Option<i64>,
}

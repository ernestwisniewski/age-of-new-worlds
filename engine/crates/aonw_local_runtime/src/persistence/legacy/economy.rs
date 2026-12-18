//! Preserve the original forecast bytes when checking an archived command.

use aonw_contracts::ResourceTypeDto;
use aonw_contracts::client::{
    EconomyForecastDto, PlayerEconomyViewDto, StrategicResourceAmountDto,
    StrategicResourceInventoryDto, StrategicResourceSourceDto,
};
use serde::Serialize;

#[derive(Serialize)]
#[serde(rename_all = "camelCase")]
pub(super) struct Economy {
    strategic_resource_inventory: Box<StrategicResourceInventoryDto>,
    strategic_resource_shortages: Vec<ResourceTypeDto>,
    gold: i64,
    war_weariness: i64,
    stability_net: i64,
    strategic_resource_stockpile: Vec<StrategicResourceAmountDto>,
    strategic_resource_output: Vec<StrategicResourceAmountDto>,
    strategic_resource_sources: Vec<StrategicResourceSourceDto>,
    forecast: Forecast,
}

#[derive(Serialize)]
#[serde(rename_all = "camelCase")]
struct Forecast {
    treasury_warning: &'static str,
    #[serde(flatten)]
    values: EconomyForecastDto,
}

impl From<PlayerEconomyViewDto> for Economy {
    fn from(value: PlayerEconomyViewDto) -> Self {
        Self {
            strategic_resource_inventory: value.strategic_resource_inventory,
            strategic_resource_shortages: value.strategic_resource_shortages,
            gold: value.gold,
            war_weariness: value.war_weariness,
            stability_net: value.stability_net,
            strategic_resource_stockpile: value.strategic_resource_stockpile,
            strategic_resource_output: value.strategic_resource_output,
            strategic_resource_sources: value.strategic_resource_sources,
            forecast: Forecast {
                treasury_warning: historical_label(
                    value.forecast.treasury,
                    value.forecast.net_per_turn,
                ),
                values: value.forecast,
            },
        }
    }
}

fn historical_label(treasury: i64, income: i64) -> &'static str {
    if treasury < 0 {
        "negativeBalance"
    } else if i128::from(treasury) + i128::from(income) * 3 < 0 {
        "deficitWithinThreeTurns"
    } else {
        "none"
    }
}

#[cfg(test)]
mod tests {
    use super::historical_label;

    #[test]
    fn archived_labels_preserve_exact_thresholds_and_integer_limits() {
        assert_eq!(historical_label(-1, i64::MAX), "negativeBalance");
        assert_eq!(historical_label(3, -1), "none");
        assert_eq!(historical_label(2, -1), "deficitWithinThreeTurns");
        assert_eq!(
            historical_label(i64::MAX, i64::MIN),
            "deficitWithinThreeTurns"
        );
    }
}

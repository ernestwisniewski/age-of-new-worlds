use serde::{Deserialize, Serialize};

use crate::{CoordinateDto, FieldImprovementKindDto};

/// Recipient-owned action awaiting player input.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(
    tag = "type",
    rename_all = "camelCase",
    rename_all_fields = "camelCase",
    deny_unknown_fields
)]
pub enum PendingActionViewDto {
    ResearchSelection,
    CityWorkedHexSelection {
        city_id: String,
    },
    CityExpansionSelection {
        city_id: String,
    },
    WorkerActionSelection {
        unit_id: String,
        improvement: Option<FieldImprovementKindDto>,
    },
    MerchantTradeRouteSelection {
        unit_id: String,
    },
    MerchantMoveToCitySelection {
        unit_id: String,
    },
    UnitTurnSkip {
        unit_id: String,
        restore_movement_units: u32,
    },
    AttackTargeting {
        unit_id: String,
        defender: Option<CoordinateDto>,
    },
    CommanderMergeSelection {
        unit_id: String,
    },
}

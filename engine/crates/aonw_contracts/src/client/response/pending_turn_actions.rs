use crate::CoordinateDto;
use serde::{Deserialize, Serialize};

/// One unresolved task and the facts disclosed to its owner.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(
    tag = "type",
    rename_all = "camelCase",
    rename_all_fields = "camelCase",
    deny_unknown_fields
)]
pub enum PendingTurnActionDto {
    Unit {
        unit_id: String,
        coordinate: CoordinateDto,
        has_base_attack: bool,
        sees_foreign_unit: bool,
    },
    CityProduction {
        city_id: String,
        coordinate: CoordinateDto,
    },
    Research {},
}

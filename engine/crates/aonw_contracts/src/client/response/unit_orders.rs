use serde::{Deserialize, Deserializer, Serialize};

/// Independent saved movement timing; ordinary movement and skip may coexist.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct QueuedUnitMoveDto {
    /// Positive turns after the current turn, or null for current-turn/unknown timing.
    #[serde(deserialize_with = "positive_nullable_turns")]
    pub future_turns: Option<u32>,
}

fn positive_nullable_turns<'de, D: Deserializer<'de>>(
    deserializer: D,
) -> Result<Option<u32>, D::Error> {
    let turns = Option::<u32>::deserialize(deserializer)?;
    if turns == Some(0) {
        return Err(serde::de::Error::custom(
            "futureTurns must be positive or null",
        ));
    }
    Ok(turns)
}

/// Delivery route or reason for missing army supply.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum ArmySupplyStatusDto {
    /// Direct delivery from an owned city.
    City,
    /// Delivery from an owned, connected road.
    Road,
    /// A visible wartime blockade prevents delivery.
    Cut,
    /// A nearby city has no usable road for dispatch.
    NoRoad,
    /// No usable delivery point is close enough.
    OutOfRange,
}

/// Current supply and potential recovery for the selected land combat unit.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ArmySupplyDto {
    /// Kind of supply or cause of interruption.
    pub status: ArmySupplyStatusDto,
    /// Delivery tile only, without any upstream route or enemy data.
    #[serde(deserialize_with = "Option::deserialize")]
    pub source: Option<crate::CoordinateDto>,
    /// Hexes from the delivery point, if supplied.
    #[serde(deserialize_with = "Option::deserialize")]
    pub distance: Option<u32>,
    /// Delivery radius, if supplied.
    #[serde(deserialize_with = "Option::deserialize")]
    pub range: Option<u32>,
    /// Potential fortified healing before the maximum health cap.
    pub recovery_per_turn: u32,
}

impl ArmySupplyDto {
    pub(super) fn when_present<'de, D: Deserializer<'de>>(
        deserializer: D,
    ) -> Result<Option<Self>, D::Error> {
        let value = Self::deserialize(deserializer)?;
        let range = match value.status {
            ArmySupplyStatusDto::City => Some(2),
            ArmySupplyStatusDto::Road => Some(1),
            ArmySupplyStatusDto::Cut
            | ArmySupplyStatusDto::NoRoad
            | ArmySupplyStatusDto::OutOfRange => None,
        };
        let valid = match (&value.source, value.distance, range) {
            (Some(hex), Some(distance), Some(radius)) => {
                hex.col >= 0 && hex.row >= 0 && distance <= radius && value.recovery_per_turn == 2
            }
            (None, None, None) => value.recovery_per_turn == 1,
            _ => false,
        };
        if !valid || value.range != range {
            return Err(serde::de::Error::custom("inconsistent army supply"));
        }
        Ok(Some(value))
    }
}

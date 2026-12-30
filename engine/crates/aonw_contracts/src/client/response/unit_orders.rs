use std::collections::BTreeSet;

use serde::{Deserialize, Deserializer, Serialize};

use super::{ClientOutcomeDto, ClientQueryResultDto, ClientResponseBodyDto, ClientResponseDto};
use crate::{CoordinateDto, client::ClientCodecError};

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

/// Private supply layer for one selected land combat unit and query revision.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ArmySupplyMapDto {
    /// Known land covered directly by a city.
    pub city: Vec<CoordinateDto>,
    /// Remaining known land covered by a connected road.
    pub road: Vec<CoordinateDto>,
    /// Delivery tiles in order from dispatch city to unit, or a cut route.
    pub path: Vec<CoordinateDto>,
    /// Visible enemy positions obstructing delivery.
    pub blockades: Vec<CoordinateDto>,
    /// Operating road segments exposed to visible enemies.
    pub threatened: Vec<CoordinateDto>,
}

impl ArmySupplyMapDto {
    pub(super) fn when_present<'de, D: Deserializer<'de>>(
        deserializer: D,
    ) -> Result<Option<Box<Self>>, D::Error> {
        Self::deserialize(deserializer).map(Box::new).map(Some)
    }

    fn consistent(&self, supply: &ArmySupplyDto) -> bool {
        if !valid_tiles(&self.city, &self.road)
            || !valid_tiles(&self.blockades, &self.threatened)
            || !valid_tiles(&self.path, &[])
            || !self.path.windows(2).all(|pair| neighbors(pair[0], pair[1]))
        {
            return false;
        }
        match supply.status {
            ArmySupplyStatusDto::City | ArmySupplyStatusDto::Road => {
                let Some(distance) = supply.distance else {
                    return false;
                };
                let source = self.path.iter().rev().nth(distance as usize);
                source.is_some() && source == supply.source.as_ref()
            }
            ArmySupplyStatusDto::Cut => true,
            ArmySupplyStatusDto::NoRoad | ArmySupplyStatusDto::OutOfRange => self.path.is_empty(),
        }
    }
}

fn valid_tiles(a: &[CoordinateDto], b: &[CoordinateDto]) -> bool {
    let mut seen = BTreeSet::new();
    a.len() + b.len() <= 1200
        && a.iter()
            .chain(b)
            .all(|hex| hex.col >= 0 && hex.row >= 0 && seen.insert((hex.col, hex.row)))
}

fn neighbors(a: CoordinateDto, b: CoordinateDto) -> bool {
    let dq = i64::from(a.col) - i64::from(b.col);
    let dr = i64::from(a.row - a.col / 2) - i64::from(b.row - b.col / 2);
    dq.abs() + dr.abs() + (dq + dr).abs() == 2
}

impl ClientResponseDto {
    pub(crate) fn validate_supply_map(&self) -> Result<(), ClientCodecError> {
        if let ClientOutcomeDto::Success { response } = &self.outcome
            && let ClientResponseBodyDto::Query {
                result:
                    ClientQueryResultDto::UnitActionOptions {
                        supply, supply_map, ..
                    },
            } = response.as_ref()
        {
            match (supply, supply_map) {
                (Some(report), Some(layer)) if layer.consistent(report) => (),
                (None, None) => (),
                _ => return Err(ClientCodecError::InvalidSupplyMap),
            }
        }
        Ok(())
    }
}

use std::collections::BTreeSet;

use serde::{Deserialize, Deserializer, Serialize};

use super::{
    ClientCommandRejectionCodeDto, ClientOutcomeDto, ClientQueryResultDto, ClientResponseBodyDto,
    ClientResponseDto, ImprovementActionDto,
};
use crate::canonical::repair::{neighbors, valid_path, valid_tiles};
use crate::{CoordinateDto, client::ClientCodecError};

/// Visible potential losses for pillage, or the owner's restored access for repair.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct RoadImpactDto {
    /// Cities whose connection would change.
    pub cities: u32,
    /// Land combat units whose supply would change.
    pub units: u32,
}

impl RoadImpactDto {
    pub(super) fn when_present<'de, D: Deserializer<'de>>(
        input: D,
    ) -> Result<Option<Self>, D::Error> {
        crate::canonical::deserialize_object(input, "a road impact object").map(Some)
    }

    fn consistent(impact: Option<Self>, pillage: bool, repair: bool) -> bool {
        match impact {
            None => !pillage && !repair,
            Some(value) => {
                pillage != repair
                    && usize::try_from(value.units)
                        .is_ok_and(|n| n <= crate::MAX_GAME_STATE_UNIT_COUNT)
            }
        }
    }
}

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
    /// Units belonging to the recipient whose delivery currently depends on lifting a blockade.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub cut_unit_ids: Vec<String>,
    /// Known roads cut off from dispatch, including blocked segments.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub disconnected_roads: Vec<CoordinateDto>,
    /// Visible obstructions on the selected restoration path, dispatch first.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub path_blockades: Vec<CoordinateDto>,
    /// Optional safe, canonical return route. Absent for supplied units.
    #[serde(
        default,
        skip_serializing_if = "Option::is_none",
        deserialize_with = "ArmySupplyRecoveryDto::when_present"
    )]
    pub recovery: Option<ArmySupplyRecoveryDto>,
}

/// Route proposed to the owner, not a stored movement order.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ArmySupplyRecoveryDto {
    /// Movement order from the unit to a known supplied tile, including both ends.
    pub path: Vec<CoordinateDto>,
    /// Arrival turn counting the current turn as one.
    pub estimated_turns: u32,
    /// Total movement cost in fixed-point units.
    pub total_cost_units: u32,
    /// Potential healing per fortified turn at the destination.
    pub recovery_per_turn: u32,
}

impl ArmySupplyRecoveryDto {
    fn when_present<'de, D: Deserializer<'de>>(deserializer: D) -> Result<Option<Self>, D::Error> {
        Self::deserialize(deserializer).map(Some)
    }

    fn consistent(&self, layer: &ArmySupplyMapDto) -> bool {
        let [origin, steps @ .., target] = self.path.as_slice() else {
            return false;
        };
        let covered = |hex| layer.city.contains(hex) || layer.road.contains(hex);
        !covered(origin)
            && covered(target)
            && layer.path.last().is_none_or(|end| end == origin)
            && self.recovery_per_turn == 2
            && self.estimated_turns > 0
            && (self.estimated_turns as usize) < self.path.len()
            && (self.total_cost_units as usize) >= self.path.len() - 1
            && valid_path(&self.path)
            && steps
                .iter()
                .chain([target])
                .all(|hex| !layer.blockades.contains(hex) && !layer.threatened.contains(hex))
    }
}

impl ArmySupplyMapDto {
    pub(super) fn when_present<'de, D: Deserializer<'de>>(
        deserializer: D,
    ) -> Result<Option<Box<Self>>, D::Error> {
        Self::deserialize(deserializer).map(Box::new).map(Some)
    }

    fn consistent(&self, supply: &ArmySupplyDto, unit_id: &str) -> bool {
        if !valid_tiles(&self.city, &self.road)
            || !valid_tiles(&self.blockades, &self.threatened)
            || !valid_path(&self.path)
            || !self.valid_disruptions(supply.status, unit_id)
            || self
                .recovery
                .as_ref()
                .is_some_and(|return_plan| supply.source.is_some() || !return_plan.consistent(self))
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

    fn valid_disruptions(&self, status: ArmySupplyStatusDto, unit_id: &str) -> bool {
        let mut units = BTreeSet::new();
        if self.cut_unit_ids.len() > crate::MAX_GAME_STATE_UNIT_COUNT
            || !self
                .cut_unit_ids
                .iter()
                .all(|id| id.len() <= 128 && !id.trim().is_empty() && units.insert(id.as_str()))
            || !valid_tiles(&self.disconnected_roads, &self.threatened)
            || !valid_tiles(&self.path_blockades, &[])
        {
            return false;
        }
        let cut = status == ArmySupplyStatusDto::Cut;
        if !units.is_empty() && units.contains(unit_id) != cut {
            return false;
        }
        if self.path_blockades.is_empty() {
            return true;
        }
        let visible: BTreeSet<_> = self.blockades.iter().map(|h| (h.col, h.row)).collect();
        cut && self
            .path_blockades
            .iter()
            .all(|h| visible.contains(&(h.col, h.row)))
            && ordered_blockades(&self.path, &self.path_blockades)
    }
}

// A city's blocked dispatch road may sit beside the delivery path. All
// remaining blockers must occur in travel order on that path.
fn ordered_blockades(path: &[CoordinateDto], blockers: &[CoordinateDto]) -> bool {
    let (Some(city), Some(first)) = (path.first(), blockers.first()) else {
        return false;
    };
    let mut route = path.iter();
    let dispatch = !path.contains(first) && neighbors(*city, *first);
    blockers
        .iter()
        .skip(usize::from(dispatch))
        .all(|blocker| route.any(|at| at == blocker))
}

impl ClientResponseDto {
    pub(crate) fn validate_unit_options(&self) -> Result<(), ClientCodecError> {
        let ClientOutcomeDto::Success { response } = &self.outcome else {
            return Ok(());
        };
        let ClientResponseBodyDto::Query { result } = response.as_ref() else {
            return Ok(());
        };
        if let ClientQueryResultDto::WorkerOptions {
            coordinate,
            bypass_review,
            repair_plans,
            improvement_repair_plans,
            ..
        } = result
        {
            let mut origins = repair_plans.iter().map(|plan| plan.path.first()).chain(
                improvement_repair_plans
                    .iter()
                    .map(|plan| plan.path.first()),
            );
            if origins.any(|origin| bypass_review.is_some() || origin != Some(coordinate))
                || !super::improvement::consistent_plans(improvement_repair_plans)
            {
                return Err(ClientCodecError::InvalidRepairPlan);
            }
        }
        if let ClientQueryResultDto::UnitActionOptions {
            movement_units,
            has_cancelable_order,
            cancel_rejection_code,
            can_pillage_road,
            can_repair_road,
            road_impact,
            improvement_impact,
            supply,
            supply_map,
            unit_id,
            ..
        } = result
        {
            let available = *movement_units > 0
                && !*has_cancelable_order
                && !matches!(
                    cancel_rejection_code,
                    Some(
                        ClientCommandRejectionCodeDto::MatchFinished
                            | ClientCommandRejectionCodeDto::TurnPlayerNotActive
                    )
                );
            if !RoadImpactDto::consistent(*road_impact, *can_pillage_road, *can_repair_road)
                || (road_impact.is_some() && !available)
            {
                return Err(ClientCodecError::InvalidRoadImpact);
            }
            // The same unit may act on both layers, but cannot be a worker
            // on one and a raider on the other.
            if improvement_impact.is_some_and(|impact| {
                !available
                    || !impact.consistent()
                    || match impact.action {
                        ImprovementActionDto::Repair => *can_pillage_road,
                        ImprovementActionDto::Pillage => *can_repair_road,
                    }
            }) {
                return Err(ClientCodecError::InvalidImprovementImpact);
            }
            match (supply, supply_map) {
                (Some(report), Some(layer)) if layer.consistent(report, unit_id) => (),
                (None, None) => (),
                _ => return Err(ClientCodecError::InvalidSupplyMap),
            }
        }
        Ok(())
    }
}

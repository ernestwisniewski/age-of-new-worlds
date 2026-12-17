//! Authored v2 seats must each support an immediate, independent city site.

use std::collections::{BTreeMap, BTreeSet};

use aonw_domain::{HexCoord, UnitKind, UnitMovementDomain};

use super::{ScenarioUnitDefinition, ScenarioValidationError};
use crate::{MapDefinition, MapObjective, MovementCost, RulesetDefinition, terrain_entry_cost};

#[derive(Default)]
struct Seat {
    warrior: Option<HexCoord>,
    settler: Option<HexCoord>,
}

fn invalid(message: &'static str) -> ScenarioValidationError {
    ScenarioValidationError::new("$.initialUnits", message)
}

pub(super) fn validate(
    map: &MapDefinition,
    ruleset: &RulesetDefinition,
    units: &[ScenarioUnitDefinition],
) -> Result<(), ScenarioValidationError> {
    let mut occupied = map
        .objectives()
        .iter()
        .map(MapObjective::coordinate)
        .collect::<BTreeSet<_>>();
    let mut seats = BTreeMap::new();
    for unit in units {
        let position = unit.position();
        if !occupied.insert(position) {
            return Err(invalid(
                "standard units must be on distinct non-objective tiles",
            ));
        }
        let tile = map
            .tile_at(position)
            .ok_or_else(|| invalid("missing tile"))?;
        if terrain_entry_cost(tile, UnitMovementDomain::Land) == MovementCost::Blocked {
            return Err(invalid("standard units must start on passable land"));
        }
        let seat = seats
            .entry(unit.owner_player_id())
            .or_insert_with(Seat::default);
        let slot = match unit.kind() {
            UnitKind::Warrior => &mut seat.warrior,
            UnitKind::Settler => &mut seat.settler,
            _ => return Err(invalid("standard starts require warriors and settlers")),
        };
        if slot.replace(position).is_some() {
            return Err(invalid("duplicate unit kind for a standard seat"));
        }
    }
    if !(2..=4).contains(&seats.len()) {
        return Err(invalid("expected two to four standard seats"));
    }
    let city = ruleset.city();
    let mut centers = Vec::<HexCoord>::new();
    for seat in seats.values() {
        let (Some(center), Some(warrior)) = (seat.settler, seat.warrior) else {
            return Err(invalid("each seat needs one warrior and one settler"));
        };
        if warrior.distance_to(center) != 1 {
            return Err(invalid("each warrior must start next to its settler"));
        }
        let tile = map
            .tile_at(center)
            .ok_or_else(|| invalid("missing center"))?;
        if !tile.yield_terrain().permits_city_center()
            || map.neighbors(center).count() < city.founding_controlled_hexes() as usize
        {
            return Err(invalid("settler must start at a viable founding site"));
        }
        let minimum = u64::from(city.minimum_center_distance());
        if centers
            .iter()
            .any(|other| other.distance_to(center) < minimum)
        {
            return Err(invalid("standard city sites are too close"));
        }
        centers.push(center);
    }
    Ok(())
}

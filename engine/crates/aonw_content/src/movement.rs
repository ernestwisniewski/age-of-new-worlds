use aonw_domain::{MovementUnits, UnitMovementDomain};

use self::terrain_profile::TerrainProfile;
use crate::{TerrainType, TileDefinition};

mod terrain_profile;

/// Result of applying terrain passability and entry-cost rules.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum MovementCost {
    /// The destination cannot be entered.
    Blocked,
    /// The destination is passable at the given fixed-point cost.
    Passable(MovementUnits),
}

/// Computes the canonical terrain cost for entering a tile.
#[must_use]
pub fn terrain_entry_cost(tile: &TileDefinition, domain: UnitMovementDomain) -> MovementCost {
    let profile = TerrainProfile::from_tile(tile);
    if profile.has_mountain() {
        return MovementCost::Blocked;
    }
    if domain == UnitMovementDomain::Naval {
        return match profile.base {
            Some(TerrainType::Coast | TerrainType::Ocean) => {
                MovementCost::Passable(MovementUnits::new(2))
            }
            _ => MovementCost::Blocked,
        };
    }

    let Some(mut cost) = base_land_cost(profile.base) else {
        return MovementCost::Blocked;
    };
    if profile.has_forest()
        && (profile.base != Some(TerrainType::Snow)
            || profile.has_jungle()
            || profile.has_wetlands()
            || profile.has_hills())
    {
        cost += MovementUnits::PER_POINT;
    }
    if profile.has_jungle() {
        cost += MovementUnits::PER_POINT;
    }
    if profile.has_wetlands() {
        cost += MovementUnits::PER_POINT;
    }
    if profile.has_hills() {
        cost += MovementUnits::PER_POINT;
    }
    MovementCost::Passable(MovementUnits::new(cost))
}

const fn base_land_cost(base: Option<TerrainType>) -> Option<u32> {
    match base {
        Some(TerrainType::Grassland | TerrainType::Plains | TerrainType::Coast) => Some(2),
        Some(TerrainType::Desert | TerrainType::Tundra | TerrainType::Wetlands) => Some(4),
        Some(TerrainType::Snow) => Some(6),
        Some(
            TerrainType::Ocean
            | TerrainType::Lake
            | TerrainType::Forest
            | TerrainType::Jungle
            | TerrainType::Hills
            | TerrainType::Mountain
            | TerrainType::River,
        )
        | None => None,
    }
}

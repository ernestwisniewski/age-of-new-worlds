use aonw_content::{MapDefinition, TileDefinition};
pub use aonw_content::{MovementCost, terrain_entry_cost};
use aonw_domain::{HexCoord, MovementUnits, UnitMovementDomain};

use super::MovementAccess;
use crate::EngineContext;

fn movement_cost_for_edge(
    from_index: usize,
    to_index: usize,
    tile: &TileDefinition,
    domain: UnitMovementDomain,
    access: &MovementAccess,
) -> MovementCost {
    let base = terrain_entry_cost(tile, domain);
    movement_cost_for_base_edge(from_index, to_index, base, domain, access)
}

fn movement_cost_for_base_edge(
    from_index: usize,
    to_index: usize,
    base: MovementCost,
    domain: UnitMovementDomain,
    access: &MovementAccess,
) -> MovementCost {
    if domain != UnitMovementDomain::Land || matches!(base, MovementCost::Blocked) {
        return base;
    }
    let from_road = access.has_known_operational_road(from_index);
    let to_road = access.has_known_operational_road(to_index);
    if super::route_roads::road_edge(
        super::route_roads::road_node(from_road, access.has_known_city_center(from_index)),
        super::route_roads::road_node(to_road, access.has_known_city_center(to_index)),
    ) {
        MovementCost::Passable(MovementUnits::new(1))
    } else {
        base
    }
}

pub(super) fn movement_cost_for_index(
    from_index: usize,
    to: HexCoord,
    to_index: usize,
    map: &MapDefinition,
    domain: UnitMovementDomain,
    context: EngineContext<'_>,
    access: &MovementAccess,
) -> MovementCost {
    if let Some(compiled) = context.compiled_movement_map() {
        return movement_cost_for_base_edge(
            from_index,
            to_index,
            compiled.entry_cost(to_index, domain),
            domain,
            access,
        );
    }
    map.tile_at(to).map_or(MovementCost::Blocked, |tile| {
        movement_cost_for_edge(from_index, to_index, tile, domain, access)
    })
}

#[cfg(test)]
mod tests {
    use aonw_content::{TerrainType, TileDefinition};
    use aonw_domain::{HexCoord, MovementUnits, UnitMovementDomain};

    use super::{MovementCost, terrain_entry_cost};

    fn tile(terrains: Vec<TerrainType>) -> TileDefinition {
        TileDefinition::try_new_for_simulation(HexCoord::new(0, 0), terrains, Vec::new(), 0)
            .expect("valid terrain fixture")
    }

    #[test]
    fn land_costs_match_the_standard_rules() {
        assert_eq!(
            terrain_entry_cost(
                &tile(vec![TerrainType::Plains, TerrainType::Forest]),
                UnitMovementDomain::Land
            ),
            MovementCost::Passable(MovementUnits::new(4))
        );
        assert_eq!(
            terrain_entry_cost(
                &tile(vec![
                    TerrainType::Grassland,
                    TerrainType::Forest,
                    TerrainType::Hills
                ]),
                UnitMovementDomain::Land
            ),
            MovementCost::Passable(MovementUnits::new(6))
        );
        assert_eq!(
            terrain_entry_cost(&tile(vec![TerrainType::Mountain]), UnitMovementDomain::Land),
            MovementCost::Blocked
        );
    }

    #[test]
    fn primary_terrain_is_explicit() {
        assert!(
            TileDefinition::try_new_for_simulation(
                HexCoord::new(0, 0),
                vec![TerrainType::Forest],
                Vec::new(),
                0,
            )
            .is_err()
        );
    }

    #[test]
    fn naval_units_only_enter_coast_and_ocean() {
        assert_eq!(
            terrain_entry_cost(&tile(vec![TerrainType::Ocean]), UnitMovementDomain::Naval),
            MovementCost::Passable(MovementUnits::new(2))
        );
        assert_eq!(
            terrain_entry_cost(&tile(vec![TerrainType::Lake]), UnitMovementDomain::Naval),
            MovementCost::Blocked
        );
    }

    #[test]
    fn air_units_use_land_terrain_semantics() {
        assert_eq!(
            terrain_entry_cost(
                &tile(vec![TerrainType::Plains, TerrainType::Hills]),
                UnitMovementDomain::Air
            ),
            MovementCost::Passable(MovementUnits::new(4))
        );
    }
}

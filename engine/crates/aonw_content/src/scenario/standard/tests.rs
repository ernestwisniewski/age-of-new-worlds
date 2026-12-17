use std::collections::BTreeSet;

use aonw_domain::{HexCoord, MovementUnits, ResourceType};

use super::{InvalidStandardStart, artifacts, resources};
use crate::{GridLayout, MapDefinition, TerrainType, TileDefinition};

fn map(barrier: bool) -> MapDefinition {
    let mut tiles = Vec::new();
    for row in 0..6 {
        for col in 0..6 {
            let mut terrain = vec![TerrainType::Plains];
            if barrier && col == 1 {
                terrain.extend([TerrainType::Hills, TerrainType::Forest]);
            }
            tiles.push(
                TileDefinition::try_new_for_simulation(HexCoord::new(col, row), terrain, vec![], 0)
                    .expect("valid terrain"),
            );
        }
    }
    MapDefinition::try_new("plain", GridLayout::OddQFlatTop, 6, 6, tiles, vec![]).expect("map")
}

#[test]
fn seeded_resources_keep_category_order_and_tie_breaks() {
    let settlements = [HexCoord::new(1, 1), HexCoord::new(4, 4)];
    let mut occupied = BTreeSet::from(settlements);
    occupied.extend([HexCoord::new(1, 2), HexCoord::new(4, 3)]);
    let placements = resources::place(&map(false), &settlements, &mut occupied, 31_415);
    let result = placements
        .iter()
        .map(|placement| (placement.coordinate(), placement.resource()))
        .collect::<Vec<_>>();
    assert_eq!(
        result,
        [
            (HexCoord::new(3, 2), ResourceType::Wheat),
            (HexCoord::new(2, 3), ResourceType::Citrus),
            (HexCoord::new(1, 3), ResourceType::Cotton),
            (HexCoord::new(3, 3), ResourceType::Silk),
            (HexCoord::new(0, 1), ResourceType::Iron),
            (HexCoord::new(4, 5), ResourceType::Aluminium),
        ]
    );
}

#[test]
fn artifacts_cannot_require_a_return_trip_over_expensive_terrain() {
    let map = map(true);
    let settlements = [HexCoord::new(0, 0)];
    let occupied = BTreeSet::from(settlements);
    let place = |allowance| {
        artifacts::place(
            &map,
            &[],
            &settlements,
            &occupied,
            1,
            MovementUnits::new(allowance),
        )
    };
    assert_eq!(place(6).expect("outbound route").len(), 8);
    assert_eq!(
        place(4),
        Err(InvalidStandardStart("too few reachable artifact positions"))
    );
}

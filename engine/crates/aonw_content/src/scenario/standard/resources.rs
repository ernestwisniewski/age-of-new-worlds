use std::collections::BTreeSet;

use aonw_domain::ResourceType::{
    Aluminium, Apple, Banana, Citrus, Coal, Cocoa, Coffee, Cotton, Cow, Deer, Fish, Gems, Gold,
    Grapes, Horses, Iron, Ivory, Marble, Oil, Pearls, Rice, Sheep, Silk, Silver, Spices, Sugar,
    Tobacco, Uranium, Wheat,
};
use aonw_domain::{HexCoord, InitialResourcePlacement, ResourceType, UnitMovementDomain};

use crate::{MapDefinition, MovementCost, TerrainType, TileDefinition, terrain_entry_cost};

struct Generator(u32);

impl Generator {
    fn index(&mut self, length: usize) -> usize {
        self.0 = super::next_random(self.0);
        self.0 as usize % length.max(1)
    }
}

pub(super) fn place(
    map: &MapDefinition,
    settlements: &[HexCoord],
    occupied: &mut BTreeSet<HexCoord>,
    seed: u32,
) -> Vec<InitialResourcePlacement> {
    let mut random = Generator(seed ^ 0x6D2B_79F5);
    let mut placements = Vec::new();
    // Bonus, luxury, strategic. Rotate first choice separately in each round.
    let ranges = [(1..=3, 2), (2..=5, 3), (3..=7, 5)];
    for (category, (range, target)) in ranges.into_iter().enumerate() {
        let offset = random.index(settlements.len());
        for &origin in settlements
            .iter()
            .cycle()
            .skip(offset)
            .take(settlements.len())
        {
            let mut candidates = Vec::new();
            for tile in map.tiles() {
                let hex = tile.coordinate();
                if occupied.contains(&hex)
                    || terrain_entry_cost(tile, UnitMovementDomain::Land) == MovementCost::Blocked
                {
                    continue;
                }
                candidates.push((origin.distance_to(hex), tile));
            }
            if candidates
                .iter()
                .any(|(distance, _)| range.contains(distance))
            {
                candidates.retain(|(distance, _)| range.contains(distance));
            }
            // Score once per candidate, independent of sorting implementation.
            let mut ranked = candidates
                .into_iter()
                .map(|(distance, tile)| {
                    let hex = tile.coordinate();
                    let score = distance.abs_diff(target) * 100 + random.index(71) as u64;
                    ((score, hex.row(), hex.col()), tile)
                })
                .collect::<Vec<_>>();
            ranked.sort_unstable_by_key(|(key, _)| *key);
            let Some(&(_, tile)) = ranked.get(random.index(ranked.len().min(4))) else {
                continue;
            };
            let choices = profile(tile)[category];
            let resource = choices[random.index(choices.len())];
            occupied.insert(tile.coordinate());
            placements.push(InitialResourcePlacement::new(tile.coordinate(), resource));
        }
    }
    placements
}

// The original resource profiles have fixed precedence for mixed terrain.
fn profile(tile: &TileDefinition) -> [&'static [ResourceType]; 3] {
    let tags = tile.terrain_tags();
    if tags.iter().any(|tag| {
        matches!(
            tag,
            TerrainType::Ocean | TerrainType::Coast | TerrainType::Lake
        )
    }) {
        [&[Fish], &[Pearls], &[Oil]]
    } else if tags.contains(&TerrainType::Desert) {
        [
            &[Sheep, Citrus],
            &[Gold, Silver, Gems, Spices, Ivory],
            &[Oil, Uranium, Horses, Marble],
        ]
    } else if tags.contains(&TerrainType::Tundra) || tags.contains(&TerrainType::Snow) {
        [
            &[Deer, Sheep],
            &[Silver, Gems, Ivory],
            &[Coal, Oil, Uranium],
        ]
    } else if tags.contains(&TerrainType::Jungle) {
        [
            &[Banana, Citrus, Rice],
            &[Gems, Spices, Coffee, Cocoa, Sugar, Ivory],
            &[Aluminium, Coal, Iron, Horses],
        ]
    } else if tags.contains(&TerrainType::Forest) {
        [
            &[Deer, Apple, Sheep],
            &[Silk, Cotton, Grapes, Coffee, Cocoa, Tobacco],
            &[Coal, Iron, Horses, Marble],
        ]
    } else if tags.contains(&TerrainType::Wetlands) {
        [&[Rice, Fish], &[Silk, Spices, Sugar], &[Oil, Coal, Uranium]]
    } else if tags.contains(&TerrainType::Hills) {
        [
            &[Deer, Sheep, Apple],
            &[Gold, Silver, Gems, Ivory],
            &[Iron, Coal, Aluminium, Uranium, Marble],
        ]
    } else {
        [
            &[Wheat, Sheep, Cow, Apple, Citrus],
            &[Silk, Cotton, Grapes, Tobacco, Sugar, Gold],
            &[Horses, Iron, Coal, Aluminium, Uranium, Marble],
        ]
    }
}

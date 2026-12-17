use std::cmp::Reverse;
use std::collections::BTreeSet;

use aonw_domain::{
    ArtifactId, HexCoord, MovementUnits, Unit, UnitMovementDomain, WorldArtifact,
    WorldArtifactLocation, WorldArtifactType,
};

use super::ScenarioBootstrapError::{self, InvalidStandardStart};
use crate::{MapDefinition, MovementCost, TerrainType, TileDefinition, terrain_entry_cost};

const TYPES: [(&str, WorldArtifactType); 8] = [
    (
        "artifact.ancientImperialCrown",
        WorldArtifactType::AncientImperialCrown,
    ),
    (
        "artifact.astronomersTablets",
        WorldArtifactType::AstronomersTablets,
    ),
    ("artifact.prophetMask", WorldArtifactType::ProphetMask),
    ("artifact.heroSword", WorldArtifactType::HeroSword),
    ("artifact.merchantsSeal", WorldArtifactType::MerchantsSeal),
    (
        "artifact.firstPeoplesChronicle",
        WorldArtifactType::FirstPeoplesChronicle,
    ),
    (
        "artifact.templeReliquary",
        WorldArtifactType::TempleReliquary,
    ),
    ("artifact.queensMirror", WorldArtifactType::QueensMirror),
];

pub(super) fn place(
    map: &MapDefinition,
    units: &[Unit],
    settlements: &[HexCoord],
    occupied: &BTreeSet<HexCoord>,
    seed: u32,
    allowance: MovementUnits,
) -> Result<Vec<WorldArtifact>, ScenarioBootstrapError> {
    let reachable = carrier_region(map, settlements, allowance);
    let candidates = map
        .tiles()
        .iter()
        .filter(|tile| {
            reachable.contains(&tile.coordinate()) && !occupied.contains(&tile.coordinate())
        })
        .collect::<Vec<_>>();
    if candidates.len() < TYPES.len() {
        return Err(InvalidStandardStart("too few reachable artifact positions"));
    }

    let cols = i32::from(map.cols());
    let rows = i32::from(map.rows());
    let anchors = [
        (cols / 4, rows / 4),
        (3 * cols / 4, rows / 4),
        (cols / 4, 3 * rows / 4),
        (3 * cols / 4, 3 * rows / 4),
        (cols / 2, rows / 5),
        (cols / 2, 4 * rows / 5),
        (cols / 5, rows / 2),
        (4 * cols / 5, rows / 2),
    ];
    let mut selected = Vec::new();
    let mut artifacts = Vec::with_capacity(TYPES.len());
    for ((id, kind), anchor) in TYPES.into_iter().zip(anchors) {
        let tile = candidates
            .iter()
            .filter(|tile| !selected.contains(&tile.coordinate()))
            .max_by_key(|tile| rank(tile, units, &selected, anchor, seed))
            .ok_or(InvalidStandardStart("no remaining artifact position"))?;
        let id = ArtifactId::new(id).map_err(|_| InvalidStandardStart("invalid artifact id"))?;
        selected.push(tile.coordinate());
        artifacts.push(WorldArtifact::new(
            id,
            kind,
            WorldArtifactLocation::Map(tile.coordinate()),
        ));
    }
    Ok(artifacts)
}

// Require a reversible path to a potential capital even after the carrier
// drops to two movement points. Resources and objectives allow traversal.
fn carrier_region(
    map: &MapDefinition,
    settlements: &[HexCoord],
    allowance: MovementUnits,
) -> BTreeSet<HexCoord> {
    let mut region = BTreeSet::new();
    let mut frontier = settlements.to_vec();
    while let Some(hex) = frontier.pop() {
        let Some(tile) = map.tile_at(hex) else {
            continue;
        };
        let cost = terrain_entry_cost(tile, UnitMovementDomain::Land);
        let affordable = matches!(cost, MovementCost::Passable(value) if value <= allowance);
        if affordable && region.insert(hex) {
            frontier.extend(map.neighbors(hex));
        }
    }
    region
}

fn rank(
    tile: &TileDefinition,
    units: &[Unit],
    selected: &[HexCoord],
    anchor: (i32, i32),
    seed: u32,
) -> (u8, i128, Reverse<i32>, Reverse<i32>) {
    let hex = tile.coordinate();
    let start_distance = units
        .iter()
        .map(|unit| hex.distance_to(unit.position()))
        .min()
        .unwrap_or(0);
    // Prefer a gap of four hexes, then two on small maps, then any free tile.
    let tier = match start_distance {
        0..=1 => 0,
        2..=3 => 1,
        _ => 2,
    };
    let spacing = selected
        .iter()
        .map(|&other| hex.distance_to(other))
        .min()
        .unwrap_or(10);
    let terrain = i128::from(tile.height())
        + tile
            .terrain_tags()
            .iter()
            .map(|tag| match tag {
                TerrainType::Desert | TerrainType::Jungle => 4,
                TerrainType::Hills | TerrainType::Forest | TerrainType::Wetlands => 3,
                TerrainType::Tundra | TerrainType::Snow => 2,
                TerrainType::Coast => 1,
                _ => 0_i128,
            })
            .sum::<i128>();
    let dc = i128::from(hex.col() - anchor.0);
    let dr = i128::from(hex.row() - anchor.1);
    let jitter = super::next_random(
        seed ^ hex.col().cast_unsigned().wrapping_mul(73_856_093)
            ^ hex.row().cast_unsigned().wrapping_mul(19_349_663),
    ) % 9;
    let score = terrain * 12 + i128::from(spacing) * 7 + i128::from(start_distance) * 4
        - (dc * dc + dr * dr)
        + i128::from(jitter);
    (tier, score, Reverse(hex.row()), Reverse(hex.col()))
}

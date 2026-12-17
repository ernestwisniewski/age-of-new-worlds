//! Versioned match-start generation. The base map stays immutable, and the
//! generated placements live in the initial game state for saves and replays.

use std::collections::{BTreeMap, BTreeSet};

use aonw_domain::{
    EconomyState, InitialResourceDistribution, MatchIdentity, Unit, UnitKind, WorldArtifact,
};

use super::ScenarioBootstrapError::{self, InvalidStandardStart};
use crate::{MapDefinition, MapObjective, RulesetDefinition, TileDefinition};

mod artifacts;
mod resources;
#[cfg(test)]
mod tests;

pub(super) fn initial_world(
    map: &MapDefinition,
    ruleset: &RulesetDefinition,
    units: &[Unit],
    seed: i64,
) -> Result<(EconomyState, Vec<WorldArtifact>), ScenarioBootstrapError> {
    let settlements = units
        .iter()
        .filter(|unit| unit.kind() == UnitKind::Settler)
        .map(Unit::position)
        .collect::<Vec<_>>();
    if settlements.is_empty() {
        return Err(InvalidStandardStart("no settler positions"));
    }

    let mut occupied = units.iter().map(Unit::position).collect::<BTreeSet<_>>();
    occupied.extend(map.objectives().iter().map(MapObjective::coordinate));
    occupied.extend(
        map.tiles()
            .iter()
            .filter(|tile| !tile.resources().is_empty())
            .map(TileDefinition::coordinate),
    );

    // Both historical generators use the low 32 bits of the seed.
    let [a, b, c, d, ..] = seed.to_le_bytes();
    let random_seed = u32::from_le_bytes([a, b, c, d]);
    let placements = resources::place(map, &settlements, &mut occupied, random_seed);
    let distribution = InitialResourceDistribution::try_new(seed, placements)
        .map_err(|_| InvalidStandardStart("duplicate resource position"))?;
    // No participant accounts exist until the match identity is attached.
    let economy = EconomyState::try_new(
        &MatchIdentity::default(),
        map.bounds(),
        BTreeMap::new(),
        BTreeMap::new(),
        BTreeMap::new(),
        BTreeMap::new(),
        distribution,
    )
    .map_err(|_| InvalidStandardStart("invalid initial economy"))?;
    let allowance = ruleset
        .maximum_movement(UnitKind::Warrior, true)
        .ok_or(InvalidStandardStart("missing artifact carrier definition"))?;
    let artifacts = artifacts::place(map, units, &settlements, &occupied, random_seed, allowance)?;
    Ok((economy, artifacts))
}

// Keep the generator independent of the platform's random number provider.
fn next_random(value: u32) -> u32 {
    value.wrapping_mul(1_664_525).wrapping_add(1_013_904_223)
}

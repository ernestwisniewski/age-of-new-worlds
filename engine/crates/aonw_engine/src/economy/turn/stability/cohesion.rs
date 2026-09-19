use std::collections::BTreeSet;

use aonw_content::{RulesetDefinition, StabilityValues};
use aonw_domain::{City, GameState, PlayerId};

use super::EconomyTurnError;

pub(crate) fn city_cohesion_details(
    state: &GameState,
    ruleset: &RulesetDefinition,
    city: &City,
) -> Result<crate::CityCohesionDetails, EconomyTurnError> {
    let player = city.owner_player_id();
    let cities = state
        .cities()
        .iter()
        .filter(|candidate| candidate.owner_player_id() == player)
        .collect::<Vec<_>>();
    let core = core_city(&cities, player)
        .ok_or_else(|| EconomyTurnError::new("controlled city has no core city"))?;
    Ok(crate::CityCohesionDetails {
        core_city_id: core.id().clone(),
        distance: city.center().distance_to(core.center()),
        connected: territory_is_connected(city),
        cost: city_cohesion_cost(city, core, ruleset.economy().stability_values())?,
    })
}

pub(super) fn core_city<'a>(cities: &[&'a City], player: &PlayerId) -> Option<&'a City> {
    cities
        .iter()
        .copied()
        .find(|city| {
            city.founding_owner_player_id()
                .unwrap_or(city.owner_player_id())
                == player
        })
        .or_else(|| cities.iter().copied().min_by_key(|city| city.id()))
}

pub(super) fn city_cohesion_cost(
    city: &City,
    core: &City,
    values: StabilityValues,
) -> Result<i64, EconomyTurnError> {
    let distance =
        i64::try_from(city.center().distance_to(core.center())).map_err(EconomyTurnError::new)?;
    let frontier = distance
        .saturating_sub(i64::from(values.cohesion_reach_radius))
        .max(0)
        .checked_mul(values.frontier_cost_per_hex)
        .ok_or_else(|| EconomyTurnError::new("frontier cohesion overflow"))?;
    let disconnected = if territory_is_connected(city) {
        0
    } else {
        values.disconnected_city_cost
    };
    frontier
        .checked_add(disconnected)
        .ok_or_else(|| EconomyTurnError::new("city cohesion overflow"))
}

fn territory_is_connected(city: &City) -> bool {
    let territory = std::iter::once(city.center())
        .chain(city.controlled_hexes().iter().copied())
        .collect::<BTreeSet<_>>();
    let Some(start) = territory.first().copied() else {
        return true;
    };
    let mut visited = BTreeSet::from([start]);
    let mut frontier = vec![start];
    while let Some(current) = frontier.pop() {
        for neighbor in current.neighbors() {
            if territory.contains(&neighbor) && visited.insert(neighbor) {
                frontier.push(neighbor);
            }
        }
    }
    visited.len() == territory.len()
}

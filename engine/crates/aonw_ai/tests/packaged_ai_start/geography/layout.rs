use std::collections::BTreeSet;

use aonw_content::{MapDefinition, MovementCost, RulesetDefinition, terrain_entry_cost};
use aonw_domain::{GameState, HexCoord, PlayerId, UnitKind, UnitMovementDomain};
use aonw_engine::{CityPlanningQuery, DiplomacyPolicyQuery, EngineContext, GameEngine};
use serde_json::{Value, json};

use super::super::{Opening, STARTER, load_scenario};

// An upper bound before claims, movement, visibility and combat. Count each
// set of centers once by either skipping the next site or occupying it.
fn layouts(sites: &[HexCoord], count: usize, minimum: u64) -> usize {
    if count == 0 {
        return 1;
    }
    let Some((&site, rest)) = sites.split_first() else {
        return 0;
    };
    let compatible = rest
        .iter()
        .copied()
        .filter(|&other| site.distance_to(other) >= minimum)
        .collect::<Vec<_>>();
    layouts(rest, count, minimum) + layouts(&compatible, count - 1, minimum)
}

#[test]
fn the_two_starter_capitals_leave_room_for_at_most_three_other_centers() {
    let (map, scenario, _) = load_scenario(STARTER.0, STARTER.1, 0, Opening::Authored);
    let [first, second] = super::PLAYERS.map(|owner| {
        scenario
            .initial_units()
            .iter()
            .find(|unit| {
                unit.kind() == UnitKind::Settler && unit.owner_player_id().as_str() == owner
            })
            .expect("starting settler")
            .position()
    });
    let minimum = u64::from(
        RulesetDefinition::standard()
            .city()
            .minimum_center_distance(),
    );
    let sites = map
        .tiles()
        .iter()
        .filter(|tile| tile.yield_terrain().permits_city_center())
        .map(aonw_content::TileDefinition::coordinate)
        .filter(|&site| site.distance_to(first) >= minimum && site.distance_to(second) >= minimum)
        .collect::<Vec<_>>();
    assert_eq!(sites.len(), 9, "candidates beyond both capitals");
    assert_eq!(layouts(&sites, 2, minimum), 22, "compatible pairs");
    assert_eq!(layouts(&sites, 3, minimum), 16, "compatible triples");
    assert_eq!(
        layouts(&sites, 4, minimum),
        0,
        "no room for two third cities"
    );

    // The usual second cities leave two adjacent sites for a single city.
    let east = HexCoord::new(5, 1);
    let west = HexCoord::new(1, 3);
    assert!(sites.contains(&east) && sites.contains(&west) && east.distance_to(west) >= minimum);
    let mut remaining = sites
        .into_iter()
        .filter(|&site| site.distance_to(east) >= minimum && site.distance_to(west) >= minimum)
        .collect::<Vec<_>>();
    remaining.sort_unstable();
    assert_eq!(remaining, [HexCoord::new(2, 6), HexCoord::new(3, 6)]);
    let distances = |site| [first, east, second, west].map(|center| center.distance_to(site));
    assert_eq!(distances(remaining[0]), [5, 6, 3, 3]);
    assert_eq!(distances(remaining[1]), [6, 6, 3, 4]);
}

// A static upper bound on land access from either friendly city. Ignore
// units, movement points and threats. Never enter a foreign center, even
// in the comparison that permits crossing the surrounding territory.
pub(super) fn access(state: &GameState, map: &MapDefinition, player: &PlayerId) -> Value {
    let context = EngineContext::canonical(player, map, RulesetDefinition::standard());
    let sites = GameEngine::city_planning(
        state,
        context,
        CityPlanningQuery::new(state.revision().get()),
    )
    .expect("charted sites")
    .city_sites;
    let mut terrain = map
        .tiles()
        .iter()
        .filter(|tile| terrain_entry_cost(tile, UnitMovementDomain::Land) != MovementCost::Blocked)
        .map(aonw_content::TileDefinition::coordinate)
        .collect::<BTreeSet<_>>();
    let mut origins = Vec::new();
    let mut closed = BTreeSet::new();
    for city in state.cities() {
        if city.owner_player_id() == player {
            origins.push(city.center());
            continue;
        }
        terrain.remove(&city.center());
        let access = DiplomacyPolicyQuery::between(state, player, city.owner_player_id())
            .expect("participants");
        if !access.can_enter_territory() {
            closed.extend(city.controlled_hexes().iter().copied());
        }
    }
    let allowed = terrain.difference(&closed).copied().collect();
    let blocked = closed
        .intersection(&terrain)
        .map(|h| [h.col(), h.row()])
        .collect::<Vec<_>>();
    json!({
        "sites": sites.len(), "closed": blocked,
        "throughTerritory": connected_sites(terrain, &origins, &sites),
        "currentBorders": connected_sites(allowed, &origins, &sites),
    })
}

fn connected_sites(
    mut land: BTreeSet<HexCoord>,
    origins: &[HexCoord],
    sites: &[HexCoord],
) -> usize {
    let mut frontier = origins.to_vec();
    let mut reachable = 0;
    while let Some(at) = frontier.pop() {
        if land.remove(&at) {
            reachable += usize::from(sites.binary_search(&at).is_ok());
            frontier.extend(at.neighbors().filter(|n| land.contains(n)));
        }
    }
    reachable
}

#[test]
fn the_last_crossing_connects_both_settlement_sites_to_either_city() {
    let at = |row| HexCoord::new(1, row);
    let mut land = (0..=7).map(at).collect::<BTreeSet<_>>();
    let origins = [at(0), at(1)];
    let sites = [at(6), at(7)];
    assert_eq!(connected_sites(land.clone(), &origins, &sites), 2);
    land.remove(&at(4));
    assert_eq!(connected_sites(land, &origins, &sites), 0);
}

use aonw_content::RulesetDefinition;
use aonw_domain::{HexCoord, UnitKind};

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

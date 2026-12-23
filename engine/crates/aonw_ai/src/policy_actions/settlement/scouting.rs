use aonw_domain::{CityProductionTarget, HexCoord, UnitKind};
use aonw_engine::CityPlanning;
use aonw_local_runtime::{PlayerViewSnapshot, ReachableTileView};

use super::{clear_of_rivals, friendly_ground, is_founder, neighbor_count, occupied};
use crate::strategy::is_military;

// While the capital trains a worker, the next few moves can reveal more of
// the frontier. Avoid racing a rival to an incompletely surveyed site.
pub(super) fn alternatives(
    snapshot: &PlayerViewSnapshot,
    origin: HexCoord,
    planning: &CityPlanning,
    usable: impl Fn(HexCoord) -> bool,
) -> Vec<HexCoord> {
    let training_worker = snapshot
        .cities()
        .iter()
        .filter_map(|city| city.owned_details()?.production_queue())
        .any(|queue| queue.target() == CityProductionTarget::Unit(UnitKind::Worker));
    if !training_worker {
        return Vec::new();
    }
    let rivals = snapshot
        .units()
        .iter()
        .filter(|unit| unit.owner_player_id() != snapshot.recipient_player_id() && is_founder(unit))
        .map(|unit| HexCoord::new(unit.col(), unit.row()))
        .collect::<Vec<_>>();
    let candidates = planning
        .city_sites
        .iter()
        .copied()
        .filter(|&hex| neighbor_count(hex, &planning.growth_tiles) >= 3 && usable(hex));
    unclaimed_sites(origin, &rivals, candidates)
}

// These distances describe local options, not paths through unexplored land.
fn unclaimed_sites(
    origin: HexCoord,
    rivals: &[HexCoord],
    candidates: impl Iterator<Item = HexCoord>,
) -> Vec<HexCoord> {
    let nearest = |hex: HexCoord| rivals.iter().map(|&other| hex.distance_to(other)).min();
    if nearest(origin) != Some(2) {
        return Vec::new();
    }
    let mut contested = false;
    let mut alternatives = Vec::new();
    for hex in candidates {
        let distance = origin.distance_to(hex);
        match nearest(hex) {
            Some(other) if other > 2 => alternatives.push(hex),
            Some(other) if distance <= 2 && other <= distance => contested = true,
            _ => {}
        }
    }
    if contested { alternatives } else { Vec::new() }
}

pub(super) fn coverage(at: HexCoord, alternatives: &[HexCoord]) -> usize {
    alternatives
        .iter()
        .filter(|&&site| at.distance_to(site) <= 2)
        .count()
}

// A patrol just outside the exclusion radius can still close in before
// the next turn. With no frontier to survey, take a free friendly exit
// only if it increases the distance to the nearest visible patrol.
pub(super) fn safer_ground<'a>(
    snapshot: &PlayerViewSnapshot,
    origin: HexCoord,
    steps: impl Iterator<Item = &'a ReachableTileView>,
) -> Option<HexCoord> {
    let actor = snapshot.recipient_player_id();
    let distance = |at: HexCoord| {
        snapshot
            .units()
            .iter()
            .filter(|u| u.owner_player_id() != actor && is_military(u.kind()))
            .map(|u| at.distance_to(HexCoord::new(u.col(), u.row())))
            .min()
    };
    let current = distance(origin)?;
    if current != 3 {
        return None;
    }
    steps
        .filter(|tile| {
            let at = tile.coordinate;
            !snapshot.cities().iter().any(|city| city.center() == at)
                && friendly_ground(snapshot, at)
                && !occupied(snapshot, at)
                && clear_of_rivals(snapshot, at)
        })
        .filter_map(|tile| {
            let next = distance(tile.coordinate)?;
            (next > current).then_some((std::cmp::Reverse(next), tile.cost, tile.coordinate))
        })
        .min()
        .map(|(_, _, at)| at)
}

// Leave shelter only for a safe, visible opening on unclaimed land.
// Restrict the unknown neighbors to the extent of the player's discoveries
// so a map edge cannot look like unexplored territory.
pub(super) fn frontier<'a>(
    snapshot: &PlayerViewSnapshot,
    origin: HexCoord,
    growth: &[HexCoord],
    steps: impl Iterator<Item = &'a ReachableTileView>,
) -> Option<HexCoord> {
    let known = snapshot.fog().discovered_hexes();
    let first = known.first()?;
    let last = known.last()?;
    let (min_row, max_row) = known
        .iter()
        .fold((first.row(), first.row()), |(lo, hi), h| {
            (lo.min(h.row()), hi.max(h.row()))
        });
    let unknown = |at: HexCoord| {
        at.neighbors()
            .filter(|h| {
                (first.col()..=last.col()).contains(&h.col())
                    && (min_row..=max_row).contains(&h.row())
                    && known.binary_search(h).is_err()
            })
            .count()
    };
    let current = unknown(origin);
    steps
        .filter(|tile| {
            let at = tile.coordinate;
            growth.binary_search(&at).is_ok()
                && neighbor_count(at, growth) >= 3
                && !occupied(snapshot, at)
                && clear_of_rivals(snapshot, at)
        })
        .map(|tile| (unknown(tile.coordinate), tile))
        .filter(|&(count, _)| count > current)
        .min_by_key(|&(count, tile)| (std::cmp::Reverse(count), tile.cost, tile.coordinate))
        .map(|(_, tile)| tile.coordinate)
}

// A lone site with room only for the initial claims can guide discovery
// without qualifying as a destination for the third city.
pub(super) fn small_site(
    planning: &CityPlanning,
    city_count: usize,
    kind: UnitKind,
    fog: bool,
) -> Option<HexCoord> {
    let [site] = planning.city_sites.as_slice() else {
        return None;
    };
    (city_count == 2
        && kind == UnitKind::Settler
        && fog
        && neighbor_count(*site, &planning.growth_tiles) == 2)
        .then_some(*site)
}

pub(super) fn toward_site<'a>(
    snapshot: &PlayerViewSnapshot,
    origin: HexCoord,
    site: HexCoord,
    steps: impl Iterator<Item = &'a ReachableTileView>,
) -> Option<HexCoord> {
    let distance = origin.distance_to(site);
    if distance <= 1 {
        return None;
    }
    let patrols = snapshot
        .units()
        .iter()
        .filter(|unit| {
            unit.owner_player_id() != snapshot.recipient_player_id()
                && crate::strategy::is_military(unit.kind())
        })
        .map(|unit| HexCoord::new(unit.col(), unit.row()));
    // Inspect just one visible step, then reconsider with the new discoveries.
    steps
        .filter(|tile| {
            let at = tile.coordinate;
            origin.distance_to(at) == 1
                && at.distance_to(site) < distance
                && !occupied(snapshot, at)
                && clear_of_rivals(snapshot, at)
                && patrols
                    .clone()
                    .all(|enemy| at.distance_to(enemy) >= origin.distance_to(enemy))
        })
        .min_by_key(|tile| (tile.cost, tile.coordinate))
        .map(|tile| tile.coordinate)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn only_a_local_race_can_divert_the_settler() {
        let origin = HexCoord::new(3, 1);
        let shared = HexCoord::new(2, 1);
        let outside = HexCoord::new(6, 1);
        let rival = HexCoord::new(1, 1);
        let options = |others: &[HexCoord], candidates: &[HexCoord]| {
            unclaimed_sites(origin, others, candidates.iter().copied())
        };
        let both = [shared, outside];
        assert_eq!(options(&[rival], &both), [outside]);
        assert!(options(&[], &both).is_empty());
        assert!(options(&[shared], &both).is_empty());
        assert!(options(&[HexCoord::new(0, 1)], &both).is_empty());
        assert!(options(&[rival], &[outside]).is_empty());
        assert!(options(&[rival, HexCoord::new(5, 1)], &both).is_empty());
    }
}

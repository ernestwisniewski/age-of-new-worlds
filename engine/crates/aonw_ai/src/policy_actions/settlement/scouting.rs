use aonw_domain::{CityProductionTarget, HexCoord, UnitKind};
use aonw_engine::CityPlanning;
use aonw_local_runtime::PlayerViewSnapshot;

use super::{is_founder, neighbor_count};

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
        .map(|unit| HexCoord::new(unit.col(), unit.row()));
    let candidates = planning
        .city_sites
        .iter()
        .copied()
        .filter(|&hex| neighbor_count(hex, &planning.growth_tiles) >= 3 && usable(hex));
    unclaimed_sites(origin, rivals, candidates)
}

// These distances describe local options, not paths through unexplored land.
fn unclaimed_sites(
    origin: HexCoord,
    rivals: impl Iterator<Item = HexCoord> + Clone,
    candidates: impl Iterator<Item = HexCoord>,
) -> Vec<HexCoord> {
    let nearest = |hex: HexCoord| rivals.clone().map(|other| hex.distance_to(other)).min();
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
            unclaimed_sites(origin, others.iter().copied(), candidates.iter().copied())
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

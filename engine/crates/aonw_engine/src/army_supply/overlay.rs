//! Selected-unit overlay. Only this query expands the supply network onto terrain.

use std::collections::{BTreeMap, BTreeSet, VecDeque, btree_map::Entry};

use aonw_domain::{GameState, HexCoord, PlayerId, Unit, UnitId};

use super::{
    Anchors, ArmySupply, ArmySupplyResolver, ArmySupplyStatus, RoadNetwork, blockaded,
    foreign_territory, own_road,
};

/// Recipient-safe coverage at the same revision as the selected unit's report.
/// Sets use canonical coordinate order. The delivery path uses travel order.
#[derive(Clone, Debug, Default, Eq, PartialEq)]
pub struct ArmySupplyMap {
    /// Known land supplied directly by at least one dispatching city.
    pub city: Vec<HexCoord>,
    /// Known land supplied by roads outside direct city coverage.
    pub road: Vec<HexCoord>,
    /// Dispatch city through the delivery point to the unit, including both ends.
    /// For an interrupted delivery, the route assumes visible blockades are lifted.
    pub path: Vec<HexCoord>,
    /// Visible hostile units interrupting supply roads or owned deliveries.
    pub blockades: Vec<HexCoord>,
    /// Operational supply roads adjacent to visible hostile land combat units.
    pub threatened: Vec<HexCoord>,
    /// Owned land combat units cut off by visible blockades, in ID order.
    pub cut_unit_ids: Vec<UnitId>,
    /// Known roads that would reconnect to a city if visible blockades were lifted.
    pub disconnected_roads: Vec<HexCoord>,
    /// Visible obstructions to the selected cut path, starting with any dispatch gate.
    pub path_blockades: Vec<HexCoord>,
    /// A safe, executable return to supply, independent of the delivery path.
    pub recovery: Option<super::ArmySupplyRecovery>,
}

#[derive(Default)]
struct Coverage {
    city: BTreeSet<HexCoord>,
    road: BTreeSet<HexCoord>,
    blockades: BTreeSet<HexCoord>,
    threatened: BTreeSet<HexCoord>,
}

impl ArmySupplyResolver<'_> {
    pub(crate) fn map_for_unit(&mut self, unit: &Unit, supply: ArmySupply) -> ArmySupplyMap {
        let owner = unit.owner_player_id();
        let mut coverage = Coverage::default();
        let mut path = self.city_coverage(unit, supply, &mut coverage);
        self.road_coverage(unit, supply, &mut coverage, &mut path);
        // Supply describes a hypothetical destination, independent of movement
        // or current occupancy. Only disclose land known to the recipient.
        coverage.city.retain(|&hex| self.known_land(owner, hex));
        coverage
            .road
            .retain(|&hex| !coverage.city.contains(&hex) && self.known_land(owner, hex));
        coverage
            .threatened
            .retain(|&hex| self.known_land(owner, hex));
        ArmySupplyMap {
            city: coverage.city.into_iter().collect(),
            road: coverage.road.into_iter().collect(),
            path,
            blockades: coverage.blockades.into_iter().collect(),
            threatened: coverage.threatened.into_iter().collect(),
            ..ArmySupplyMap::default()
        }
    }

    fn city_coverage(
        &self,
        unit: &Unit,
        supply: ArmySupply,
        coverage: &mut Coverage,
    ) -> Vec<HexCoord> {
        let owner = unit.owner_player_id();
        let position = unit.position();
        let mut best = None;
        for city in self
            .state
            .cities()
            .iter()
            .filter(|city| city.owner_player_id() == owner)
        {
            let center = city.center();
            let mut closed = false;
            let open = self.can_dispatch(owner, center, &mut closed);
            if !open && !closed {
                continue;
            }
            if open {
                coverage.city.insert(center);
                coverage.city.extend(center.neighbors());
            }
            let distance = center.distance_to(position);
            let mut via = None;
            for hex in center.neighbors() {
                if !self.known_land(owner, hex) || foreign_territory(self.state, owner, hex) {
                    continue;
                }
                let blocked = blockaded(self.state, owner, self.ruleset, hex);
                if open && !blocked {
                    coverage.city.extend(hex.neighbors());
                }
                if distance == 2 && hex.distance_to(position) == 1 {
                    // Prefer an open corridor even if the city's dispatch road is cut.
                    let candidate = (blocked, hex);
                    if via.is_none_or(|current| candidate < current) {
                        via = Some(candidate);
                    }
                }
            }
            if distance > 2 || (distance == 2 && via.is_none()) {
                continue;
            }
            if supply.status == ArmySupplyStatus::Cut
                || (supply.status == ArmySupplyStatus::City && supply.source == Some(center))
            {
                let candidate = (distance, center, via);
                if best.is_none_or(|current| candidate < current) {
                    best = Some(candidate);
                }
            }
        }
        let Some((_, center, via)) = best else {
            return Vec::new();
        };
        let mut path = vec![center];
        if let Some((blocked, hex)) = via {
            path.push(hex);
            if blocked {
                coverage.blockades.insert(hex);
            }
        }
        if center != position {
            path.push(position);
        }
        path
    }

    fn road_coverage(
        &mut self,
        unit: &Unit,
        supply: ArmySupply,
        coverage: &mut Coverage,
        path: &mut Vec<HexCoord>,
    ) {
        let state = self.state;
        let ruleset = self.ruleset;
        let owner = unit.owner_player_id();
        let position = unit.position();
        let roads = self.player_roads(owner);
        for &hex in roads
            .active
            .keys()
            .filter(|&&hex| own_road(state, owner, hex))
        {
            coverage.road.insert(hex);
            coverage.road.extend(hex.neighbors());
            if hex
                .neighbors()
                .any(|at| blockaded(state, owner, ruleset, at))
            {
                coverage.threatened.insert(hex);
            }
        }
        if roads.has_blockade {
            let restored = roads.without_blockades.get_or_insert_with(|| {
                RoadNetwork::anchors_without_blockades(state, owner, ruleset)
            });
            // A blocked dispatch road may be off the last two hops into town.
            // Ignore disconnected stubs, foreign territory and innocent roads
            // downstream of a blockade.
            for &hex in restored.keys() {
                if own_road(state, owner, hex) && blockaded(state, owner, ruleset, hex) {
                    coverage.blockades.insert(hex);
                }
            }
        }
        let (source, anchors) = match supply.status {
            ArmySupplyStatus::Road => (supply.source, &roads.active),
            ArmySupplyStatus::Cut if path.is_empty() => {
                let Some(restored) = roads.without_blockades.as_ref() else {
                    return;
                };
                let source = std::iter::once(position)
                    .chain(position.neighbors())
                    .filter(|&hex| own_road(state, owner, hex) && restored.contains_key(&hex))
                    .min_by_key(|&hex| (position.distance_to(hex), hex));
                (source, restored)
            }
            _ => return,
        };
        if let Some(source) = source {
            *path = road_path(state, owner, anchors, source);
            if !path.is_empty() && source != position {
                path.push(position);
            }
        }
    }
}

// Search backwards from the delivery point, stopping at the first owned
// center. Canonical neighbor order breaks ties between shortest paths.
fn road_path(
    state: &GameState,
    owner: &PlayerId,
    anchors: &Anchors,
    source: HexCoord,
) -> Vec<HexCoord> {
    let mut next = BTreeMap::from([(source, source)]);
    let mut frontier = VecDeque::from([source]);
    while let Some(mut at) = frontier.pop_front() {
        if state
            .city_at(at)
            .is_some_and(|city| city.owner_player_id() == owner)
        {
            let mut path = vec![at];
            while at != source {
                at = next[&at];
                path.push(at);
            }
            return path;
        }
        for neighbor in at.neighbors() {
            if anchors.contains_key(&neighbor)
                && let Entry::Vacant(slot) = next.entry(neighbor)
            {
                slot.insert(at);
                frontier.push_back(neighbor);
            }
        }
    }
    Vec::new()
}

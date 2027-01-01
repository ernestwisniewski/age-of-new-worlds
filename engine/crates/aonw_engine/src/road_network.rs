//! Derived city connections and temporary road blockades for one recipient.

mod impact;
pub use impact::RoadImpact;

use std::collections::{BTreeMap, BTreeSet, btree_map::Entry};

use aonw_content::RulesetDefinition;
use aonw_domain::{
    CityId, DiplomaticRelationStatus, FogVisibility, GameState, HexCoord, PlayerId, Unit,
    UnitMovementDomain,
};

/// Whether an owned, operational segment can serve intercity traffic.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum RoadStatus {
    /// This component connects at least two of the player's cities.
    Connected,
    /// A visible hostile land combat unit has interrupted traffic.
    Blockaded,
    /// The segment belongs to no active intercity component.
    Isolated,
}

/// Derived from the current state only. No path or connectivity is persisted.
#[derive(Clone, Debug, Default, Eq, PartialEq)]
pub struct RoadNetwork {
    cities: BTreeSet<CityId>,
    roads: BTreeMap<HexCoord, RoadStatus>,
}

#[derive(Clone, Copy)]
enum Node<'a> {
    Road,
    City(&'a CityId),
}

impl RoadNetwork {
    /// Computes the same connections for settlement, supply and the recipient view.
    #[must_use]
    pub fn for_player(state: &GameState, player: &PlayerId, ruleset: &RulesetDefinition) -> Self {
        Self::derive(state, player, ruleset, None, false, &[])
    }

    /// The road planner also needs a city representative for each component,
    /// including single cities and the roads that lead only to them.
    pub(crate) fn with_anchors(
        state: &GameState,
        player: &PlayerId,
        ruleset: &RulesetDefinition,
    ) -> (Self, BTreeMap<HexCoord, CityId>) {
        Self::after_construction(state, player, ruleset, &[])
    }

    /// Preview only validated new segments, without cloning or mutating the world.
    pub(crate) fn after_construction(
        state: &GameState,
        player: &PlayerId,
        ruleset: &RulesetDefinition,
        build: &[HexCoord],
    ) -> (Self, BTreeMap<HexCoord, CityId>) {
        let mut anchors = BTreeMap::new();
        let network = Self::derive(state, player, ruleset, Some(&mut anchors), false, build);
        (network, anchors)
    }

    pub(crate) fn has_blockade(&self) -> bool {
        self.roads
            .values()
            .any(|&status| status == RoadStatus::Blockaded)
    }

    /// Check whether lifting visible blockades alone would restore a connection.
    /// Ownership, territory and operational status still constrain this graph.
    pub(crate) fn anchors_without_blockades(
        state: &GameState,
        player: &PlayerId,
        ruleset: &RulesetDefinition,
    ) -> BTreeMap<HexCoord, CityId> {
        let mut anchors = BTreeMap::new();
        Self::derive(state, player, ruleset, Some(&mut anchors), true, &[]);
        anchors
    }

    fn derive(
        state: &GameState,
        player: &PlayerId,
        ruleset: &RulesetDefinition,
        anchors: Option<&mut BTreeMap<HexCoord, CityId>>,
        ignore_blockades: bool,
        build: &[HexCoord],
    ) -> Self {
        let mut network = Self::default();
        let mut remaining = BTreeMap::new();
        for segment in state.transport_network().segments() {
            if !segment.is_operational() || segment.built_by_player_id() != player {
                continue;
            }
            let hex = segment.coordinate();
            if !ignore_blockades && blockaded(state, player, ruleset, hex) {
                network.roads.insert(hex, RoadStatus::Blockaded);
            } else {
                network.roads.insert(hex, RoadStatus::Isolated);
                if !foreign_territory(state, player, hex) {
                    remaining.insert(hex, Node::Road);
                }
            }
        }
        for &hex in build {
            remaining.insert(hex, Node::Road);
            network.roads.insert(hex, RoadStatus::Isolated);
        }
        if remaining.is_empty() && anchors.is_none() {
            return network;
        }
        for city in state.cities() {
            if city.owner_player_id() == player {
                remaining.insert(city.center(), Node::City(city.id()));
            }
        }
        network.connect_components(remaining, anchors);
        network
    }

    fn connect_components(
        &mut self,
        mut remaining: BTreeMap<HexCoord, Node<'_>>,
        mut anchors: Option<&mut BTreeMap<HexCoord, CityId>>,
    ) {
        let mut stack = Vec::new();
        let mut cities = Vec::new();
        let mut component = Vec::new();
        while let Some(first) = remaining.pop_first() {
            stack.push(first);
            while let Some((hex, node)) = stack.pop() {
                if let Node::City(id) = node {
                    cities.push(id);
                }
                component.push(hex);
                for neighbor in hex.neighbors() {
                    let Entry::Occupied(next) = remaining.entry(neighbor) else {
                        continue;
                    };
                    // A city joins its incoming roads but adjacent city centers
                    // alone do not provide a road connection.
                    if matches!((node, next.get()), (Node::City(_), Node::City(_))) {
                        continue;
                    }
                    stack.push(next.remove_entry());
                }
            }
            if let Some(index) = anchors.as_deref_mut()
                && let Some(&anchor) = cities.first()
            {
                index.extend(component.iter().map(|&hex| (hex, anchor.clone())));
            }
            if cities.len() >= 2 {
                self.cities.extend(cities.drain(..).cloned());
                for hex in &component {
                    if let Some(status @ RoadStatus::Isolated) = self.roads.get_mut(hex) {
                        *status = RoadStatus::Connected;
                    }
                }
            }
            cities.clear();
            component.clear();
        }
    }

    /// Whether this city qualifies for one connection bonus.
    #[must_use]
    pub fn connected(&self, city_id: &CityId) -> bool {
        self.cities.contains(city_id)
    }

    /// Number of distinct cities qualifying across all components.
    #[must_use]
    pub fn connected_count(&self) -> usize {
        self.cities.len()
    }

    /// Only operational roads built by this recipient have a status.
    #[must_use]
    pub fn status(&self, coordinate: HexCoord) -> Option<RoadStatus> {
        self.roads.get(&coordinate).copied()
    }
}

pub(crate) fn foreign_territory(state: &GameState, player: &PlayerId, hex: HexCoord) -> bool {
    let fog = state.fog_of_war();
    fog.visibility(player, hex) == FogVisibility::Visible
        && state.city_controlling(hex).is_some_and(|city| {
            city.owner_player_id() != player
                && fog.visibility(player, city.center()) != FogVisibility::Hidden
        })
}

// Only the unit kind is public. Do not inspect a commander's private army.
pub(crate) fn land_combat_unit(ruleset: &RulesetDefinition, unit: &Unit) -> bool {
    ruleset.unit(unit.kind()).is_some_and(|definition| {
        definition.capabilities().movement_domain.domain() == UnitMovementDomain::Land
            && definition.combat().attack() > 0
    })
}

pub(crate) fn blockaded(
    state: &GameState,
    player: &PlayerId,
    ruleset: &RulesetDefinition,
    hex: HexCoord,
) -> bool {
    if state.fog_of_war().visibility(player, hex) != FogVisibility::Visible {
        return false;
    }
    visible_blockader(state, player, ruleset, hex)
}

/// Caller must verify sight first, including newly revealed tiles after movement.
pub(crate) fn visible_blockader(
    state: &GameState,
    player: &PlayerId,
    ruleset: &RulesetDefinition,
    hex: HexCoord,
) -> bool {
    state.units_at(hex).any(|unit| {
        unit.owner_player_id() != player
            && land_combat_unit(ruleset, unit)
            && state
                .diplomacy()
                .relation_between(player, unit.owner_player_id())
                .is_some_and(|relation| relation.status() == DiplomaticRelationStatus::War)
    })
}

#[cfg(test)]
mod tests;

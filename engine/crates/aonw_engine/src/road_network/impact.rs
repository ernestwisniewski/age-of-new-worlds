//! Strategic consequences of the road order available at one revision.

use std::collections::{BTreeMap, BTreeSet};

use aonw_domain::{
    City, DiplomaticRelationStatus, FogVisibility, GameState, HexCoord, PlayerId, Unit,
    UnitMovementDomain,
};

use super::{Node, RoadNetwork, blockaded, foreign_territory, land_combat_unit};
use crate::movement::{MovementCost, terrain_entry_cost};
use crate::{ArmySupplyResolver, EngineContext};

/// Exact gains for an owned repair, or potential losses on the visible enemy
/// network after the raider leaves. Counts are independent of the supply cap.
#[derive(Clone, Copy, Debug, Default, Eq, PartialEq)]
pub struct RoadImpact {
    /// Cities gaining or losing the intercity connection bonus.
    pub cities: u32,
    /// Land combat units gaining or losing all sources of delivery.
    pub units: u32,
}

impl RoadImpact {
    pub(crate) fn repair(state: &GameState, context: EngineContext<'_>, site: HexCoord) -> Self {
        let owner = context.actor_player_id();
        let rules = context.ruleset();
        // The construction forecast assumes an open build site. A captured
        // territory or remaining blockade can still prevent a repair paying off.
        if foreign_territory(state, owner, site) || blockaded(state, owner, rules, site) {
            return Self::default();
        }
        let before = RoadNetwork::for_player(state, owner, rules);
        let (after, active) = RoadNetwork::after_construction(state, owner, rules, &[site]);
        let mut resolver = ArmySupplyResolver::new(state, context.map(), rules);
        let units = state
            .units()
            .iter()
            .filter(|unit| {
                unit.owner_player_id() == owner
                    && resolver.delivery_status(unit) == Some(false)
                    && resolver.supplied_after_construction(unit, &after, &active)
            })
            .count();
        Self {
            cities: count(
                after
                    .connected_count()
                    .saturating_sub(before.connected_count()),
            ),
            units: count(units),
        }
    }

    pub(crate) fn pillage(state: &GameState, context: EngineContext<'_>, raider: &Unit) -> Self {
        VisibleFront {
            state,
            context,
            raider,
        }
        .estimate()
    }
}

fn count(value: usize) -> u32 {
    u32::try_from(value).unwrap_or(u32::MAX)
}

/// A foreign road's builder and its actual delivery network are private.
/// Model each visible wartime opponent separately on the same candidate
/// roads. Never run supply queries from an opponent's perspective.
struct VisibleFront<'a> {
    state: &'a GameState,
    context: EngineContext<'a>,
    raider: &'a Unit,
}

impl VisibleFront<'_> {
    fn visible(&self, hex: HexCoord) -> bool {
        self.state
            .fog_of_war()
            .visibility(self.context.actor_player_id(), hex)
            == FogVisibility::Visible
    }

    fn estimate(&self) -> RoadImpact {
        let actor = self.context.actor_player_id();
        let mut opponents = BTreeMap::<&PlayerId, Vec<&City>>::new();
        for city in self.state.cities() {
            let owner = city.owner_player_id();
            if owner != actor
                && self.visible(city.center())
                && self
                    .state
                    .diplomacy()
                    .relation_between(actor, owner)
                    .is_some_and(|relation| relation.status() == DiplomaticRelationStatus::War)
            {
                opponents.entry(owner).or_default().push(city);
            }
        }
        let mut impact = RoadImpact::default();
        for (owner, cities) in opponents {
            let mut roads = self.candidate_roads(owner);
            if !roads.contains(&self.raider.position()) {
                continue;
            }
            let before = self.coverage(owner, &cities, &roads);
            roads.remove(&self.raider.position());
            let after = self.coverage(owner, &cities, &roads);
            let units = self
                .state
                .units()
                .iter()
                .filter(|unit| {
                    unit.owner_player_id() == owner
                        && self.visible(unit.position())
                        && land_combat_unit(self.context.ruleset(), unit)
                        && before.supplied.contains(&unit.position())
                        && !after.supplied.contains(&unit.position())
                })
                .count();
            impact.cities += count(before.connected.saturating_sub(after.connected));
            impact.units += count(units);
        }
        impact
    }

    fn candidate_roads(&self, owner: &PlayerId) -> BTreeSet<HexCoord> {
        self.state
            .transport_network()
            .segments()
            .iter()
            .filter_map(|road| {
                let hex = road.coordinate();
                (self.visible(hex)
                    && road.is_operational()
                    && road.built_by_player_id() != self.context.actor_player_id()
                    && self.state.city_at(hex).is_none()
                    && self.open(owner, hex))
                .then_some(hex)
            })
            .collect()
    }

    // Called only for visible tiles. Retain the actor's other blockades
    // without inspecting diplomatic relations between two foreign players.
    fn open(&self, owner: &PlayerId, hex: HexCoord) -> bool {
        if self
            .state
            .city_controlling(hex)
            .is_some_and(|city| self.visible(city.center()) && city.owner_player_id() != owner)
        {
            return false;
        }
        !self.state.units_at(hex).any(|unit| {
            unit.owner_player_id() == self.context.actor_player_id()
                && unit.id() != self.raider.id()
                && land_combat_unit(self.context.ruleset(), unit)
        })
    }

    fn coverage(&self, owner: &PlayerId, cities: &[&City], roads: &BTreeSet<HexCoord>) -> Coverage {
        let mut nodes: BTreeMap<_, _> = roads.iter().map(|&hex| (hex, Node::Road)).collect();
        nodes.extend(
            cities
                .iter()
                .map(|city| (city.center(), Node::City(city.id()))),
        );
        let mut network = RoadNetwork::default();
        let mut anchors = BTreeMap::new();
        network.connect_components(nodes, Some(&mut anchors));
        let mut supplied = BTreeSet::new();
        for &hex in roads {
            if anchors.contains_key(&hex) {
                supplied.insert(hex);
                supplied.extend(hex.neighbors());
            }
        }
        for city in cities {
            let center = city.center();
            if !center.neighbors().any(|hex| roads.contains(&hex)) {
                continue;
            }
            // Direct dispatch extends to distance two through an open land tile.
            supplied.insert(center);
            supplied.extend(center.neighbors());
            for via in center.neighbors() {
                if self.visible(via)
                    && self.open(owner, via)
                    && self.context.map().tile_at(via).is_some_and(|tile| {
                        matches!(
                            terrain_entry_cost(tile, UnitMovementDomain::Land),
                            MovementCost::Passable(_)
                        )
                    })
                {
                    supplied.extend(via.neighbors());
                }
            }
        }
        Coverage {
            connected: network.connected_count(),
            supplied,
        }
    }
}

struct Coverage {
    connected: usize,
    supplied: BTreeSet<HexCoord>,
}

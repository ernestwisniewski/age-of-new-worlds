//! Local army supply derived from the owner's knowledge at a single revision.

mod disruptions;
mod overlay;
mod recovery;
pub use overlay::ArmySupplyMap;
pub use recovery::ArmySupplyRecovery;
pub(crate) use recovery::ReturnCheck;

use std::collections::BTreeMap;

use aonw_content::{MapDefinition, RulesetDefinition};
use aonw_domain::{CityId, FogVisibility, GameState, HexCoord, PlayerId, Unit, UnitMovementDomain};

use crate::movement::{MovementCost, terrain_entry_cost};
use crate::road_network::{RoadNetwork, blockaded, foreign_territory, land_combat_unit};

/// How an eligible land combat unit receives supplies.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum ArmySupplyStatus {
    /// An owned city can deliver directly.
    City,
    /// An owned road connected to a city can deliver.
    Road,
    /// Removing visible hostile blockades alone would restore delivery.
    Cut,
    /// A nearby city has no usable road for dispatch.
    NoRoad,
    /// No usable delivery point is within reach.
    OutOfRange,
}

/// Current delivery point and potential recovery while fortified.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct ArmySupply {
    /// How supply reaches the unit, or why it does not.
    pub status: ArmySupplyStatus,
    /// City center or road delivery hex, absent when unsupplied.
    pub source: Option<HexCoord>,
    /// Hex distance from the delivery point, excluding any upstream road.
    pub distance: Option<u32>,
    /// Delivery radius of the current source, absent when unsupplied.
    pub range: Option<u32>,
    /// Health restored at the owner's reset, capped by the unit's maximum.
    pub recovery_per_turn: u32,
}

const CITY_RANGE: u32 = 2;
const ROAD_RANGE: u32 = 1;
const SUPPLIED_RECOVERY: u32 = 2;

impl ArmySupply {
    fn delivered(status: ArmySupplyStatus, source: HexCoord, distance: u32, range: u32) -> Self {
        Self {
            status,
            source: Some(source),
            distance: Some(distance),
            range: Some(range),
            recovery_per_turn: SUPPLIED_RECOVERY,
        }
    }

    fn unavailable(cut: bool, no_road: bool) -> Self {
        Self {
            status: if cut {
                ArmySupplyStatus::Cut
            } else if no_road {
                ArmySupplyStatus::NoRoad
            } else {
                ArmySupplyStatus::OutOfRange
            },
            source: None,
            distance: None,
            range: None,
            recovery_per_turn: 1,
        }
    }
}

type Anchors = BTreeMap<HexCoord, CityId>;

struct PlayerRoads {
    active: Anchors,
    has_blockade: bool,
    without_blockades: Option<Anchors>,
}

/// Reuse each owner's road components across all injured garrisons in a reset.
pub struct ArmySupplyResolver<'a> {
    state: &'a GameState,
    map: &'a MapDefinition,
    ruleset: &'a RulesetDefinition,
    roads: BTreeMap<PlayerId, PlayerRoads>,
}

impl<'a> ArmySupplyResolver<'a> {
    /// Creates a cache scoped to one immutable world revision.
    #[must_use]
    pub fn new(
        state: &'a GameState,
        map: &'a MapDefinition,
        ruleset: &'a RulesetDefinition,
    ) -> Self {
        Self {
            state,
            map,
            ruleset,
            roads: BTreeMap::new(),
        }
    }

    /// Whether this land combat unit has an active delivery source.
    /// No map overlay is built when checking a roster or settling a turn.
    #[must_use]
    pub fn supplied(&mut self, unit: &Unit) -> bool {
        self.delivery_status(unit) == Some(true)
    }

    /// The delivery status for a land combat unit, or none for an ineligible unit.
    /// This does not plan a route or construct the map overlay.
    #[must_use]
    pub fn delivery_status(&mut self, unit: &Unit) -> Option<bool> {
        self.for_unit(unit).map(|supply| supply.source.is_some())
    }

    pub(crate) fn for_unit(&mut self, unit: &Unit) -> Option<ArmySupply> {
        if !land_combat_unit(self.ruleset, unit) {
            return None;
        }
        Some(self.at_position(unit.owner_player_id(), unit.position()))
    }

    fn at_position(&mut self, owner: &PlayerId, position: HexCoord) -> ArmySupply {
        self.resolve(owner, position, None)
    }

    /// Reuse delivery rules with the planner's validated post-construction
    /// network. Existing blockades and combat positions stay fixed.
    pub(crate) fn supplied_after_construction(
        &mut self,
        unit: &Unit,
        network: &RoadNetwork,
        active: &Anchors,
    ) -> bool {
        self.resolve(
            unit.owner_player_id(),
            unit.position(),
            Some((network, active)),
        )
        .source
        .is_some()
    }

    fn resolve(
        &mut self,
        owner: &PlayerId,
        position: HexCoord,
        forecast: Option<(&RoadNetwork, &Anchors)>,
    ) -> ArmySupply {
        let mut cut = false;
        let mut no_road = false;
        let nearby = self
            .state
            .cities()
            .iter()
            .filter(|city| city.owner_player_id() == owner)
            .filter_map(|city| {
                let center = city.center();
                let distance = u32::try_from(position.distance_to(center)).ok()?;
                if distance > CITY_RANGE {
                    return None;
                }
                let mut blocked = false;
                let reachable =
                    distance <= 1 || self.can_cross(owner, position, center, &mut blocked);
                if !reachable && !blocked {
                    return None;
                }
                let mut dispatch_blocked = false;
                let has_road = self.can_dispatch(owner, center, &mut dispatch_blocked)
                    || forecast.is_some_and(|(roads, active)| {
                        center.neighbors().any(|hex| {
                            roads.status(hex).is_some()
                                && active.contains_key(&hex)
                                && self.state.city_at(hex).is_none()
                        })
                    });
                if has_road && reachable {
                    return Some((distance, center));
                }
                cut |= has_road || dispatch_blocked;
                no_road |= reachable;
                None
            })
            .min();
        if let Some((distance, center)) = nearby {
            return ArmySupply::delivered(ArmySupplyStatus::City, center, distance, CITY_RANGE);
        }
        self.road_supply(owner, position, cut, no_road, forecast)
    }

    fn can_dispatch(&self, owner: &PlayerId, center: HexCoord, blocked: &mut bool) -> bool {
        center.neighbors().any(|hex| {
            if !own_road(self.state, owner, hex) || foreign_territory(self.state, owner, hex) {
                return false;
            }
            if blockaded(self.state, owner, self.ruleset, hex) {
                *blocked = true;
                return false;
            }
            true
        })
    }

    fn known_land(&self, owner: &PlayerId, hex: HexCoord) -> bool {
        self.state.fog_of_war().visibility(owner, hex) != FogVisibility::Hidden
            && self.map.tile_at(hex).is_some_and(|tile| {
                matches!(
                    terrain_entry_cost(tile, UnitMovementDomain::Land),
                    MovementCost::Passable(_)
                )
            })
    }

    fn can_cross(
        &self,
        owner: &PlayerId,
        position: HexCoord,
        center: HexCoord,
        cut: &mut bool,
    ) -> bool {
        position.neighbors().any(|hex| {
            if hex.distance_to(center) != 1
                || !self.known_land(owner, hex)
                || foreign_territory(self.state, owner, hex)
            {
                return false;
            }
            if blockaded(self.state, owner, self.ruleset, hex) {
                *cut = true;
                return false;
            }
            true
        })
    }

    fn player_roads(&mut self, owner: &PlayerId) -> &mut PlayerRoads {
        self.roads.entry(owner.clone()).or_insert_with(|| {
            let (network, active) = RoadNetwork::with_anchors(self.state, owner, self.ruleset);
            PlayerRoads {
                active,
                has_blockade: network.has_blockade(),
                without_blockades: None,
            }
        })
    }

    fn road_supply(
        &mut self,
        owner: &PlayerId,
        position: HexCoord,
        city_cut: bool,
        no_road: bool,
        forecast: Option<(&RoadNetwork, &Anchors)>,
    ) -> ArmySupply {
        let state = self.state;
        let local = || {
            std::iter::once(position)
                .chain(position.neighbors())
                .filter(|&hex| {
                    own_road(state, owner, hex)
                        || forecast.is_some_and(|(roads, _)| {
                            roads.status(hex).is_some() && state.city_at(hex).is_none()
                        })
                })
        };
        if local().next().is_none() {
            return ArmySupply::unavailable(city_cut, no_road);
        }

        let ruleset = self.ruleset;
        // Anchors also cover single-city spurs, unlike the intercity gold bonus.
        let delivery = |anchors: &Anchors| {
            local()
                .filter(|hex| anchors.contains_key(hex))
                .map(|hex| (u32::from(hex != position), hex))
                .min()
        };
        let active =
            forecast.map_or_else(|| &self.player_roads(owner).active, |(_, active)| active);
        if let Some((distance, source)) = delivery(active) {
            return ArmySupply::delivered(ArmySupplyStatus::Road, source, distance, ROAD_RANGE);
        }
        if forecast.is_some() {
            return ArmySupply::unavailable(city_cut, no_road);
        }
        let roads = self.player_roads(owner);
        let cut = city_cut
            || (roads.has_blockade
                && delivery(roads.without_blockades.get_or_insert_with(|| {
                    RoadNetwork::anchors_without_blockades(state, owner, ruleset)
                }))
                .is_some());
        ArmySupply::unavailable(cut, no_road)
    }
}

fn own_road(state: &GameState, owner: &PlayerId, hex: HexCoord) -> bool {
    state
        .transport_network()
        .at(hex)
        .is_some_and(|road| road.is_operational() && road.built_by_player_id() == owner)
        // The network treats the owner's city center as a junction, even if a
        // road predates the city. It still needs a separate road for dispatch.
        && state.city_at(hex).is_none_or(|city| city.owner_player_id() != owner)
}

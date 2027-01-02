//! Plan intercity corridors and supply bypasses without changing canonical state.

mod bypass;
pub use bypass::{BypassReview, BypassReviewReason};
mod search;
#[cfg(test)]
mod tests;

use std::collections::{BTreeMap, BTreeSet};

use aonw_domain::{
    CityId, DiplomaticRelationStatus, FogOfWarState, FogVisibility, GameState, HexCoord, Unit,
    UnitKind, UnitMovementDomain, UnitPosture, WorkerJob,
};

use crate::movement::{MovementCost, terrain_entry_cost};
use crate::road_network::{RoadNetwork, foreign_territory};
use crate::{EngineContext, ROAD_GOLD_PER_CITY, ROAD_SUPPLY_PER_CITY};

/// One safe road corridor available to the worker in this revision.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct RoadPlan {
    /// Owned destination city, or the supplying city component for a bypass.
    pub destination: CityId,
    /// Last construction site of a bypass. Ordinary corridors leave this empty.
    pub bypass: Option<HexCoord>,
    /// Cut units that would receive supplies again at their current positions.
    pub restored_units: u32,
    /// Worker position through the last approach, excluding the destination center.
    pub path: Box<[HexCoord]>,
    /// Missing road segments in construction order.
    pub build_hexes: Box<[HexCoord]>,
    /// Expected turn advances until the last segment opens.
    pub turns: u32,
    /// Additional gold income per settlement with current territory and blockades.
    pub gold: i64,
    /// Additional unit supply capacity before the map limit.
    pub supply: i64,
}

#[derive(Clone, Copy, Eq, PartialEq)]
enum Request {
    Options,
    Intercity,
    Bypass,
}

pub(super) struct RoadOptions {
    pub(super) review: Option<BypassReview>,
    pub(super) plans: Vec<RoadPlan>,
}

pub(super) fn options(state: &GameState, context: EngineContext<'_>, unit: &Unit) -> RoadOptions {
    bypass::review(state, context, unit).unwrap_or_else(|| RoadOptions {
        review: None,
        plans: plan(state, context, unit, Request::Options),
    })
}

pub(super) fn bypass_plans(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
) -> Vec<RoadPlan> {
    bypass::review(state, context, unit).map_or_else(
        || plan(state, context, unit, Request::Bypass),
        |options| options.plans,
    )
}

pub(super) fn road_plans(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
) -> Vec<RoadPlan> {
    plan(state, context, unit, Request::Intercity)
}

// Options share the network, reservations and tile cache across both searches.
// Execution only recomputes the requested kind of order.
fn plan(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    request: Request,
) -> Vec<RoadPlan> {
    let owner = unit.owner_player_id();
    if unit.kind() != UnitKind::Worker
        || owner != context.actor_player_id()
        || !context.can_act()
        || !unit.movement_units().is_positive()
        || unit.activity().blocks_manual_movement()
        || unit.queued_path().is_some()
        || unit.posture() != UnitPosture::Active
        || state.fog_of_war().visibility(owner, unit.position()) != FogVisibility::Visible
    {
        return Vec::new();
    }
    let intercity = request != Request::Bypass
        && state
            .cities()
            .iter()
            .filter(|city| city.owner_player_id() == owner)
            .nth(1)
            .is_some();
    let bypass = request != Request::Intercity
        && unit.merchant_trade_route().is_none()
        && state.interaction().turn_skip_restore(unit.id()).is_none()
        && !state.transport_network().segments().is_empty();
    if !intercity && !bypass {
        return Vec::new();
    }
    let (network, anchors) = RoadNetwork::with_anchors(state, owner, context.ruleset());
    let mut destinations = Vec::new();
    if intercity && let Some(origin) = origin_anchor(&anchors, state, unit.position()) {
        destinations.extend(state.cities().iter().filter(|city| {
            city.owner_player_id() == owner && anchors.get(&city.center()) != Some(origin)
        }));
        destinations
            .sort_unstable_by_key(|city| (unit.position().distance_to(city.center()), city.id()));
    }
    let bypass = bypass && network.has_blockade() && !anchors.is_empty();
    if destinations.is_empty() && !bypass {
        return Vec::new();
    }
    let mut board = Board::new(state, context, unit, network, anchors);
    let mut plans = if destinations.is_empty() {
        Vec::new()
    } else {
        search::find_plans(&mut board, &destinations)
    };
    if bypass {
        plans.extend(bypass::plans(&mut board));
    }
    plans
}

// Keep two workers from claiming the same missing segments. A completed
// road in another worker's itinerary can still carry traffic.
fn reservations(state: &GameState, unit: &Unit) -> BTreeSet<HexCoord> {
    let owner = unit.owner_player_id();
    let mut reserved = super::planner_support::reserved_coordinates(state, unit);
    for other in state.units() {
        if other.id() != unit.id()
            && other.owner_player_id() == owner
            && let Some(WorkerJob::RoadPlan { path, .. }) = other.activity().worker_job()
        {
            reserved.extend(path.iter().copied().filter(|&hex| {
                !state
                    .transport_network()
                    .at(hex)
                    .is_some_and(|road| road.built_by_player_id() == owner && road.is_operational())
            }));
        }
    }
    reserved
}

// A new segment can itself be the only gap between two city approaches.
// Prefer an adjacent city as the origin over a more distant road terminal.
fn origin_anchor<'a>(
    anchors: &'a BTreeMap<HexCoord, CityId>,
    state: &GameState,
    start: HexCoord,
) -> Option<&'a CityId> {
    anchors.get(&start).or_else(|| {
        start
            .neighbors()
            .filter_map(|hex| {
                anchors
                    .get(&hex)
                    .map(|id| (state.city_at(hex).is_none(), id))
            })
            .min()
            .map(|(_, id)| id)
    })
}

struct Board<'a> {
    state: &'a GameState,
    context: EngineContext<'a>,
    unit: &'a Unit,
    inspected: BTreeMap<HexCoord, Option<Tile>>,
    threats: Vec<(HexCoord, u32)>,
    reserved: BTreeSet<HexCoord>,
    network: RoadNetwork,
    anchors: BTreeMap<HexCoord, CityId>,
}

#[derive(Clone, Copy)]
enum Tile {
    Built,
    Build(u32),
}

impl<'a> Board<'a> {
    fn new(
        state: &'a GameState,
        context: EngineContext<'a>,
        unit: &'a Unit,
        network: RoadNetwork,
        anchors: BTreeMap<HexCoord, CityId>,
    ) -> Self {
        Self {
            inspected: BTreeMap::new(),
            state,
            context: context.with_world(state),
            unit,
            threats: threats(state, context, unit, state.fog_of_war()).collect(),
            reserved: reservations(state, unit),
            network,
            anchors,
        }
    }

    // All destinations share one eligibility check per coordinate, including
    // blocked tiles reached from several neighboring positions.
    fn tile(&mut self, hex: HexCoord) -> Option<Tile> {
        if let Some(tile) = self.inspected.get(&hex) {
            return *tile;
        }
        let tile = self.inspect(hex);
        self.inspected.insert(hex, tile);
        tile
    }

    fn inspect(&self, hex: HexCoord) -> Option<Tile> {
        let owner = self.unit.owner_player_id();
        let tile = self.context.map().tile_at(hex)?;
        let visibility = self.state.fog_of_war().visibility(owner, hex);
        if visibility == FogVisibility::Hidden
            || self.reserved.contains(&hex)
            || foreign_territory(self.state, owner, hex)
            || self
                .threats
                .iter()
                .any(|&(enemy, range)| enemy.distance_to(hex) <= u64::from(range))
            || self.state.units_at(hex).any(|other| {
                other.id() != self.unit.id() && self.context.observes_occupancy(self.unit, other)
            })
        {
            return None;
        }
        let MovementCost::Passable(cost) = terrain_entry_cost(tile, UnitMovementDomain::Land)
        else {
            return None;
        };
        if let Some(city) = self.state.city_at(hex) {
            return (city.owner_player_id() == owner && hex == self.unit.position())
                .then_some(Tile::Built);
        }
        // Opponents' roads are disclosed only under current vision. Recheck
        // the next step when moving, never infer infrastructure through fog.
        if let Some(road) = self.state.transport_network().at(hex)
            && (road.built_by_player_id() == owner || visibility == FogVisibility::Visible)
        {
            return (road.built_by_player_id() == owner && road.is_operational())
                .then_some(Tile::Built);
        }
        Some(Tile::Build(cost.get()))
    }

    fn plan(&mut self, destination: &CityId, path: Vec<HexCoord>, turns: u32) -> Option<RoadPlan> {
        let build_hexes = path
            .iter()
            .copied()
            .filter(|&hex| matches!(self.tile(hex), Some(Tile::Build(_))))
            .collect::<Box<[_]>>();
        // Every newly joined single-city component earns one bonus. A path
        // can touch more than two such components or the same component twice.
        let newly_connected = build_hexes
            .iter()
            .flat_map(|hex| hex.neighbors())
            .filter_map(|hex| self.anchors.get(&hex))
            .filter(|id| !self.network.connected(id))
            .collect::<BTreeSet<_>>();
        let count = i64::try_from(newly_connected.len()).ok()?;
        Some(RoadPlan {
            destination: destination.clone(),
            bypass: None,
            restored_units: 0,
            path: path.into_boxed_slice(),
            build_hexes,
            turns,
            gold: count.checked_mul(ROAD_GOLD_PER_CITY)?,
            supply: count.checked_mul(ROAD_SUPPLY_PER_CITY)?,
        })
    }
}

/// A hostile unit can regain movement before the next construction step.
/// Use only its visible position and public kind, never its private orders.
pub(crate) fn threatened(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    path: &[HexCoord],
) -> bool {
    threatened_after_move(state, context, unit, path, state.fog_of_war())
}

pub(super) fn threatened_after_move(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    path: &[HexCoord],
    fog: &FogOfWarState,
) -> bool {
    threats(state, context, unit, fog).any(|(enemy, range)| {
        path.iter()
            .any(|&hex| enemy.distance_to(hex) <= u64::from(range))
    })
}

pub(super) fn threats<'a>(
    state: &'a GameState,
    context: EngineContext<'a>,
    unit: &'a Unit,
    fog: &'a FogOfWarState,
) -> impl Iterator<Item = (HexCoord, u32)> + 'a {
    let owner = unit.owner_player_id();
    state.units().iter().filter_map(move |enemy| {
        if enemy.owner_player_id() == owner
            || fog.visibility(owner, enemy.position()) != FogVisibility::Visible
            || state
                .diplomacy()
                .relation_between(owner, enemy.owner_player_id())?
                .status()
                != DiplomaticRelationStatus::War
        {
            return None;
        }
        let combat = context.ruleset().unit(enemy.kind())?.combat();
        (combat.attack() > 0 && combat.range() > 0).then_some((enemy.position(), combat.range()))
    })
}

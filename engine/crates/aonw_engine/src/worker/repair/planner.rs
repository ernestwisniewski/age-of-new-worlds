//! Search both infrastructure layers once. Road and field shortlists are independent.
use std::cmp::Reverse;
use std::collections::{BTreeMap, BTreeSet, VecDeque};

use aonw_domain::{FogVisibility, GameState, HexCoord, Unit, UnitKind};

use super::traversable;
use crate::unit_action::has_cancelable_order;
use crate::{EconomyQueryError, EngineContext, ImprovementImpact, RoadImpact};

const MAX_TILES: usize = 8192;
const MAX_ROAD_CANDIDATES: usize = 32;

/// A revision-bound repair option, including the benefit at current positions.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct RoadRepairPlan {
    /// Worker position through the owned damaged road, including both ends.
    pub path: Box<[HexCoord]>,
    /// Advances until settlement, or zero for an immediate on-site repair.
    pub turns: u32,
    /// Cities regaining a connection bonus.
    pub cities: u32,
    /// Land combat units regaining supply.
    pub units: u32,
}

/// A visible repair and the nominal benefits of bringing the site back online.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ImprovementRepairPlan {
    /// Worker position through the owned pillaged site, including both ends.
    pub path: Box<[HexCoord]>,
    /// Advances until settlement, or zero for immediate restoration.
    pub turns: u32,
    /// Tile yields and any extraction known to the owner.
    pub impact: ImprovementImpact,
    /// The restored extractor addresses a production shortage or projected fuel gap.
    pub shortage: bool,
}

// Keep only endpoints during the search. Reconstruct paths for shortlisted sites,
// even if thousands of improvements are visible on the same turn.
#[derive(Clone, Debug, Eq, PartialEq)]
struct FieldCandidate {
    endpoint: HexCoord,
    turns: u32,
    impact: ImprovementImpact,
    shortage: bool,
}

impl FieldCandidate {
    fn economy(&self) -> u64 {
        let impact = self.impact;
        [impact.food, impact.production, impact.gold, impact.defense]
            .into_iter()
            .map(u64::from)
            .sum()
    }
}

#[derive(Default)]
pub(in crate::worker) struct RepairPlans {
    pub(in crate::worker) roads: Vec<RoadRepairPlan>,
    pub(in crate::worker) improvements: Vec<ImprovementRepairPlan>,
}

pub(in crate::worker) fn plans(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
) -> Result<RepairPlans, EconomyQueryError> {
    let mut offers = RepairPlans::default();
    let owner = unit.owner_player_id();
    if unit.kind() != UnitKind::Worker
        || owner != context.actor_player_id()
        || !context.can_act()
        || !unit.movement_units().is_positive()
        || unit.road_action_spent()
        || has_cancelable_order(state, unit)
        || state
            .combat()
            .intended_attacks()
            .iter()
            .any(|order| order.attacker_unit_id() == unit.id())
    {
        return Ok(offers);
    }
    let fog = state.fog_of_war();
    let (mut roads, mut fields) = targets(state, unit);
    if roads.is_empty() && fields.is_empty() {
        return Ok(offers);
    }
    let reserved = crate::worker::planner_support::reserved_coordinates(state, unit);
    roads.retain(|hex| !reserved.contains(hex));
    fields.retain(|hex| !reserved.contains(hex));
    if roads.is_empty() && fields.is_empty() {
        return Ok(offers);
    }
    let threats: Vec<_> =
        crate::worker::road_planning::threats(state, context, unit, fog).collect();
    let open = |hex: HexCoord| {
        fog.visibility(owner, hex) == FogVisibility::Visible
            && !reserved.contains(&hex)
            && !threats
                .iter()
                .any(|&(enemy, range)| enemy.distance_to(hex) <= u64::from(range))
            && !state.units_at(hex).any(|other| other.id() != unit.id())
            && traversable(state, context, unit, hex)
    };
    let mut candidates = Vec::new();
    let mut inventory = None;
    let start = unit.position();
    if !open(start) {
        return Ok(offers);
    }
    let mut queue = VecDeque::from([(start, 0_u32)]);
    let mut previous = BTreeMap::from([(start, start)]);
    while let Some((hex, turns)) = queue.pop_front() {
        if roads.remove(&hex) {
            let RoadImpact { cities, units } = RoadImpact::repair(state, context, hex);
            offers.roads.push(RoadRepairPlan {
                path: route(&previous, start, hex),
                turns,
                cities,
                units,
            });
            if offers.roads.len() == MAX_ROAD_CANDIDATES {
                roads.clear();
            }
        }
        if fields.remove(&hex)
            && let Some(impact) = ImprovementImpact::at(state, context, hex)
        {
            candidates.push(FieldCandidate {
                endpoint: hex,
                turns,
                impact,
                shortage: relieves_shortage(state, context, impact, &mut inventory)?,
            });
        }
        if roads.is_empty() && fields.is_empty() {
            break;
        }
        if turns >= 1199 {
            continue;
        }
        for next in hex.neighbors() {
            if previous.len() < MAX_TILES
                && !previous.contains_key(&next)
                && context.map().tile_at(next).is_some()
                && open(next)
            {
                previous.insert(next, hex);
                queue.push_back((next, turns + 1));
            }
        }
    }
    shortlist_roads(&mut offers.roads);
    shortlist_fields(&mut candidates);
    offers.improvements = candidates
        .into_iter()
        .map(|offer| ImprovementRepairPlan {
            path: route(&previous, start, offer.endpoint),
            turns: offer.turns,
            impact: offer.impact,
            shortage: offer.shortage,
        })
        .collect();
    Ok(offers)
}

fn targets(state: &GameState, unit: &Unit) -> (BTreeSet<HexCoord>, BTreeSet<HexCoord>) {
    let owner = unit.owner_player_id();
    let fog = state.fog_of_war();
    let roads = state
        .transport_network()
        .segments()
        .iter()
        .filter(|road| {
            road.built_by_player_id() == owner
                && !road.is_operational()
                && fog.visibility(owner, road.coordinate()) == FogVisibility::Visible
        })
        .map(aonw_domain::TransportSegment::coordinate)
        .collect();
    let fields = state
        .field_improvements()
        .iter()
        .filter(|field| {
            field.is_pillaged()
                && fog.visibility(owner, field.coordinate()) == FogVisibility::Visible
                && state.field_improvement_owner(field) == Some(owner)
        })
        .map(aonw_domain::FieldImprovement::coordinate)
        .collect();
    (roads, fields)
}

fn relieves_shortage(
    state: &GameState,
    context: EngineContext<'_>,
    impact: ImprovementImpact,
    inventory: &mut Option<crate::StrategicResourceInventory>,
) -> Result<bool, EconomyQueryError> {
    let Some(resource) = impact.resource else {
        return Ok(false);
    };
    let snapshot = match inventory {
        Some(snapshot) => snapshot,
        None => inventory.insert(crate::strategic_resource_inventory(state, context)?),
    };
    Ok(snapshot.balances.iter().any(|row| {
        row.resource == resource
            && (row.shortage || row.unit_upkeep.is_some_and(|upkeep| upkeep.shortfall > 0))
    }))
}

fn route(
    previous: &BTreeMap<HexCoord, HexCoord>,
    start: HexCoord,
    mut hex: HexCoord,
) -> Box<[HexCoord]> {
    let mut path = vec![hex];
    while hex != start {
        hex = previous[&hex];
        path.push(hex);
    }
    path.reverse();
    path.into_boxed_slice()
}

fn shortlist_roads(roads: &mut Vec<RoadRepairPlan>) {
    roads.sort_by_key(|offer| {
        (
            Reverse(offer.units),
            Reverse(offer.cities),
            offer.turns,
            offer.path.last().copied(),
        )
    });
    trim(roads, |offer| offer.turns, |offer| u64::from(offer.cities));
}

fn shortlist_fields(candidates: &mut Vec<FieldCandidate>) {
    candidates.sort_by_key(|offer| {
        (
            Reverse(offer.shortage),
            Reverse(offer.economy()),
            Reverse(offer.impact.amount_per_turn),
            offer.turns,
            offer.endpoint,
        )
    });
    trim(candidates, |offer| offer.turns, FieldCandidate::economy);
}

// Stable primary ranking resolves ties for the fastest and highest-yield repairs.
// Remove from the tail so retained indices still refer to the original ranking.
fn trim<T>(offers: &mut Vec<T>, turns: impl Fn(&T) -> u32, economy: impl Fn(&T) -> u64) {
    const LIMIT: usize = 8;
    if offers.len() <= LIMIT {
        return;
    }
    let fastest = (0..offers.len()).min_by_key(|&index| turns(&offers[index]));
    let economic = (0..offers.len()).min_by_key(|&index| Reverse(economy(&offers[index])));
    for index in (0..offers.len()).rev() {
        if offers.len() == LIMIT {
            break;
        }
        if Some(index) != fastest && Some(index) != economic {
            offers.remove(index);
        }
    }
}

#[test]
fn repair_shortlist_keeps_best_results_for_all_three_priorities() {
    let candidate = |col, units, cities, turns| RoadRepairPlan {
        path: Box::new([HexCoord::new(col, 0)]),
        units,
        cities,
        turns,
    };
    let mut offers: Vec<_> = (0..10).map(|col| candidate(col, 5, 1, 2)).collect();
    offers.push(candidate(10, 0, 3, 5));
    offers.push(candidate(11, 0, 0, 1));
    let mut expected = offers.clone();
    shortlist_roads(&mut expected);
    offers.reverse();
    shortlist_roads(&mut offers);
    assert_eq!(expected, offers);
    let sites: Vec<_> = expected.iter().map(|plan| plan.path[0]).collect();
    assert_eq!(
        sites,
        [0, 1, 2, 3, 4, 5, 10, 11].map(|col| HexCoord::new(col, 0))
    );
}

#[test]
fn improvement_repair_shortlist_keeps_best_yields_and_time_among_many_shortages() {
    let candidate = |col, shortage: bool, production, turns| FieldCandidate {
        endpoint: HexCoord::new(col, 0),
        impact: ImprovementImpact {
            kind: aonw_domain::FieldImprovementKind::OilWell,
            food: 1,
            production,
            gold: 0,
            defense: 0,
            resource: Some(aonw_domain::ResourceType::Oil),
            amount_per_turn: 1,
        },
        turns,
        shortage,
    };
    let mut offers: Vec<_> = (0..10).map(|col| candidate(col, true, 1, 2)).collect();
    offers.push(candidate(10, false, 3, 5));
    offers.push(candidate(11, false, 0, 1));
    let mut expected = offers.clone();
    shortlist_fields(&mut expected);
    offers.reverse();
    shortlist_fields(&mut offers);
    assert_eq!(expected, offers);
    let sites: Vec<_> = expected.iter().map(|plan| plan.endpoint).collect();
    assert_eq!(
        sites,
        [0, 1, 2, 3, 4, 5, 10, 11].map(|col| HexCoord::new(col, 0))
    );
}

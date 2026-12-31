use std::cmp::Reverse;
use std::collections::{BTreeMap, BTreeSet, BinaryHeap, VecDeque};

use aonw_domain::{City, FogVisibility, HexCoord};

use super::{Board, RoadPlan, Tile};
use crate::movement::maximum_movement_units;

// Bound a worker-options query independently of the size of user maps.
const MAX_DESTINATIONS: usize = 32;
const MAX_TILES: usize = 8192;
const MAX_PATH: usize = 1200;

// The worker stops at the last missing segment. Walk backwards from a city
// over existing approaches to find the possible last construction sites.
// The suffix still appears in the preview but costs no worker turns.
struct Destination<'a> {
    city: &'a City,
    toward_city: BTreeMap<HexCoord, HexCoord>,
}

impl<'a> Destination<'a> {
    fn new(board: &mut Board<'_>, city: &'a City) -> Self {
        let mut toward_city = BTreeMap::new();
        let mut queue = VecDeque::from([city.center()]);
        while let Some(next) = queue.pop_front() {
            if toward_city.len() >= MAX_TILES {
                break;
            }
            for hex in next.neighbors() {
                if hex == city.center() || toward_city.contains_key(&hex) {
                    continue;
                }
                let Some(tile) = board.tile(hex) else {
                    continue;
                };
                toward_city.insert(hex, next);
                if matches!(tile, Tile::Built) && hex != board.unit.position() {
                    queue.push_back(hex);
                }
            }
        }
        Self { city, toward_city }
    }

    fn path(&self, visits: &Visits, last: HexCoord) -> Option<Vec<HexCoord>> {
        let mut next = *self.toward_city.get(&last)?;
        let mut path = prefix(visits, last);
        while next != self.city.center() {
            if path.len() == MAX_PATH {
                return None;
            }
            path.push(next);
            next = self.toward_city[&next];
        }
        Some(path)
    }
}

/// Prefer earlier completion, then less construction and fewer steps.
#[derive(Clone, Copy, Eq, Ord, PartialEq, PartialOrd)]
struct Cost {
    turns: u32,
    builds: u32,
    length: usize,
}

type Visits = BTreeMap<HexCoord, (Cost, Option<HexCoord>)>;

impl Cost {
    fn start(board: &Board<'_>, tile: Tile, duration: u32) -> Self {
        let builds = u32::from(matches!(tile, Tile::Build(_)));
        // A replacement keeps the worker on this leg until it settles. A
        // travel-only leg on an existing road still costs its pending reset.
        let turns = board
            .unit
            .activity()
            .worker_job()
            .map_or(builds * duration, aonw_domain::WorkerJob::remaining_turns);
        Self {
            turns,
            builds,
            length: 1,
        }
    }

    // The automatic order advances at most one hex at a time. If entry
    // consumes all movement the worker waits one reset before starting work.
    fn advance(self, tile: Tile, duration: u32, available: u32) -> Self {
        let (turns, builds) = match tile {
            Tile::Built => (1, 0),
            Tile::Build(entry) => (duration + u32::from(entry >= available), 1),
        };
        Self {
            turns: self.turns.saturating_add(turns),
            builds: self.builds + builds,
            length: self.length + 1,
        }
    }
}

pub(super) fn find_plans(board: &mut Board<'_>, cities: &[&City]) -> Vec<RoadPlan> {
    let start = board.unit.position();
    let Some(origin) = board.tile(start) else {
        return Vec::new();
    };
    let mut goals = cities
        .iter()
        .take(MAX_DESTINATIONS)
        .map(|city| Destination::new(board, city))
        .filter(|goal| !goal.toward_city.is_empty())
        .collect::<Vec<_>>();
    if goals.is_empty() {
        return Vec::new();
    }
    let mut plans = Vec::new();
    visit_sites(board, origin, false, |board, visits, hex, turns| {
        goals.retain(|goal| {
            let Some(path) = goal.path(visits, hex) else {
                return true;
            };
            if let Some(plan) = board.plan(goal.city.id(), path, turns) {
                plans.push(plan);
            }
            false
        });
        !goals.is_empty()
    });
    plans.sort_unstable_by(|a, b| {
        (a.turns, a.build_hexes.len(), &a.destination).cmp(&(
            b.turns,
            b.build_hexes.len(),
            &b.destination,
        ))
    });
    plans
}

fn prefix(visits: &Visits, last: HexCoord) -> Vec<HexCoord> {
    let mut path = vec![last];
    let mut previous = last;
    while let Some(parent) = visits[&previous].1 {
        path.push(parent);
        previous = parent;
    }
    path.reverse();
    path
}

/// Limit the number of supply forecasts as well as the size of the search.
pub(super) fn bypass_sites(
    board: &mut Board<'_>,
    mut goals: BTreeSet<HexCoord>,
) -> Vec<(Vec<HexCoord>, u32)> {
    let mut sites = Vec::new();
    // Discard impossible endpoints early for small disruptions. On large
    // maps inspect them lazily inside the bounded worker search instead.
    if goals.len() <= MAX_TILES {
        goals.retain(|&hex| {
            board
                .state
                .fog_of_war()
                .visibility(board.unit.owner_player_id(), hex)
                == FogVisibility::Visible
                && matches!(board.tile(hex), Some(Tile::Build(_)))
        });
    }
    if !goals.is_empty()
        && let Some(origin) = board.tile(board.unit.position())
    {
        visit_sites(board, origin, true, |_, visits, hex, turns| {
            if goals.remove(&hex) {
                sites.push((prefix(visits, hex), turns));
            }
            !goals.is_empty() && sites.len() < MAX_DESTINATIONS
        });
    }
    sites
}

fn visit_sites(
    board: &mut Board<'_>,
    origin: Tile,
    visible_only: bool,
    mut visit: impl FnMut(&mut Board<'_>, &Visits, HexCoord, u32) -> bool,
) {
    let start = board.unit.position();
    let (duration, maximum) = pace(board);
    let initial = Cost::start(board, origin, duration);
    let mut visits = BTreeMap::from([(start, (initial, None))]);
    let mut queue = BinaryHeap::from([Reverse((initial, start))]);
    while let Some(Reverse((cost, hex))) = queue.pop() {
        if visits[&hex].0 != cost {
            continue;
        }
        if matches!(board.tile(hex), Some(Tile::Build(_)))
            && !visit(board, &visits, hex, cost.turns)
        {
            break;
        }
        if visits.len() >= MAX_TILES {
            break;
        }
        if cost.length == MAX_PATH {
            continue;
        }
        let available = if hex == start
            && matches!(origin, Tile::Built)
            && board.unit.activity().worker_job().is_none()
        {
            board.unit.movement_units().get()
        } else {
            maximum
        };
        for next in hex.neighbors() {
            if visible_only
                && board
                    .state
                    .fog_of_war()
                    .visibility(board.unit.owner_player_id(), next)
                    != FogVisibility::Visible
            {
                continue;
            }
            let Some(tile) = board.tile(next) else {
                continue;
            };
            let candidate = cost.advance(tile, duration, available);
            if visits
                .get(&next)
                .is_some_and(|(best, _)| *best <= candidate)
            {
                continue;
            }
            visits.insert(next, (candidate, Some(hex)));
            queue.push(Reverse((candidate, next)));
        }
    }
}

fn pace(board: &Board<'_>) -> (u32, u32) {
    let rules = board.state.match_lifecycle().identity().match_rules();
    let duration = board
        .context
        .ruleset()
        .worker()
        .road_build_turns(rules.game_length().pace_profile());
    let maximum = maximum_movement_units(
        board.context.ruleset(),
        board.unit.kind(),
        board.unit.carried_artifact_id().is_some(),
    )
    .get();
    (duration, maximum)
}

// Use the same entry and reset costs as the planner, through the last
// missing segment only. For an obstructed route this is the nominal duration
// if that obstruction clears, never a probe for an unseen enemy or road.
pub(super) fn remaining(board: &mut Board<'_>, path: &[HexCoord]) -> (u32, u32) {
    let (duration, maximum) = pace(board);
    let known_tile = |board: &mut Board<'_>, hex| {
        if board.network.status(hex).is_some() {
            return Tile::Built;
        }
        if board.context.visibility_at(hex) != FogVisibility::Visible {
            return Tile::Build(0);
        }
        board.tile(hex).unwrap_or(Tile::Build(0))
    };
    let origin = known_tile(board, board.unit.position());
    let mut cost = Cost::start(board, origin, duration);
    let mut finish = cost.turns;
    for &hex in path.iter().skip(1) {
        let tile = known_tile(board, hex);
        cost = cost.advance(tile, duration, maximum);
        if matches!(tile, Tile::Build(_)) {
            finish = cost.turns;
        }
    }
    (finish, cost.builds)
}

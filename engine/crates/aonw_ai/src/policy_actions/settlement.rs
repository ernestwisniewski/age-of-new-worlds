mod scouting;

use aonw_domain::{HexCoord, MovementUnits, UnitId, UnitKind, UnitPosture};
use aonw_local_runtime::{
    CityPlanningRequest, HexInspectionRequest, LocalRuntime, MoveUnitRequest, PlayerUnitView,
    PlayerViewSnapshot, ReachableRequest, ReachableTileView, RuntimeError, RuntimeQuery,
    RuntimeQueryResult,
};

use super::optional_query;
use crate::{
    PlannedCommand,
    actions::{MovedUnits, garrison, needs_destination},
    strategy::is_founder,
};

// Keep the engine's city ranking, but secure some production for the
// capital's first recruits. Only inspect terrain the player has discovered.
pub(super) fn capital_tile(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    options: &aonw_engine::CityFoundingOptions,
) -> Result<Option<HexCoord>, RuntimeError> {
    let fog = snapshot.fog();
    let mut known = options
        .ranked_available_controlled_hexes()
        .iter()
        .copied()
        .filter(|hex| !fog.enabled() || fog.discovered_hexes().binary_search(hex).is_ok())
        .peekable();
    let preferred = known.peek().copied();
    if options.selected_controlled_hexes().is_empty() {
        for coordinate in known {
            let query = RuntimeQuery::HexInspection(HexInspectionRequest {
                expected_revision: snapshot.stamp().revision.get(),
                coordinate,
            });
            if let Some(RuntimeQueryResult::HexInspection { inspection, .. }) =
                optional_query(runtime, &query)?
                && inspection.yield_value.production > 0
            {
                return Ok(Some(coordinate));
            }
        }
    }
    Ok(preferred)
}

// Rank the first ring of the second city only when we can see a
// rival settlement and the nearest one is more than three hexes away.
// An unexplored frontier keeps the usual coordinate order.
pub(super) fn open_ring(
    snapshot: &PlayerViewSnapshot,
    options: &aonw_engine::CityFoundingOptions,
) -> bool {
    let fog = snapshot.fog();
    let nearest = snapshot
        .cities()
        .iter()
        .filter(|city| city.owner_player_id() != snapshot.recipient_player_id())
        .map(|city| city.center().distance_to(options.center()))
        .min();
    options.selected_controlled_hexes().is_empty()
        && nearest.is_some_and(|distance| distance > 3)
        && (!fog.enabled()
            || options
                .available_controlled_hexes()
                .iter()
                .all(|hex| fog.discovered_hexes().binary_search(hex).is_ok()))
}

// Founding at the current position has already been considered. Ask the same
// recipient-safe planning query as the map, then move for this turn only.
pub(super) fn movement(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    moved: &MovedUnits,
    mut hold: impl FnMut(&UnitId),
) -> Result<Option<PlannedCommand>, RuntimeError> {
    let mut founders = ready_founders(snapshot, moved).peekable();
    if founders.peek().is_none() {
        return Ok(None);
    }
    let revision = snapshot.stamp().revision.get();
    let query = RuntimeQuery::CityPlanning(CityPlanningRequest {
        expected_revision: revision,
    });
    let RuntimeQueryResult::CityPlanning { planning, .. } = runtime.query(&query)? else {
        unreachable!("city planning query returns city planning")
    };
    let usable = |hex| !exposed(snapshot, hex) && !occupied(snapshot, hex);
    let fog = snapshot.fog();
    let no_site = planning.city_sites.is_empty();
    let city_count = snapshot
        .cities()
        .iter()
        .filter(|city| city.owner_player_id() == snapshot.recipient_player_id())
        .count();
    // Later settlers can use a small site with room for the first two
    // claims and one more tile to grow. Only accept it on arrival this turn.
    let minimum_space = if city_count >= 2 { 3 } else { 5 };
    let survey_third = city_count == 2 && fog.enabled();
    let no_safe_site =
        no_site || (survey_third && !planning.city_sites.iter().copied().any(usable));
    for unit in founders {
        let origin = HexCoord::new(unit.col(), unit.row());
        let mut sites = planning
            .city_sites
            .iter()
            .copied()
            .map(|hex| (hex, neighbor_count(hex, &planning.growth_tiles)))
            .filter(|&(hex, space)| space >= minimum_space && usable(hex))
            .peekable();
        let in_danger = no_safe_site && exposed(snapshot, origin);
        let sheltered = no_safe_site
            && !in_danger
            && unit.kind() == UnitKind::Settler
            && city_count > 1
            && friendly_ground(snapshot, origin);
        if sheltered {
            hold(unit.id());
        }
        let survey = sheltered && no_site && survey_third;
        let retreat = no_site && in_danger && fog.enabled() && city_count > 0;
        let contested = no_site && !in_danger && adjacent_settler(snapshot, origin);
        let small_site = scouting::small_site(&planning, city_count, unit.kind(), fog.enabled())
            .filter(|&site| usable(site));
        let mut alternatives = Vec::new();
        if small_site.is_none() && !retreat && !contested && !survey && sites.peek().is_none() {
            if no_site
                || city_count != 1
                || !fog.enabled()
                || unit.kind() != UnitKind::Settler
                || exposed(snapshot, origin)
            {
                continue;
            }
            alternatives = scouting::alternatives(snapshot, origin, &planning, usable);
            if alternatives.is_empty() {
                continue;
            }
        }
        let request = RuntimeQuery::Reachable(ReachableRequest {
            expected_revision: revision,
            unit_id: unit.id().clone(),
        });
        let Some(RuntimeQueryResult::Reachable(reachable)) = optional_query(runtime, &request)?
        else {
            continue;
        };
        let steps = safe_steps(snapshot, &reachable.tiles);
        let target = if retreat {
            escape_destination(steps, &planning.growth_tiles)
        } else if contested {
            regroup(snapshot, steps, origin, &[])
        } else if survey {
            scouting::frontier(snapshot, origin, &planning.growth_tiles, steps).or_else(|| {
                scouting::safer_ground(snapshot, origin, safe_steps(snapshot, &reachable.tiles))
            })
        } else if let Some(site) = small_site {
            scouting::toward_site(snapshot, origin, site, steps)
        } else if !alternatives.is_empty() {
            regroup(
                snapshot,
                steps.filter(|tile| !occupied(snapshot, tile.coordinate)),
                origin,
                &alternatives,
            )
        } else {
            let expansion = (city_count == 1).then_some(planning.city_sites.as_slice());
            approach(origin, sites, steps, expansion)
        };
        if let Some(target) = target {
            return Ok(Some(PlannedCommand::MoveUnit(MoveUnitRequest {
                expected_revision: revision,
                unit_id: unit.id().clone(),
                target,
            })));
        }
    }
    Ok(None)
}

fn ready_founders<'a>(
    snapshot: &'a PlayerViewSnapshot,
    moved: &'a MovedUnits,
) -> impl Iterator<Item = &'a PlayerUnitView> {
    snapshot.units().iter().filter(move |unit| {
        is_founder(unit)
            && needs_destination(unit)
            && unit.posture() == UnitPosture::Active
            && unit.movement_units() > 0
            && unit.carried_artifact_id().is_none()
            && !moved.contains(unit.id())
    })
}

fn safe_steps<'a>(
    snapshot: &'a PlayerViewSnapshot,
    tiles: &'a [ReachableTileView],
) -> impl Iterator<Item = &'a ReachableTileView> {
    let fog = snapshot.fog();
    tiles
        .iter()
        .filter(move |tile| {
            !fog.enabled() || fog.visible_hexes().binary_search(&tile.coordinate).is_ok()
        })
        .filter(move |tile| !exposed(snapshot, tile.coordinate))
}

// Spent patrols can recover movement before the founder acts again.
fn exposed(snapshot: &PlayerViewSnapshot, hex: HexCoord) -> bool {
    garrison::under_pressure(snapshot, hex)
        || snapshot
            .units()
            .iter()
            .any(|unit| unit.threatened_hexes().contains(&hex))
}

fn occupied(snapshot: &PlayerViewSnapshot, hex: HexCoord) -> bool {
    snapshot
        .units()
        .iter()
        .any(|unit| HexCoord::new(unit.col(), unit.row()) == hex)
}

fn approach<'a>(
    origin: HexCoord,
    sites: impl Iterator<Item = (HexCoord, usize)> + Clone,
    steps: impl Iterator<Item = &'a ReachableTileView>,
    expansion: Option<&[HexCoord]>,
) -> Option<HexCoord> {
    let steps = steps.collect::<Vec<_>>();
    // A disclosed site may have no safe approach this turn. Consider
    // other sites before handing the founder to generic movement.
    let (site, space) = sites
        .clone()
        .filter(|&(site, space)| {
            if space < 6 {
                return steps.iter().any(|tile| tile.coordinate == site);
            }
            steps
                .iter()
                .any(|tile| tile.coordinate.distance_to(site) < origin.distance_to(site))
        })
        .min_by_key(|&(hex, space)| (std::cmp::Reverse(space), origin.distance_to(hex), hex))?;
    let site = expansion
        .and_then(|known| cluster_edge(origin, (site, space), known, sites, &steps))
        .unwrap_or(site);
    steps
        .into_iter()
        .min_by_key(|tile| {
            (
                tile.coordinate.distance_to(site),
                tile.cost,
                tile.coordinate,
            )
        })
        .map(|tile| tile.coordinate)
}

// If at least half the ring could itself host cities, look for a
// less crowded site farther out. Break a distance tie only if both
// sites have the same room for growth and can be reached this turn.
fn cluster_edge(
    origin: HexCoord,
    (site, space): (HexCoord, usize),
    known: &[HexCoord],
    sites: impl Iterator<Item = (HexCoord, usize)>,
    steps: &[&ReachableTileView],
) -> Option<HexCoord> {
    let neighbors = neighbor_count(site, known);
    if neighbors < 3 || !steps.iter().any(|tile| tile.coordinate == site) {
        return None;
    }
    sites
        .filter(
            |&(hex, room)| match origin.distance_to(hex).cmp(&origin.distance_to(site)) {
                std::cmp::Ordering::Less => false,
                std::cmp::Ordering::Equal => {
                    room == space && steps.iter().any(|tile| tile.coordinate == hex)
                }
                std::cmp::Ordering::Greater => steps
                    .iter()
                    .any(|tile| tile.coordinate.distance_to(hex) <= 1),
            },
        )
        .map(|(hex, space)| {
            (
                neighbor_count(hex, known),
                std::cmp::Reverse(space),
                origin.distance_to(hex),
                hex,
            )
        })
        .filter(|&(count, ..)| count < neighbors)
        .min()
        .map(|(_, _, _, hex)| hex)
}

// Keep distance on friendly ground. With other sites in view, only
// divert if the new position puts more of them within two hexes.
fn regroup<'a>(
    snapshot: &PlayerViewSnapshot,
    steps: impl Iterator<Item = &'a ReachableTileView>,
    origin: HexCoord,
    alternatives: &[HexCoord],
) -> Option<HexCoord> {
    let current = scouting::coverage(origin, alternatives);
    steps
        .filter(|tile| {
            friendly_ground(snapshot, tile.coordinate) && clear_of_rivals(snapshot, tile.coordinate)
        })
        .map(|tile| (scouting::coverage(tile.coordinate, alternatives), tile))
        .filter(|&(count, _)| alternatives.is_empty() || count > current)
        .min_by_key(|&(count, tile)| (std::cmp::Reverse(count), tile.cost, tile.coordinate))
        .map(|(_, tile)| tile.coordinate)
}

fn clear_of_rivals(snapshot: &PlayerViewSnapshot, at: HexCoord) -> bool {
    !snapshot.units().iter().any(|other| {
        other.owner_player_id() != snapshot.recipient_player_id()
            && at.distance_to(HexCoord::new(other.col(), other.row())) <= 1
    })
}

fn friendly_ground(snapshot: &PlayerViewSnapshot, at: HexCoord) -> bool {
    snapshot.cities().iter().any(|city| {
        city.owner_player_id() == snapshot.recipient_player_id()
            && (at == city.center() || city.visible_controlled_hexes().contains(&at))
    })
}

fn adjacent_settler(snapshot: &PlayerViewSnapshot, origin: HexCoord) -> bool {
    snapshot.units().iter().any(|other| {
        other.owner_player_id() != snapshot.recipient_player_id()
            && is_founder(other)
            && other.movement_units() > 0
            && origin.distance_to(HexCoord::new(other.col(), other.row())) == 1
    })
}

fn neighbor_count(hex: HexCoord, tiles: &[HexCoord]) -> usize {
    hex.neighbors()
        .filter(|neighbor| tiles.binary_search(neighbor).is_ok())
        .count()
}

// The origin is exposed and has already been excluded. Leave a one-point
// escape to ordinary movement. For a costlier retreat, favor unclaimed
// ground with room to explore, even if the tile cannot support a city.
fn escape_destination<'a>(
    steps: impl Iterator<Item = &'a ReachableTileView>,
    growth_tiles: &[HexCoord],
) -> Option<HexCoord> {
    let mut best = None;
    for tile in steps {
        if tile.cost.get() <= MovementUnits::PER_POINT {
            return None;
        }
        let hex = tile.coordinate;
        if growth_tiles.binary_search(&hex).is_ok() {
            let rank = (
                std::cmp::Reverse(neighbor_count(hex, growth_tiles)),
                tile.cost,
                hex,
            );
            if best.is_none_or(|current| rank < current) {
                best = Some(rank);
            }
        }
    }
    best.map(|(_, _, hex)| hex)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn step(col: i32, points: u32) -> ReachableTileView {
        ReachableTileView {
            coordinate: HexCoord::new(col, 1),
            cost: MovementUnits::new(points * MovementUnits::PER_POINT),
            exhausts_movement: false,
        }
    }

    #[test]
    fn only_the_first_expansion_can_turn_toward_a_less_crowded_edge() {
        let origin = HexCoord::new(0, 1);
        let middle = step(1, 1);
        let closer = step(2, 2);
        let outer = HexCoord::new(3, 1);
        let known = [
            HexCoord::new(1, 0),
            middle.coordinate,
            HexCoord::new(1, 2),
            closer.coordinate,
            outer,
        ];
        let sites = [(middle.coordinate, 6), (outer, 5)];
        let moves = [middle, closer];
        let choose = |known: Option<&[HexCoord]>, steps: &[ReachableTileView]| {
            approach(origin, sites.into_iter(), steps.iter(), known)
        };
        assert_eq!(choose(Some(&known), &moves), Some(moves[1].coordinate));
        assert_eq!(choose(None, &moves), Some(moves[0].coordinate));
        // The only safe step still leaves two hexes to the edge.
        assert_eq!(choose(Some(&known), &moves[..1]), Some(moves[0].coordinate));
        // The edge is still nearby, but the original site is no longer crowded.
        assert_eq!(choose(Some(&known[1..]), &moves), Some(moves[0].coordinate));
    }

    #[test]
    fn equally_distant_edges_require_arrival_and_the_same_room_to_grow() {
        let origin = HexCoord::new(2, 1);
        let middle = step(1, 1);
        let edge = ReachableTileView {
            coordinate: HexCoord::new(2, 2),
            ..step(0, 1)
        };
        let mut known = middle.coordinate.neighbors().collect::<Vec<_>>();
        known.retain(|&hex| hex != origin);
        known.push(middle.coordinate);
        known.sort_unstable();
        let moves = [middle, edge];
        let choose = |room, steps: &[ReachableTileView]| {
            let sites = [(moves[0].coordinate, 6), (moves[1].coordinate, room)];
            approach(origin, sites.into_iter(), steps.iter(), Some(&known))
        };
        assert_eq!(choose(6, &moves), Some(moves[1].coordinate));
        assert_eq!(choose(5, &moves), Some(moves[0].coordinate));
        assert_eq!(choose(6, &moves[..1]), Some(moves[0].coordinate));
    }

    #[test]
    fn small_sites_require_arrival_this_turn_and_yield_to_more_space() {
        let origin = HexCoord::new(0, 1);
        let moves = [step(1, 1), step(2, 2)];
        let small = (moves[0].coordinate, 3);
        let large = (HexCoord::new(3, 1), 6);
        assert_eq!(
            approach(origin, [small, large].into_iter(), moves.iter(), None),
            Some(moves[1].coordinate)
        );
        let distant = (large.0, 4);
        assert_eq!(
            approach(origin, [distant].into_iter(), moves.iter(), None),
            None
        );
        assert_eq!(
            approach(origin, [distant, small].into_iter(), moves.iter(), None),
            Some(moves[0].coordinate)
        );
    }

    #[test]
    fn a_costly_retreat_prefers_space_but_never_uses_claimed_land() {
        let open = step(3, 3);
        let edge = step(0, 2);
        let claimed = step(2, 2);
        let mut growth = vec![open.coordinate, edge.coordinate];
        growth.extend(
            open.coordinate
                .neighbors()
                .filter(|&hex| hex != claimed.coordinate),
        );
        growth.sort_unstable();
        assert_eq!(
            escape_destination([edge, claimed, open].iter(), &growth),
            Some(open.coordinate)
        );
        assert_eq!(escape_destination([claimed].iter(), &growth), None);
        // Finding a one-point exit at the end must also leave the usual route intact.
        assert_eq!(
            escape_destination([open, edge, step(1, 1)].iter(), &growth),
            None
        );
    }
}

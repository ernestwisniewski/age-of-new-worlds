use aonw_domain::{HexCoord, MovementUnits, UnitId, UnitKind, UnitPosture};
use aonw_local_runtime::{
    CityPlanningRequest, HexInspectionRequest, LocalRuntime, MoveUnitRequest, PlayerViewSnapshot,
    ReachableRequest, ReachableTileView, RuntimeError, RuntimeQuery, RuntimeQueryResult,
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

// Founding at the current position has already been considered. Ask the same
// recipient-safe planning query as the map, then move for this turn only.
pub(super) fn movement(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    moved: &MovedUnits,
    mut hold: impl FnMut(&UnitId),
) -> Result<Option<PlannedCommand>, RuntimeError> {
    let mut founders = snapshot
        .units()
        .iter()
        .filter(|unit| {
            is_founder(unit)
                && needs_destination(unit)
                && unit.posture() == UnitPosture::Active
                && unit.movement_units() > 0
                && unit.carried_artifact_id().is_none()
                && !moved.contains(unit.id())
        })
        .peekable();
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
    // Spent patrols can recover movement before the founder acts again.
    let exposed = |hex| {
        garrison::under_pressure(snapshot, hex)
            || snapshot
                .units()
                .iter()
                .any(|unit| unit.threatened_hexes().contains(&hex))
    };
    let usable = |hex| {
        !exposed(hex)
            && !snapshot
                .units()
                .iter()
                .any(|unit| HexCoord::new(unit.col(), unit.row()) == hex)
    };
    // Aim for a full first ring on longer trips. A settler that could
    // arrive now can accept one missing neighbor instead of wandering.
    let fog = snapshot.fog();
    let no_site = planning.city_sites.is_empty();
    let city_count = snapshot
        .cities()
        .iter()
        .filter(|city| city.owner_player_id() == snapshot.recipient_player_id())
        .count();
    for unit in founders {
        let origin = HexCoord::new(unit.col(), unit.row());
        let mut sites = planning
            .city_sites
            .iter()
            .copied()
            .map(|hex| (hex, growth_space(hex, &planning.growth_tiles)))
            .filter(|&(hex, space)| space >= 5 && usable(hex))
            .peekable();
        let in_danger = no_site && exposed(origin);
        // The first expansion can depend on the settler discovering a site.
        // Later recruits need not leave safe territory to chase opponents.
        if no_site
            && !in_danger
            && unit.kind() == UnitKind::Settler
            && city_count > 1
            && friendly_ground(snapshot, origin)
        {
            hold(unit.id());
        }
        let retreat = in_danger && fog.enabled() && city_count > 0;
        let contested = no_site && !in_danger && adjacent_settler(snapshot, origin);
        if !retreat && !contested && sites.peek().is_none() {
            continue;
        }
        let request = RuntimeQuery::Reachable(ReachableRequest {
            expected_revision: revision,
            unit_id: unit.id().clone(),
        });
        let Some(RuntimeQueryResult::Reachable(reachable)) = optional_query(runtime, &request)?
        else {
            continue;
        };
        let steps = reachable
            .tiles
            .iter()
            .filter(|tile| {
                !fog.enabled() || fog.visible_hexes().binary_search(&tile.coordinate).is_ok()
            })
            .filter(|tile| !exposed(tile.coordinate));
        let target = if retreat {
            escape_destination(steps, &planning.growth_tiles)
        } else if contested {
            regroup(snapshot, steps)
        } else {
            approach(origin, sites, steps)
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

fn approach<'a>(
    origin: HexCoord,
    sites: impl Iterator<Item = (HexCoord, usize)>,
    steps: impl Iterator<Item = &'a ReachableTileView>,
) -> Option<HexCoord> {
    let steps = steps.collect::<Vec<_>>();
    // A disclosed site may have no safe approach this turn. Consider
    // other sites before handing the founder to generic movement.
    let (site, _) = sites
        .filter(|&(site, space)| {
            if space == 5 {
                return steps.iter().any(|tile| tile.coordinate == site);
            }
            steps
                .iter()
                .any(|tile| tile.coordinate.distance_to(site) < origin.distance_to(site))
        })
        .min_by_key(|&(hex, space)| (std::cmp::Reverse(space), origin.distance_to(hex), hex))?;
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

// With no known site, give a neighboring settler with movement left
// some distance on friendly ground. The capital guard keeps its post.
fn regroup<'a>(
    snapshot: &PlayerViewSnapshot,
    steps: impl Iterator<Item = &'a ReachableTileView>,
) -> Option<HexCoord> {
    let actor = snapshot.recipient_player_id();
    steps
        .filter(|tile| {
            let at = tile.coordinate;
            friendly_ground(snapshot, at)
                && !snapshot.units().iter().any(|other| {
                    other.owner_player_id() != actor
                        && at.distance_to(HexCoord::new(other.col(), other.row())) <= 1
                })
        })
        .min_by_key(|tile| (tile.cost, tile.coordinate))
        .map(|tile| tile.coordinate)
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

fn growth_space(hex: HexCoord, growth_tiles: &[HexCoord]) -> usize {
    hex.neighbors()
        .filter(|neighbor| growth_tiles.binary_search(neighbor).is_ok())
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
                std::cmp::Reverse(growth_space(hex, growth_tiles)),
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

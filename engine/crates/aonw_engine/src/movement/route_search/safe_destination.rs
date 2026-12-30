//! Pick the first destination whose normal movement order takes a safe route.

use aonw_domain::{GameState, HexCoord, MovementStep, MovementUnits, Unit};

use super::{expand_current, pop_current, prepare_route_search, reconstruct_route};
use crate::EngineContext;
use crate::movement::{query::validate_unit, reachable::movement_available_for_query};

pub(crate) fn find_safe_destination(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    targets: &[HexCoord],
    safe: impl Fn(HexCoord) -> bool,
) -> Option<Vec<MovementStep>> {
    validate_unit(state, context, unit.id()).ok()?;
    let available = movement_available_for_query(unit, context.ruleset());
    if available == MovementUnits::ZERO {
        return None;
    }
    let map = context.map();
    let mut search =
        prepare_route_search(state.units(), map, unit, targets, available, context, None)?;
    let mut pending = vec![false; map.bounds().tile_count()];
    for &index in &search.target_indices {
        pending[index] = true;
    }
    let mut remaining = search.target_indices.len();
    let mut safe_prefix = Vec::new();

    // Never prune a dangerous shortcut. Doing that could select a longer safe
    // path which the ordinary target-only move command would not reproduce.
    // The first settled record per tile is exactly the single-target result.
    while let Some((node, record)) = pop_current(&mut search) {
        safe_prefix.resize(search.records.len(), false);
        let allowed = record
            .parent
            .is_none_or(|parent| safe_prefix[parent] && safe(HexCoord::new(node.col, node.row)));
        safe_prefix[node.record_index] = allowed;
        if pending[record.state.tile_index] {
            if allowed {
                return reconstruct_route(map, &search.records, node.record_index);
            }
            pending[record.state.tile_index] = false;
            remaining -= 1;
            if remaining == 0 {
                break;
            }
        }
        expand_current(&mut search, map, unit, context, node, record);
    }
    None
}

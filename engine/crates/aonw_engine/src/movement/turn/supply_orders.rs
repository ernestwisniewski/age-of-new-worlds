use std::collections::BTreeSet;

use aonw_domain::{DiplomacyState, GameState, PlayerId, SupplyReturnStop, Unit};

use super::{EngineContext, UnitMovementExecution, advance_queued};
use crate::movement::recompute_after_unit_move;

/// A simultaneous reset can restore enemy attack range and move earlier
/// units before this one. Inspect that exact world while leaving ordinary
/// orders, which use the reset phase's shared fog, unchanged.
pub(super) fn advance(
    state: &GameState,
    units: &[Unit],
    context: EngineContext<'_>,
    unit: &Unit,
    diplomacy: &DiplomacyState,
    scope: &BTreeSet<PlayerId>,
) -> (Unit, Option<UnitMovementExecution>, bool) {
    let owner_moved = state.units().iter().zip(units).any(|(before, now)| {
        now.owner_player_id() == unit.owner_player_id() && before.position() != now.position()
    });
    let fog = if owner_moved {
        recompute_after_unit_move(
            state.fog_of_war(),
            context.map(),
            unit,
            units,
            state.cities(),
        )
    } else {
        state.fog_of_war().clone()
    };
    let Ok(current) = state.clone().into_after_movement_logistics(
        state.revision(),
        units.to_vec(),
        fog,
        diplomacy.clone(),
        state.interaction().clone().expire_turn_skip_for(scope),
    ) else {
        return (
            unit.after_supply_return_stopped(SupplyReturnStop::RouteUnavailable),
            None,
            true,
        );
    };
    advance_queued(&current, units, context.with_world(&current), unit)
}

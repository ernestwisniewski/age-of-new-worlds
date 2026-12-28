use aonw_domain::{MovementUnits, Unit};

use crate::EngineContext;

/// An independent saved movement order using the canonical stored itinerary.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct QueuedUnitMove {
    /// Positive turns after the current turn; absent for current-turn or unknown timing.
    pub future_turns: Option<u32>,
}

pub(super) fn queued_move(unit: &Unit, context: EngineContext<'_>) -> Option<QueuedUnitMove> {
    let path = unit.queued_path()?;
    let maximum = crate::movement::unit_turn_allowance(context.ruleset(), unit);
    let future_turns = maximum
        .filter(|maximum| *maximum > MovementUnits::ZERO)
        .and_then(|_| {
            crate::stored_route_step_turns(unit, context.ruleset(), path.steps())?
                .last()?
                .checked_sub(1)
                .filter(|turns| *turns > 0)
        });
    Some(QueuedUnitMove { future_turns })
}

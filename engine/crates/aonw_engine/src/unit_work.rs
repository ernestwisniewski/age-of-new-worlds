use aonw_domain::{Unit, UnitPosture};

/// Current unit work, independent of whether the recipient can issue commands now.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum UnitWorkState {
    /// Needs a manual order and has movement remaining.
    Ready,
    /// A persistent order or activity already controls the unit.
    Ordered,
    /// No standing work and no movement remaining this turn.
    Waiting,
}

/// Classifies unit work using the same predicate as manual turn navigation.
/// Restored fortified units with movement remain manually selectable.
#[must_use]
pub fn unit_work_state(unit: &Unit) -> UnitWorkState {
    if unit.activity().blocks_manual_movement()
        || matches!(
            unit.posture(),
            UnitPosture::AutoExploring | UnitPosture::AutoWorking
        )
        || unit.queued_path().is_some()
        || unit.merchant_trade_route().is_some()
    {
        UnitWorkState::Ordered
    } else if unit.movement_units().get() > 0 {
        UnitWorkState::Ready
    } else if unit.posture() == UnitPosture::Fortified {
        UnitWorkState::Ordered
    } else {
        UnitWorkState::Waiting
    }
}

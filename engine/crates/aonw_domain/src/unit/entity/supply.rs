use crate::{QueuedMovePath, UnitKind, UnitPosture};

use super::{Unit, UnitBuildError, UnitBuilder};

/// Why an explicit return to supply stopped before the owner's movement phase.
/// Reasons describe what the owner could see when the route was checked.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum SupplyReturnStop {
    /// A remaining step fell out of sight.
    LostSight,
    /// A visible unit occupies a remaining step.
    Occupied,
    /// A visible blockade blocks a step or cuts delivery to the destination.
    Blockade,
    /// A return step crosses a threatened supply road.
    ThreatenedRoad,
    /// A return step is within the attack range of a visible hostile unit.
    EnemyRange,
    /// The destination no longer receives supplies.
    SupplyLost,
    /// No executable path to the exact destination remains.
    RouteUnavailable,
}

impl Unit {
    /// Whether this turn's settlement reduced the tank's movement allowance.
    #[must_use]
    pub const fn fuel_limited(&self) -> bool {
        self.fuel_limited
    }

    /// Applies this owner's fuel settlement before the movement reset.
    #[must_use]
    pub fn with_fuel_limited(mut self, limited: bool) -> Self {
        self.fuel_limited = limited && self.kind == UnitKind::Tank;
        self
    }

    /// Last interrupted return, until a new order or this unit's next reset.
    #[must_use]
    pub const fn supply_return_stop(&self) -> Option<SupplyReturnStop> {
        self.supply_return_stop
    }

    /// Retire the existing return and preserve the entire movement budget.
    #[must_use]
    pub fn after_supply_return_stopped(&self, reason: SupplyReturnStop) -> Self {
        let mut updated = self.without_queued_path();
        if self
            .queued_path()
            .is_some_and(QueuedMovePath::reports_supply_stop)
        {
            updated.supply_return_stop = Some(reason);
        }
        updated
    }

    /// Expire this turn's interruption on owner handoff.
    pub const fn clear_supply_return_stop(&mut self) {
        self.supply_return_stop = None;
    }

    pub(super) fn for_new_order(&self) -> Self {
        let mut updated = self.clone();
        updated.clear_supply_return_stop();
        updated.clear_bypass_stop();
        updated
    }

    pub(super) fn validate_supply_return_stop(&self) -> Result<(), UnitBuildError> {
        if self.supply_return_stop.is_some()
            && (self.queued_path.is_some()
                || self.merchant_trade_route.is_some()
                || self.posture != UnitPosture::Active
                || self.activity.blocks_manual_movement())
        {
            return Err(UnitBuildError::InvalidSupplyReturnStop);
        }
        Ok(())
    }
}

impl UnitBuilder {
    /// Restores the result of the last fuel settlement.
    #[must_use]
    pub fn with_fuel_limited(mut self, limited: bool) -> Self {
        self.fuel_limited = limited;
        self
    }

    /// Restore the pending notification from this owner's current turn.
    #[must_use]
    pub fn with_supply_return_stop(mut self, reason: Option<SupplyReturnStop>) -> Self {
        self.supply_return_stop = reason;
        self
    }
}

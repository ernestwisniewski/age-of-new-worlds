use super::{Unit, UnitActivity, UnitBuilder};
use crate::{MovementUnits, UnitPosture};

impl Unit {
    /// Whether this turn's movement was irrevocably spent on a road or field action.
    #[must_use]
    pub const fn road_action_spent(&self) -> bool {
        self.road_action_spent
    }

    /// Exhaust a unit without creating a reversible turn skip. Fortifying and
    /// waking the unit must not restore movement after pillage or repair.
    #[must_use]
    pub fn after_road_action(&self) -> Self {
        let mut updated = self.for_new_order();
        updated.movement_units = MovementUnits::ZERO;
        updated.road_action_spent = true;
        updated
    }

    /// Clears all cancellable orders and wakes the unit.
    #[must_use]
    pub fn after_cancel_action(
        &self,
        maximum_movement: MovementUnits,
        skipped_movement_restore: Option<MovementUnits>,
    ) -> Self {
        let mut updated = self.for_new_order();
        updated.movement_units = if self.road_action_spent {
            MovementUnits::ZERO
        } else if let Some(restore) = skipped_movement_restore {
            restore
        } else if self.posture == UnitPosture::Fortified {
            maximum_movement
        } else {
            self.movement_units
        };
        updated.queued_path = None;
        updated.merchant_trade_route = None;
        updated.activity = UnitActivity::default();
        updated.posture = UnitPosture::Active;
        updated
    }

    /// Consumes current movement for a turn skip.
    #[must_use]
    pub fn after_skip_turn(&self) -> Self {
        let mut updated = self.for_new_order();
        updated.movement_units = MovementUnits::ZERO;
        updated.queued_path = None;
        updated.posture = UnitPosture::Active;
        updated
    }

    /// Enters persistent fortification and clears manual movement orders.
    #[must_use]
    pub fn after_fortify(&self) -> Self {
        let mut updated = self.for_new_order();
        updated.movement_units = MovementUnits::ZERO;
        updated.queued_path = None;
        updated.posture = UnitPosture::Fortified;
        updated
    }
}

impl UnitBuilder {
    /// Restore the non-refundable cost of a road command from a saved turn.
    #[must_use]
    pub const fn with_road_action_spent(mut self, spent: bool) -> Self {
        self.road_action_spent = spent;
        self
    }
}

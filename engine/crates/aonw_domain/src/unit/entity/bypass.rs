use crate::{HexCoord, UnitKind, UnitPosture};

use super::{Unit, UnitBuildError, UnitBuilder};

/// Why an approved supply bypass ended before the last segment opened.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum BypassStopReason {
    /// Part of the corridor can no longer be inspected.
    LostSight,
    /// Another visible unit is on the path.
    Occupied,
    /// An enemy is blockading an existing road in the corridor.
    Blockade,
    /// A visible enemy can attack a site on the route.
    EnemyRange,
    /// The supplying city was lost.
    AnchorLost,
    /// A remaining step can no longer be taken or built.
    RouteUnavailable,
    /// Retreat forced the worker away from the construction site.
    Displaced,
}

/// Private notice retained on the worker after the job is retired.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct BypassStop {
    /// First observed cause of the interruption.
    pub reason: BypassStopReason,
    /// Original last construction site, to compare against fresh offers.
    pub endpoint: HexCoord,
}

impl Unit {
    /// Unresolved interruption of a tracked construction order.
    #[must_use]
    pub const fn bypass_stop(&self) -> Option<BypassStop> {
        self.bypass_stop
    }

    /// Last interrupted road repair, private to this worker's owner.
    #[must_use]
    pub const fn repair_stop(&self) -> Option<BypassStop> {
        self.repair_stop
    }

    /// Last interrupted improvement repair, private to this worker's owner.
    #[must_use]
    pub const fn improvement_repair_stop(&self) -> Option<BypassStop> {
        self.improvement_repair_stop
    }

    /// Retain the interruption of this worker's repair order.
    #[must_use]
    pub fn with_repair_stop(mut self, stop: BypassStop) -> Self {
        self.repair_stop = Some(stop);
        self
    }

    /// Retain the interruption of this worker's improvement repair order.
    #[must_use]
    pub fn with_improvement_repair_stop(mut self, stop: BypassStop) -> Self {
        self.improvement_repair_stop = Some(stop);
        self
    }

    /// Record the interruption after movement and work are settled.
    #[must_use]
    pub fn with_bypass_stop(mut self, stop: BypassStop) -> Self {
        self.bypass_stop = Some(stop);
        self
    }

    /// Retire the interruption on a new order or turn handoff.
    pub const fn clear_bypass_stop(&mut self) {
        self.bypass_stop = None;
    }

    /// Expire private road reports when another order supersedes them.
    pub const fn clear_road_stops(&mut self) {
        self.clear_bypass_stop();
        self.repair_stop = None;
        self.improvement_repair_stop = None;
    }

    pub(super) fn for_movement_reset(&self) -> Self {
        let mut updated = self.for_new_order();
        // A retreat interrupts work on another player's action. Construction
        // always leaves zero movement. Keep this notice through the first
        // reset, then expire it with the restored allowance on the next one.
        if !self.movement_units.is_positive() {
            let displaced = |stop: &BypassStop| stop.reason == BypassStopReason::Displaced;
            updated.bypass_stop = self.bypass_stop.filter(displaced);
            updated.repair_stop = self.repair_stop.filter(displaced);
            updated.improvement_repair_stop = self.improvement_repair_stop.filter(displaced);
        }
        updated
    }

    pub(super) fn validate_bypass_stop(&self) -> Result<(), UnitBuildError> {
        let repair = self.repair_stop.or(self.improvement_repair_stop);
        if (self.repair_stop.is_some() && self.improvement_repair_stop.is_some())
            || repair.is_some_and(|stop| {
                stop.reason == BypassStopReason::AnchorLost || self.bypass_stop.is_some()
            })
        {
            return Err(UnitBuildError::InvalidBypassStop);
        }
        if self.bypass_stop.or(repair).is_some()
            && (self.kind != UnitKind::Worker
                || self.posture != UnitPosture::Active
                || self.queued_path.is_some()
                || self.merchant_trade_route.is_some()
                || self.supply_return_stop.is_some()
                || self.activity.blocks_manual_movement())
        {
            return Err(UnitBuildError::InvalidBypassStop);
        }
        Ok(())
    }
}

impl UnitBuilder {
    /// Restore a private interruption of a worker's repair order.
    #[must_use]
    pub fn with_repair_stop(mut self, stop: Option<BypassStop>) -> Self {
        self.repair_stop = stop;
        self
    }

    /// Restore a private interruption of a worker's improvement repair order.
    #[must_use]
    pub fn with_improvement_repair_stop(mut self, stop: Option<BypassStop>) -> Self {
        self.improvement_repair_stop = stop;
        self
    }

    /// Restore a worker notice from the owner's turn.
    #[must_use]
    pub fn with_bypass_stop(mut self, stop: Option<BypassStop>) -> Self {
        self.bypass_stop = stop;
        self
    }
}

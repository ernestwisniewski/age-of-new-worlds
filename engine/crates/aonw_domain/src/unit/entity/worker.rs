use crate::{HexCoord, MovementUnits, UnitPosture};

use super::{Unit, UnitBuildError, WorkerJob};

pub(super) fn validate_road_plan(unit: &Unit) -> Result<(), UnitBuildError> {
    let Some(WorkerJob::RoadPlan {
        target,
        bypass,
        report_stop,
        path,
        remaining_turns,
        ..
    }) = unit.activity.worker_job()
    else {
        return Ok(());
    };
    if unit.kind != crate::UnitKind::Worker
        || unit.posture != UnitPosture::Active
        || unit.movement_units.is_positive()
        || unit.queued_path.is_some()
        || unit.merchant_trade_route.is_some()
        || unit.activity.city_founding_job().is_some()
        || unit.activity.worker_assignment().is_some()
        || unit.activity.excavating_artifact_id().is_some()
        || *remaining_turns == 0
        || *target != unit.position
        || path.first() != Some(target)
        || (*report_stop && bypass.is_none())
        || bypass.is_some_and(|end| path.last() != Some(&end))
        || path
            .windows(2)
            .any(|pair| pair[0].distance_to(pair[1]) != 1)
        || path.iter().collect::<std::collections::BTreeSet<_>>().len() != path.len()
    {
        return Err(UnitBuildError::InvalidRoadPlan);
    }
    Ok(())
}

impl Unit {
    pub(super) fn interrupt_displaced_road_plan(&mut self, position: HexCoord) {
        if position != self.position
            && matches!(self.activity.worker_job(), Some(WorkerJob::RoadPlan { .. }))
        {
            if let Some(WorkerJob::RoadPlan {
                bypass: Some(endpoint),
                report_stop: true,
                ..
            }) = self.activity.worker_job()
            {
                self.bypass_stop = Some(crate::BypassStop {
                    reason: crate::BypassStopReason::Displaced,
                    endpoint: *endpoint,
                });
            }
            self.activity = self.activity.with_worker(None, None);
        }
    }

    /// Starts worker construction and clears conflicting worker orders.
    #[must_use]
    pub fn after_worker_job_started(&self, job: WorkerJob) -> Self {
        let mut updated = self.for_new_order();
        updated.activity = updated.activity.with_worker(Some(job), None);
        updated.movement_units = MovementUnits::ZERO;
        updated.queued_path = None;
        updated.posture = UnitPosture::Active;
        updated
    }

    /// Advances or clears worker construction without changing unrelated state.
    #[must_use]
    pub fn with_worker_job(&self, job: Option<WorkerJob>) -> Self {
        let mut updated = self.clone();
        let assignment = updated.activity.worker_assignment();
        updated.activity = updated.activity.with_worker(job, assignment);
        updated.queued_path = None;
        updated
    }

    /// Assigns this worker to its current improved coordinate.
    #[must_use]
    pub fn after_worker_assigned(&self, coordinate: HexCoord) -> Self {
        let mut updated = self.for_new_order();
        updated.activity = updated.activity.with_worker(None, Some(coordinate));
        updated.movement_units = MovementUnits::ZERO;
        updated.queued_path = None;
        updated.posture = UnitPosture::Active;
        updated
    }

    /// Clears a worker assignment and stale route.
    #[must_use]
    pub fn after_worker_assignment_cancelled(&self) -> Self {
        let mut updated = self.clone();
        updated.activity = updated
            .activity
            .with_worker(updated.activity.worker_job().cloned(), None);
        updated.queued_path = None;
        updated
    }

    /// Completes an improvement, consuming one charge when available.
    #[must_use]
    pub fn after_worker_improvement_completed(&self) -> Option<Self> {
        if self.worker_build_charges <= 1 {
            return None;
        }
        let mut updated = self.clone();
        updated.worker_build_charges -= 1;
        updated.activity = updated.activity.with_worker(None, None);
        updated.queued_path = None;
        updated.posture = UnitPosture::Active;
        Some(updated)
    }

    /// Enters persistent worker automation while preserving its planned route.
    #[must_use]
    pub fn after_worker_automation_started(&self) -> Self {
        let mut updated = self.for_new_order();
        updated.merchant_trade_route = None;
        updated.posture = UnitPosture::AutoWorking;
        updated
    }

    /// Stops worker automation when no target remains.
    #[must_use]
    pub fn after_worker_automation_finished(&self) -> Self {
        let mut updated = self.clone();
        updated.queued_path = None;
        updated.posture = UnitPosture::Active;
        updated
    }
}

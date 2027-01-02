//! Execute a confirmed repair without changing its route or infrastructure layer.
mod planner;

use aonw_domain::{
    BypassStop, BypassStopReason, FieldImprovementKind, GameState, GameStateBuildError, HexCoord,
    InfrastructureState, TransportCondition, Unit, UnitMovementDomain, WorkerJob,
};

pub use planner::{ImprovementRepairPlan, RoadRepairPlan};
pub(super) use planner::{RepairPlans, plans};

use super::road_execution::{move_step, release, stop::hazard};
use super::rules::{WorkerMutation, WorkerRuleError, clear_worker_pending, update_unit};
use crate::movement::{MovementCost, terrain_entry_cost};
use crate::road_network::foreign_territory;
use crate::unit_action::{UnitActionKind, validate_unit_action};
use crate::{CommandRejectionCode, EngineContext};

#[derive(Clone, Copy)]
pub(super) enum Site {
    Road,
    Improvement(FieldImprovementKind),
}

impl Site {
    fn unavailable(self) -> CommandRejectionCode {
        match self {
            Self::Road => CommandRejectionCode::WorkerRoadUnavailable,
            Self::Improvement(_) => CommandRejectionCode::WorkerImprovementUnavailable,
        }
    }

    pub(super) fn restore(
        self,
        infrastructure: &mut InfrastructureState,
        hex: HexCoord,
    ) -> Result<(), GameStateBuildError> {
        match self {
            Self::Road => infrastructure.set_road_condition(hex, TransportCondition::Operational),
            Self::Improvement(_) => infrastructure.set_improvement_damage(hex, false),
        }
    }

    fn operational(self, state: &GameState, worker: &Unit, hex: HexCoord) -> Option<bool> {
        let owner = worker.owner_player_id();
        match self {
            Self::Road => state
                .transport_network()
                .at(hex)
                .filter(|road| road.built_by_player_id() == owner)
                .map(aonw_domain::TransportSegment::is_operational),
            Self::Improvement(kind) => state
                .infrastructure()
                .field_improvement_at(hex)
                .filter(|field| {
                    field.kind() == kind && state.field_improvement_owner(field) == Some(owner)
                })
                .map(aonw_domain::FieldImprovement::is_operational),
        }
    }

    fn interrupt(self, worker: Unit, path: &[HexCoord], reason: BypassStopReason) -> Unit {
        let Some(&endpoint) = path.last() else {
            return worker;
        };
        let stop = BypassStop { endpoint, reason };
        match self {
            Self::Road => worker.with_repair_stop(stop),
            Self::Improvement(_) => worker.with_improvement_repair_stop(stop),
        }
    }
}

fn traversable(state: &GameState, context: EngineContext<'_>, unit: &Unit, hex: HexCoord) -> bool {
    let owner = unit.owner_player_id();
    !foreign_territory(state, owner, hex)
        && state
            .city_at(hex)
            .is_none_or(|city| city.owner_player_id() == owner)
        && context.map().tile_at(hex).is_some_and(|tile| {
            matches!(
                terrain_entry_cost(tile, UnitMovementDomain::Land),
                MovementCost::Passable(_)
            )
        })
}

pub(super) fn begin(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    endpoint: HexCoord,
) -> Result<WorkerMutation, WorkerRuleError> {
    // Recompute exactly the offered options. Clients cannot submit a path.
    let plan = plans(state, context, unit)?
        .roads
        .into_iter()
        .find(|plan| plan.path.last() == Some(&endpoint))
        .ok_or(Site::Road.unavailable())?;
    Order {
        site: Site::Road,
        path: &plan.path,
        total_turns: plan.turns,
    }
    .begin(state, context, unit)
}

pub(super) fn begin_improvement(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    endpoint: HexCoord,
) -> Result<WorkerMutation, WorkerRuleError> {
    let plan = plans(state, context, unit)?
        .improvements
        .into_iter()
        .find(|plan| plan.path.last() == Some(&endpoint))
        .ok_or(CommandRejectionCode::WorkerImprovementUnavailable)?;
    Order {
        site: Site::Improvement(plan.impact.kind),
        path: &plan.path,
        total_turns: plan.turns,
    }
    .begin(state, context, unit)
}

pub(super) struct Order<'a> {
    site: Site,
    path: &'a [HexCoord],
    total_turns: u32,
}

impl<'a> Order<'a> {
    pub(super) fn from_job(job: &'a WorkerJob) -> Option<Self> {
        let (site, path, total_turns) = match job {
            WorkerJob::RoadRepair {
                path, total_turns, ..
            } => (Site::Road, path, total_turns),
            WorkerJob::ImprovementRepair {
                improvement,
                path,
                total_turns,
                ..
            } => (Site::Improvement(*improvement), path, total_turns),
            _ => return None,
        };
        Some(Self {
            site,
            path,
            total_turns: *total_turns,
        })
    }

    fn begin(
        self,
        state: &GameState,
        context: EngineContext<'_>,
        unit: &Unit,
    ) -> Result<WorkerMutation, WorkerRuleError> {
        if self.total_turns > 0 {
            return self.travel(state, context, unit);
        }
        let action = match self.site {
            Site::Road => UnitActionKind::Road(TransportCondition::Operational),
            Site::Improvement(_) => UnitActionKind::RepairImprovement,
        };
        validate_unit_action(state, context, unit, action).map_err(|_| self.site.unavailable())?;
        let WorkerMutation::Update(mut update) = update_unit(
            state,
            unit.after_road_action(),
            clear_worker_pending(state, unit),
        )?;
        self.site
            .restore(&mut update.infrastructure, unit.position())
            .map_err(|_| self.site.unavailable())?;
        Ok(WorkerMutation::Update(update))
    }

    fn safe(&self, state: &GameState, context: EngineContext<'_>, unit: &Unit) -> bool {
        hazard(state, context, unit, self.path, state.fog_of_war()).is_none()
            && self.path.first() == Some(&unit.position())
            && self
                .path
                .last()
                .and_then(|&hex| self.site.operational(state, unit, hex))
                == Some(false)
            && self
                .path
                .iter()
                .all(|&hex| traversable(state, context, unit, hex))
    }

    pub(super) fn ready(&self, state: &GameState, context: EngineContext<'_>, unit: &Unit) -> bool {
        self.path.len() == 1 && self.safe(state, context, unit)
    }

    pub(super) fn advance(
        self,
        state: &GameState,
        context: EngineContext<'_>,
        unit: &Unit,
    ) -> Result<WorkerMutation, WorkerRuleError> {
        if !self.safe(state, context, unit) || self.path.len() < 2 {
            return Err(self.site.unavailable().into());
        }
        self.travel(state, context, &release(unit, context))
    }

    fn travel(
        self,
        state: &GameState,
        context: EngineContext<'_>,
        unit: &Unit,
    ) -> Result<WorkerMutation, WorkerRuleError> {
        let total_turns = self.total_turns;
        let remaining_turns = u32::try_from(self.path.len().saturating_sub(1))
            .map_err(|_| self.site.unavailable())?;
        move_step(
            state,
            context,
            unit,
            self.path,
            |context, moved, fog, suffix| {
                if let Some(reason) = hazard(state, context, moved, suffix, fog) {
                    return self.site.interrupt(moved.clone(), suffix, reason);
                }
                let target = moved.position();
                let path = suffix.into();
                moved.after_worker_job_started(match self.site {
                    Site::Road => WorkerJob::RoadRepair {
                        target,
                        path,
                        remaining_turns,
                        total_turns,
                    },
                    Site::Improvement(improvement) => WorkerJob::ImprovementRepair {
                        target,
                        improvement,
                        path,
                        remaining_turns,
                        total_turns,
                    },
                })
            },
        )
        .map_err(|error| match error {
            WorkerRuleError::Rejected(CommandRejectionCode::WorkerRoadUnavailable) => {
                self.site.unavailable().into()
            }
            other => other,
        })
    }

    pub(super) fn stopped(
        self,
        state: &GameState,
        context: EngineContext<'_>,
        worker: Unit,
    ) -> Unit {
        let fog = state.fog_of_war();
        // Owned roads retain their historical completion check. For a field,
        // never infer completion from an unseen endpoint, even if it was owned.
        if let Some(&endpoint) = self.path.last()
            && (matches!(self.site, Site::Road)
                || fog.visibility(worker.owner_player_id(), endpoint)
                    == aonw_domain::FogVisibility::Visible)
            && self.site.operational(state, &worker, endpoint) == Some(true)
        {
            return worker;
        }
        let reason = hazard(state, context, &worker, self.path, fog)
            .unwrap_or(BypassStopReason::RouteUnavailable);
        self.site.interrupt(worker, self.path, reason)
    }
}

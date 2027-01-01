use serde::{Deserialize, Serialize};

use crate::{CombatExecutionDto, CoordinateDto};

use super::{
    ClientLogisticsEvidenceDto, MovementStepViewDto, UnitMovementExecutionDto,
    WorkerAutomationOptionDto,
};

/// Exact client-visible execution evidence.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(
    tag = "type",
    rename_all = "camelCase",
    rename_all_fields = "camelCase",
    deny_unknown_fields
)]
pub enum ClientEvidenceDto {
    /// Exact combat seed, rolls, modifiers and result.
    Combat {
        /// Exact combat execution.
        execution: CombatExecutionDto,
    },
    /// Exact executed movement prefix.
    UnitMovement {
        /// Moved unit.
        unit_id: String,
        /// Position before execution.
        from: CoordinateDto,
        /// Executed steps excluding the origin.
        steps: Vec<MovementStepViewDto>,
    },
    /// Exact auto-exploration, merchant, or detachment execution.
    Logistics {
        /// Typed logistics execution.
        execution: ClientLogisticsEvidenceDto,
    },
    /// Exact worker automation target, counters, and movement.
    WorkerAutomation {
        /// Worker receiving the automation command.
        unit_id: String,
        /// Engine-selected action.
        option: WorkerAutomationOptionDto,
        /// Executed movement prefix when the target was remote.
        movement: Option<UnitMovementExecutionDto>,
    },
    /// Exact capability-gated turn processors executed.
    TurnKernel {
        /// Processors executed in canonical order.
        processors: Vec<String>,
        /// Cities founded during the pipeline and visible to the recipient.
        founded_city_ids: Vec<String>,
        /// Exact intended-attack resolutions in execution order.
        combat_executions: Vec<CombatExecutionDto>,
        /// Units whose movement allowance was reset.
        reset_unit_ids: Vec<String>,
        /// Exact movements performed by queued, merchant, and auto processors.
        movement_executions: Vec<UnitMovementExecutionDto>,
        /// Units whose stored movement order became invalid.
        invalidated_order_unit_ids: Vec<String>,
        /// Scouts whose auto-exploration ended without another target.
        finished_auto_explore_unit_ids: Vec<String>,
    },
}

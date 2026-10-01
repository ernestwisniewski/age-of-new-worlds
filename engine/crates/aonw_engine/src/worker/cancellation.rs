use aonw_domain::{GameState, Unit};

use crate::{CommandRejectionCode, EngineContext};

#[derive(Clone, Copy)]
pub(crate) enum WorkerCancellationKind {
    Job,
    Assignment,
}

pub(super) fn validate_worker_control(
    context: EngineContext<'_>,
    unit: &Unit,
) -> Result<(), CommandRejectionCode> {
    if !context.can_act() || unit.owner_player_id() != context.actor_player_id() {
        return Err(CommandRejectionCode::WorkerNotControlled);
    }
    Ok(())
}

/// Shared command preflight; imported worker slots do not require Worker kind.
pub(crate) fn validate_cancellation(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    kind: WorkerCancellationKind,
) -> Result<(), CommandRejectionCode> {
    validate_worker_control(context, unit)?;
    match kind {
        WorkerCancellationKind::Job if unit.activity().worker_job().is_none() => {
            return Err(CommandRejectionCode::WorkerJobNotActive);
        }
        WorkerCancellationKind::Assignment if unit.activity().worker_assignment().is_none() => {
            return Err(CommandRejectionCode::WorkerAssignmentNotActive);
        }
        _ => {}
    }
    state
        .revision()
        .checked_next()
        .ok_or(CommandRejectionCode::StateRevisionOverflow)?;
    Ok(())
}

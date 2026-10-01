use aonw_domain::{GameState, MovementUnits, PendingInteraction, Unit, UnitKind, UnitPosture};

use crate::{CommandRejectionCode, EngineContext};

/// Exclusive selected-unit mode, independent of ordinary movement and skip buttons.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum ActiveUnitOrderKind {
    Founding,
    AutoExplore,
    AutoWork,
    WorkerJob,
    WorkerAssignment,
    Excavation,
    Healing,
    Fortification,
    Other,
}

/// Canonical cancellation command for the displayed mode.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum UnitOrderCancelCommand {
    UnitCancel,
    WorkerJobCancel,
    WorkerAssignmentCancel,
}

/// Current exclusive mode and the exact command's authoritative availability.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ActiveUnitOrder {
    /// Presentation mode chosen by the native priority policy.
    pub kind: ActiveUnitOrderKind,
    /// Command which clears this mode, preserving that command's cancellation scope.
    pub cancel_command: UnitOrderCancelCommand,
    /// Canonical blocker; absence means the selected command is dispatchable.
    pub cancellation_rejection_code: Option<CommandRejectionCode>,
}

/// An independent saved movement order using the canonical stored itinerary.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct QueuedUnitMove {
    /// Positive turns after the current turn; absent for current-turn or unknown timing.
    pub future_turns: Option<u32>,
}

pub(super) fn active_order(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    can_heal: bool,
    lifecycle_rejection: Option<CommandRejectionCode>,
    unit_cancel_rejection: Option<CommandRejectionCode>,
) -> Option<ActiveUnitOrder> {
    let kind = active_kind(state, unit, can_heal)?;
    let (cancel_command, cancellation_rejection_code) = match kind {
        ActiveUnitOrderKind::WorkerJob | ActiveUnitOrderKind::WorkerAssignment => {
            let (command, kind) = if kind == ActiveUnitOrderKind::WorkerJob {
                (
                    UnitOrderCancelCommand::WorkerJobCancel,
                    crate::worker::WorkerCancellationKind::Job,
                )
            } else {
                (
                    UnitOrderCancelCommand::WorkerAssignmentCancel,
                    crate::worker::WorkerCancellationKind::Assignment,
                )
            };
            let rejection = lifecycle_rejection
                .or_else(|| crate::worker::validate_cancellation(state, context, unit, kind).err());
            (command, rejection)
        }
        _ => (UnitOrderCancelCommand::UnitCancel, unit_cancel_rejection),
    };
    Some(ActiveUnitOrder {
        kind,
        cancel_command,
        cancellation_rejection_code,
    })
}

fn active_kind(state: &GameState, unit: &Unit, can_heal: bool) -> Option<ActiveUnitOrderKind> {
    use ActiveUnitOrderKind as Kind;
    let interaction = state.interaction();
    if interaction.pending().is_some_and(|pending| {
        pending.unit_id() == Some(unit.id())
            && !matches!(pending, PendingInteraction::UnitTurnSkip { .. })
    }) {
        return Some(Kind::Other);
    }
    if interaction
        .city_founding_draft()
        .is_some_and(|draft| draft.unit_id() == unit.id())
        || unit.activity().city_founding_job().is_some()
    {
        return Some(Kind::Founding);
    }
    if unit.kind() == UnitKind::Scout && unit.posture() == UnitPosture::AutoExploring {
        return Some(Kind::AutoExplore);
    }
    if unit.kind() == UnitKind::Worker {
        if unit.posture() == UnitPosture::AutoWorking {
            return Some(Kind::AutoWork);
        }
        if let Some(kind) = worker_kind(unit) {
            return Some(kind);
        }
    }
    if unit.activity().excavating_artifact_id().is_some() {
        return Some(Kind::Excavation);
    }
    if unit.posture() == UnitPosture::Fortified {
        return Some(if can_heal {
            Kind::Healing
        } else {
            Kind::Fortification
        });
    }
    // Imported slots remain truthfully cancellable by their typed commands.
    if let Some(kind) = worker_kind(unit) {
        return Some(kind);
    }
    (unit.posture() != UnitPosture::Active).then_some(Kind::Other)
}

fn worker_kind(unit: &Unit) -> Option<ActiveUnitOrderKind> {
    if unit.activity().worker_job().is_some() {
        Some(ActiveUnitOrderKind::WorkerJob)
    } else {
        unit.activity()
            .worker_assignment()
            .map(|_| ActiveUnitOrderKind::WorkerAssignment)
    }
}

pub(super) fn queued_move(unit: &Unit, context: EngineContext<'_>) -> Option<QueuedUnitMove> {
    let path = unit.queued_path()?;
    let maximum = context
        .ruleset()
        .maximum_movement(unit.kind(), unit.carried_artifact_id().is_some());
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

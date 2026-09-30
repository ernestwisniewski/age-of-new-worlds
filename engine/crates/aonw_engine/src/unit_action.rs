use aonw_domain::{ArtifactId, GameState, InteractionState, StateRevision, Unit, UnitId};

use crate::{CommandRejectionCode, EngineContext};

/// Revision-bound map-independent unit action.
#[derive(Clone, Copy, Debug)]
pub struct UnitActionCommand<'command> {
    expected_revision: u64,
    unit_id: &'command UnitId,
}

impl<'command> UnitActionCommand<'command> {
    /// Creates a unit action command.
    #[must_use]
    pub const fn new(expected_revision: u64, unit_id: &'command UnitId) -> Self {
        Self {
            expected_revision,
            unit_id,
        }
    }

    /// Returns the expected canonical revision.
    #[must_use]
    pub const fn expected_revision(self) -> u64 {
        self.expected_revision
    }

    /// Returns the commanded unit.
    #[must_use]
    pub const fn unit_id(self) -> &'command UnitId {
        self.unit_id
    }
}

#[derive(Clone, Copy, Debug)]
pub(crate) enum UnitActionKind {
    Cancel,
    Skip,
    Fortify,
}

/// Stable rejection for a map-independent unit action.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum UnitActionError {
    /// Command was planned against a different state revision.
    StaleRevision,
    /// The requested unit does not exist.
    UnitNotFound,
    /// The actor cannot command the requested unit.
    UnitNotControlled,
    /// The unit has an activity that prevents fortification.
    UnitBusy,
    /// The ruleset has no definition for the unit kind.
    UnitDefinitionMissing,
    /// The next state revision cannot be represented.
    RevisionOverflow,
}

impl UnitActionError {
    /// Returns a stable language-neutral rejection code.
    #[must_use]
    pub const fn code(self) -> CommandRejectionCode {
        match self {
            Self::StaleRevision => CommandRejectionCode::StaleRevision,
            Self::UnitNotFound => CommandRejectionCode::UnitNotFound,
            Self::UnitNotControlled => CommandRejectionCode::UnitNotControlled,
            Self::UnitBusy => CommandRejectionCode::UnitBusy,
            Self::UnitDefinitionMissing => CommandRejectionCode::UnitDefinitionMissing,
            Self::RevisionOverflow => CommandRejectionCode::StateRevisionOverflow,
        }
    }
}

impl core::fmt::Display for UnitActionError {
    fn fmt(&self, formatter: &mut core::fmt::Formatter<'_>) -> core::fmt::Result {
        self.code().fmt(formatter)
    }
}

impl std::error::Error for UnitActionError {}

pub(crate) struct UnitActionUpdate {
    pub(crate) revision: StateRevision,
    pub(crate) unit: Unit,
    pub(crate) interaction: InteractionState,
    pub(crate) cancelled_excavation: Option<ArtifactId>,
}

pub(crate) fn apply_unit_action(
    state: &GameState,
    context: EngineContext<'_>,
    command: UnitActionCommand<'_>,
    kind: UnitActionKind,
) -> Result<UnitActionUpdate, UnitActionError> {
    if command.expected_revision() != state.revision().get() {
        return Err(UnitActionError::StaleRevision);
    }
    let unit = state
        .unit(command.unit_id())
        .ok_or(UnitActionError::UnitNotFound)?;
    validate_unit_action(state, context, unit, kind)?;
    let (updated, interaction, cancelled_excavation) = match kind {
        UnitActionKind::Cancel => {
            let maximum = context
                .ruleset()
                .maximum_movement(unit.kind(), unit.carried_artifact_id().is_some())
                .ok_or(UnitActionError::UnitDefinitionMissing)?;
            let restore = state.interaction().turn_skip_restore(unit.id());
            let excavation = unit.activity().excavating_artifact_id().cloned();
            (
                unit.after_cancel_action(maximum, restore),
                state.interaction().clone().without_unit(unit.id()),
                excavation,
            )
        }
        UnitActionKind::Skip => (
            unit.after_skip_turn(),
            state.interaction().clone().after_skip(unit),
            None,
        ),
        UnitActionKind::Fortify => (
            unit.after_fortify(),
            state.interaction().clone().without_unit(unit.id()),
            None,
        ),
    };
    let revision = state
        .revision()
        .checked_next()
        .ok_or(UnitActionError::RevisionOverflow)?;
    Ok(UnitActionUpdate {
        revision,
        unit: updated,
        interaction,
        cancelled_excavation,
    })
}

/// Shared current-state preconditions for execution and recipient affordances.
pub(crate) fn validate_unit_action(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    kind: UnitActionKind,
) -> Result<(), UnitActionError> {
    if !context.can_act() || unit.owner_player_id() != context.actor_player_id() {
        return Err(UnitActionError::UnitNotControlled);
    }
    if matches!(kind, UnitActionKind::Fortify) && unit.activity().blocks_manual_movement() {
        return Err(UnitActionError::UnitBusy);
    }
    if matches!(kind, UnitActionKind::Cancel)
        && context
            .ruleset()
            .maximum_movement(unit.kind(), unit.carried_artifact_id().is_some())
            .is_none()
    {
        return Err(UnitActionError::UnitDefinitionMissing);
    }
    if state.revision().checked_next().is_none() {
        return Err(UnitActionError::RevisionOverflow);
    }
    Ok(())
}

#[cfg(test)]
mod tests;

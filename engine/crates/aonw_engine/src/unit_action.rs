use aonw_domain::{
    ArtifactId, GameState, InteractionState, StateRevision, TransportCondition, Unit, UnitId,
    UnitPosture,
};

use crate::{CommandRejectionCode, EngineContext};

/// Revision-bound unit action at the current position.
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
    Road(TransportCondition),
    PillageImprovement,
    RepairImprovement,
}

/// Stable rejection for a unit action.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum UnitActionError {
    /// Command was planned against a different state revision.
    StaleRevision,
    /// The requested unit does not exist.
    UnitNotFound,
    /// The actor cannot command the requested unit.
    UnitNotControlled,
    /// The unit cannot act on the current infrastructure.
    UnitUnavailable,
    /// An immediate action requires remaining movement.
    UnitExhausted,
    /// A standing order or activity prevents the requested action.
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
            Self::UnitUnavailable => CommandRejectionCode::UnitUnavailable,
            Self::UnitExhausted => CommandRejectionCode::UnitExhausted,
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
            let maximum = crate::movement::unit_turn_allowance(context.ruleset(), unit)
                .ok_or(UnitActionError::UnitDefinitionMissing)?;
            let restore = state
                .interaction()
                .turn_skip_restore(unit.id())
                .map(|available| available.min(maximum));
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
        UnitActionKind::Road(_)
        | UnitActionKind::PillageImprovement
        | UnitActionKind::RepairImprovement => (
            unit.after_road_action(),
            state.interaction().clone().without_unit(unit.id()),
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
    if matches!(
        kind,
        UnitActionKind::Road(_)
            | UnitActionKind::PillageImprovement
            | UnitActionKind::RepairImprovement
    ) {
        validate_infrastructure_action(state, context, unit, kind)?;
    }
    if matches!(kind, UnitActionKind::Fortify) && unit.activity().blocks_manual_movement() {
        return Err(UnitActionError::UnitBusy);
    }
    if matches!(kind, UnitActionKind::Cancel)
        && crate::movement::unit_turn_allowance(context.ruleset(), unit).is_none()
    {
        return Err(UnitActionError::UnitDefinitionMissing);
    }
    if state.revision().checked_next().is_none() {
        return Err(UnitActionError::RevisionOverflow);
    }
    Ok(())
}

pub(crate) fn has_cancelable_order(state: &GameState, unit: &Unit) -> bool {
    unit.posture() != UnitPosture::Active
        || unit.activity().blocks_manual_movement()
        || unit.queued_path().is_some()
        || unit.merchant_trade_route().is_some()
        || state.interaction().turn_skip_restore(unit.id()).is_some()
        || state
            .interaction()
            .pending()
            .and_then(|pending| pending.unit_id())
            == Some(unit.id())
        || state
            .interaction()
            .city_founding_draft()
            .is_some_and(|draft| draft.unit_id() == unit.id())
}

fn validate_infrastructure_action(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    kind: UnitActionKind,
) -> Result<(), UnitActionError> {
    use aonw_domain::{DiplomaticRelationStatus, FogVisibility, UnitKind};

    if has_cancelable_order(state, unit)
        || state
            .combat()
            .intended_attacks()
            .binary_search_by_key(&unit.id(), aonw_domain::IntendedAttack::attacker_unit_id)
            .is_ok()
    {
        return Err(UnitActionError::UnitBusy);
    }
    if !unit.movement_units().is_positive() || unit.road_action_spent() {
        return Err(UnitActionError::UnitExhausted);
    }
    let actor = unit.owner_player_id();
    let hex = unit.position();
    // Reject before inspecting a hidden site or the identity of its owner.
    if state.fog_of_war().visibility(actor, hex) != FogVisibility::Visible {
        return Err(UnitActionError::UnitUnavailable);
    }
    let (owner, operational, pillage) = match kind {
        UnitActionKind::Road(condition) => {
            let road = state
                .transport_network()
                .at(hex)
                .ok_or(UnitActionError::UnitUnavailable)?;
            (
                road.built_by_player_id(),
                road.is_operational(),
                condition == TransportCondition::Pillaged,
            )
        }
        UnitActionKind::PillageImprovement | UnitActionKind::RepairImprovement => {
            let site = state
                .infrastructure()
                .field_improvement_at(hex)
                .filter(|field| field.kind().can_be_pillaged())
                .ok_or(UnitActionError::UnitUnavailable)?;
            if !context.map().tile_at(hex).is_some_and(|tile| {
                matches!(
                    crate::movement::terrain_entry_cost(
                        tile,
                        aonw_domain::UnitMovementDomain::Land
                    ),
                    crate::movement::MovementCost::Passable(_)
                )
            }) {
                return Err(UnitActionError::UnitUnavailable);
            }
            let owner = state
                .field_improvement_owner(site)
                .ok_or(UnitActionError::UnitUnavailable)?;
            (
                owner,
                site.is_operational(),
                matches!(kind, UnitActionKind::PillageImprovement),
            )
        }
        _ => return Err(UnitActionError::UnitUnavailable),
    };
    let eligible = if pillage {
        operational
            && owner != actor
            && crate::road_network::land_combat_unit(context.ruleset(), unit)
            && state
                .diplomacy()
                .relation_between(actor, owner)
                .is_some_and(|relation| relation.status() == DiplomaticRelationStatus::War)
    } else {
        !operational && owner == actor && unit.kind() == UnitKind::Worker
    };
    eligible
        .then_some(())
        .ok_or(UnitActionError::UnitUnavailable)
}

#[cfg(test)]
mod tests;

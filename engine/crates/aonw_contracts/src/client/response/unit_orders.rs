use serde::{Deserialize, Deserializer, Serialize};

use super::ClientCommandRejectionCodeDto;

/// Exclusive selected-unit presentation modes chosen by the engine.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum ActiveUnitOrderKindDto {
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

/// Canonical command used to cancel the displayed mode.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum UnitOrderCancelCommandDto {
    UnitCancel,
    WorkerJobCancel,
    WorkerAssignmentCancel,
}

/// One exclusive mode and its command-specific availability.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ActiveUnitOrderDto {
    /// Engine-selected presentation kind.
    pub kind: ActiveUnitOrderKindDto,
    /// Exact canonical cancellation command.
    pub cancel_command: UnitOrderCancelCommandDto,
    /// Required nullable blocker; null means this command passes its preconditions.
    #[serde(deserialize_with = "Option::deserialize")]
    pub cancellation_rejection_code: Option<ClientCommandRejectionCodeDto>,
}

/// Independent saved movement timing; ordinary movement and skip may coexist.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct QueuedUnitMoveDto {
    /// Positive turns after the current turn, or null for current-turn/unknown timing.
    #[serde(deserialize_with = "positive_nullable_turns")]
    pub future_turns: Option<u32>,
}

fn positive_nullable_turns<'de, D: Deserializer<'de>>(
    deserializer: D,
) -> Result<Option<u32>, D::Error> {
    let turns = Option::<u32>::deserialize(deserializer)?;
    if turns == Some(0) {
        return Err(serde::de::Error::custom(
            "futureTurns must be positive or null",
        ));
    }
    Ok(turns)
}

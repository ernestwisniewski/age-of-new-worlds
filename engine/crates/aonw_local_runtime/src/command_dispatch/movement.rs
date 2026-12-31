use aonw_contracts::{CoordinateDto, ReplayCommandDto, ReplayRecordDto};
use aonw_domain::{HexCoord, UnitId};
use aonw_engine::{MoveUnitCommand, PlayerCommand};

use super::{CommandResult, dispatch_player};
use crate::RuntimeError;
use crate::session::Session;

/// Current revision-bound manual-movement command.
#[derive(Clone, Debug, Eq, Hash, PartialEq)]
pub struct MoveUnitRequest {
    /// Expected canonical revision.
    pub expected_revision: u64,
    /// Unit to move.
    pub unit_id: UnitId,
    /// Requested target.
    pub target: HexCoord,
}

#[derive(Clone, Copy)]
pub(crate) enum RuntimeMoveKind {
    Manual,
    ReturnToSupply { report_stop: bool },
}

pub(crate) fn dispatch_move(
    session: &mut Session,
    command: &MoveUnitRequest,
    kind: RuntimeMoveKind,
) -> Result<CommandResult, RuntimeError> {
    let expected_revision = command.expected_revision;
    let unit_id = command.unit_id.as_str().to_owned();
    let target = CoordinateDto {
        col: command.target.col(),
        row: command.target.row(),
    };
    let movement = MoveUnitCommand::new(expected_revision, &command.unit_id, command.target);
    let (movement, replay) = match kind {
        RuntimeMoveKind::Manual => (
            movement,
            ReplayCommandDto::MoveUnit {
                expected_revision,
                unit_id,
                target,
            },
        ),
        RuntimeMoveKind::ReturnToSupply { report_stop } => (
            movement.with_supply_recovery_reporting(report_stop),
            ReplayCommandDto::ReturnToSupply {
                report_stop,
                expected_revision,
                unit_id,
                target,
            },
        ),
    };
    dispatch_player(
        session,
        PlayerCommand::MoveUnit(movement),
        ReplayRecordDto::Player { command: replay },
    )
}

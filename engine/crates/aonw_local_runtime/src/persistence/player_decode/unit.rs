use aonw_contracts::ReplayCommandDto;

use crate::persistence::{PersistenceError, ReplayRuntimeCommand, decode_unit_action};

pub(super) fn decode(command: &ReplayCommandDto) -> Result<ReplayRuntimeCommand, PersistenceError> {
    match command {
        ReplayCommandDto::CancelUnitAction {
            expected_revision,
            unit_id,
        } => decode_unit_action(*expected_revision, unit_id).map(ReplayRuntimeCommand::Cancel),
        ReplayCommandDto::SkipUnitTurn {
            expected_revision,
            unit_id,
        } => decode_unit_action(*expected_revision, unit_id).map(ReplayRuntimeCommand::Skip),
        ReplayCommandDto::FortifyUnit {
            expected_revision,
            unit_id,
        } => decode_unit_action(*expected_revision, unit_id).map(ReplayRuntimeCommand::Fortify),
        ReplayCommandDto::PillageRoad {
            expected_revision,
            unit_id,
        } => decode_unit_action(*expected_revision, unit_id).map(ReplayRuntimeCommand::PillageRoad),
        ReplayCommandDto::RepairRoad {
            expected_revision,
            unit_id,
        } => decode_unit_action(*expected_revision, unit_id).map(ReplayRuntimeCommand::RepairRoad),
        ReplayCommandDto::PillageImprovement {
            expected_revision,
            unit_id,
        } => decode_unit_action(*expected_revision, unit_id)
            .map(ReplayRuntimeCommand::PillageImprovement),
        ReplayCommandDto::RepairImprovement {
            expected_revision,
            unit_id,
        } => decode_unit_action(*expected_revision, unit_id)
            .map(ReplayRuntimeCommand::RepairImprovement),
        _ => unreachable!("unit action decoder received another command family"),
    }
}

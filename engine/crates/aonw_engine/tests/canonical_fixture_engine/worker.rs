use aonw_contract_mapping::{RoadDestination, decode_improvement};
use aonw_contracts::ReplayCommandDto;
use aonw_domain::UnitId;
use aonw_engine::{
    AssignWorkerToHexCommand, AutomateWorkerCommand, CancelWorkerAssignmentCommand,
    CancelWorkerJobCommand, ConfirmWorkerImprovementCommand, EngineContext, GameEngine,
    PlayerCommand, SelectWorkerImprovementCommand,
};

use super::{ExecutionError, display_error};

pub(super) fn apply(
    state: aonw_domain::GameState,
    context: EngineContext<'_>,
    command: &ReplayCommandDto,
) -> Result<aonw_engine::DomainTransition, ExecutionError> {
    let unit;
    let road;
    let command = match command {
        ReplayCommandDto::SelectWorkerImprovement {
            expected_revision,
            unit_id,
            improvement,
        } => {
            unit = UnitId::new(unit_id.as_str()).map_err(display_error)?;
            PlayerCommand::SelectWorkerImprovement(SelectWorkerImprovementCommand::new(
                *expected_revision,
                &unit,
                decode_improvement(*improvement),
            ))
        }
        ReplayCommandDto::ConfirmWorkerImprovement {
            expected_revision,
            unit_id,
            improvement,
        } => {
            unit = UnitId::new(unit_id.as_str()).map_err(display_error)?;
            PlayerCommand::ConfirmWorkerImprovement(ConfirmWorkerImprovementCommand::new(
                *expected_revision,
                &unit,
                improvement.map(decode_improvement),
            ))
        }
        ReplayCommandDto::CancelWorkerJob {
            expected_revision,
            unit_id,
        } => {
            unit = UnitId::new(unit_id.as_str()).map_err(display_error)?;
            PlayerCommand::CancelWorkerJob(CancelWorkerJobCommand::new(*expected_revision, &unit))
        }
        ReplayCommandDto::AssignWorkerToHex {
            expected_revision,
            unit_id,
        } => {
            unit = UnitId::new(unit_id.as_str()).map_err(display_error)?;
            PlayerCommand::AssignWorkerToHex(AssignWorkerToHexCommand::new(
                *expected_revision,
                &unit,
            ))
        }
        ReplayCommandDto::CancelWorkerAssignment {
            expected_revision,
            unit_id,
        } => {
            unit = UnitId::new(unit_id.as_str()).map_err(display_error)?;
            PlayerCommand::CancelWorkerAssignment(CancelWorkerAssignmentCommand::new(
                *expected_revision,
                &unit,
            ))
        }
        ReplayCommandDto::BuildRoad {
            expected_revision,
            unit_id,
            destination,
            bypass,
            report_stop,
            repair,
        } => {
            unit = UnitId::new(unit_id.as_str()).map_err(display_error)?;
            let city = destination
                .as_deref()
                .map(aonw_domain::CityId::new)
                .transpose()
                .map_err(display_error)?;
            road = RoadDestination::decode(city, *bypass, *report_stop, *repair)
                .map_err(display_error)?;
            PlayerCommand::BuildRoad(RoadDestination::command(
                road.as_ref(),
                *expected_revision,
                &unit,
            ))
        }
        ReplayCommandDto::AutomateWorker {
            expected_revision,
            unit_id,
        } => {
            unit = UnitId::new(unit_id.as_str()).map_err(display_error)?;
            PlayerCommand::AutomateWorker(AutomateWorkerCommand::new(*expected_revision, &unit))
        }
        _ => unreachable!("worker dispatcher received another command family"),
    };
    GameEngine::apply_player_owned(state, context, command).map_err(display_error)
}

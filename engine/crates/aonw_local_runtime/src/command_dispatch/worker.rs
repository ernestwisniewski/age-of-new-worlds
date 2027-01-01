use aonw_contracts::{CoordinateDto, ReplayCommandDto, ReplayRecordDto};
use aonw_domain::{CityId, FieldImprovementKind, HexCoord, UnitId};
use aonw_engine::{
    AssignWorkerToHexCommand, AutomateWorkerCommand, BuildRoadCommand,
    CancelWorkerAssignmentCommand, CancelWorkerJobCommand, ConfirmWorkerImprovementCommand,
    PlayerCommand, SelectWorkerImprovementCommand,
};

use super::{CommandResult, dispatch_player};
use crate::RuntimeError;
use crate::session::Session;

/// Current revision-bound improvement selection or confirmation.
#[derive(Clone, Debug, Eq, Hash, PartialEq)]
pub struct WorkerImprovementRequest {
    /// Expected canonical revision.
    pub expected_revision: u64,
    /// Worker receiving the command.
    pub unit_id: UnitId,
    /// Explicit improvement; confirmation may use matching pending state.
    pub improvement: Option<FieldImprovementKind>,
}

/// Current revision-bound worker command without an additional payload.
#[derive(Clone, Debug, Eq, Hash, PartialEq)]
pub struct WorkerUnitRequest {
    /// Expected canonical revision.
    pub expected_revision: u64,
    /// Worker receiving the command.
    pub unit_id: UnitId,
}

#[derive(Clone, Debug)]
pub(crate) struct RoadDestination {
    city: CityId,
    bypass: Option<HexCoord>,
    report_stop: bool,
}

impl RoadDestination {
    pub(crate) fn decode(
        city: Option<CityId>,
        bypass: Option<CoordinateDto>,
        report_stop: bool,
    ) -> Result<Option<Self>, &'static str> {
        if report_stop && bypass.is_none() {
            return Err("only a bypass can report a stop");
        }
        if let Some(site) = bypass {
            if city.is_none() {
                return Err("road bypass requires a destination");
            }
            if site.col < 0 || site.row < 0 {
                return Err("negative road bypass coordinate");
            }
        }
        Ok(city.map(|city| Self {
            city,
            report_stop,
            bypass: bypass.map(|site| HexCoord::new(site.col, site.row)),
        }))
    }
}

#[derive(Clone, Copy, Debug)]
pub(crate) enum RuntimeWorkerCommandKind<'a> {
    CancelJob,
    Assign,
    CancelAssignment,
    BuildRoad(Option<&'a RoadDestination>),
    Automate,
}

pub(crate) fn dispatch_select_worker_improvement(
    session: &mut Session,
    command: &WorkerImprovementRequest,
) -> Result<CommandResult, RuntimeError> {
    let improvement = command
        .improvement
        .expect("select worker improvement requires decoded improvement");
    dispatch_player(
        session,
        PlayerCommand::SelectWorkerImprovement(SelectWorkerImprovementCommand::new(
            command.expected_revision,
            &command.unit_id,
            improvement,
        )),
        ReplayRecordDto::Player {
            command: ReplayCommandDto::SelectWorkerImprovement {
                expected_revision: command.expected_revision,
                unit_id: command.unit_id.as_str().to_owned(),
                improvement: aonw_contract_mapping::encode_improvement(improvement),
            },
        },
    )
}

pub(crate) fn dispatch_confirm_worker_improvement(
    session: &mut Session,
    command: &WorkerImprovementRequest,
) -> Result<CommandResult, RuntimeError> {
    dispatch_player(
        session,
        PlayerCommand::ConfirmWorkerImprovement(ConfirmWorkerImprovementCommand::new(
            command.expected_revision,
            &command.unit_id,
            command.improvement,
        )),
        ReplayRecordDto::Player {
            command: ReplayCommandDto::ConfirmWorkerImprovement {
                expected_revision: command.expected_revision,
                unit_id: command.unit_id.as_str().to_owned(),
                improvement: command
                    .improvement
                    .map(aonw_contract_mapping::encode_improvement),
            },
        },
    )
}

pub(crate) fn dispatch_worker_unit(
    session: &mut Session,
    command: &WorkerUnitRequest,
    kind: RuntimeWorkerCommandKind<'_>,
) -> Result<CommandResult, RuntimeError> {
    let expected_revision = command.expected_revision;
    let unit_id = command.unit_id.as_str().to_owned();
    let (player, replay) = match kind {
        RuntimeWorkerCommandKind::CancelJob => (
            PlayerCommand::CancelWorkerJob(CancelWorkerJobCommand::new(
                expected_revision,
                &command.unit_id,
            )),
            ReplayCommandDto::CancelWorkerJob {
                expected_revision,
                unit_id,
            },
        ),
        RuntimeWorkerCommandKind::Assign => (
            PlayerCommand::AssignWorkerToHex(AssignWorkerToHexCommand::new(
                expected_revision,
                &command.unit_id,
            )),
            ReplayCommandDto::AssignWorkerToHex {
                expected_revision,
                unit_id,
            },
        ),
        RuntimeWorkerCommandKind::CancelAssignment => (
            PlayerCommand::CancelWorkerAssignment(CancelWorkerAssignmentCommand::new(
                expected_revision,
                &command.unit_id,
            )),
            ReplayCommandDto::CancelWorkerAssignment {
                expected_revision,
                unit_id,
            },
        ),
        RuntimeWorkerCommandKind::BuildRoad(destination) => (
            PlayerCommand::BuildRoad(match destination {
                Some(RoadDestination {
                    city,
                    bypass: Some(site),
                    report_stop,
                }) => {
                    let road =
                        BuildRoadCommand::bypass(expected_revision, &command.unit_id, city, *site);
                    if *report_stop {
                        road.with_stop_report()
                    } else {
                        road
                    }
                }
                Some(RoadDestination {
                    city, bypass: None, ..
                }) => BuildRoadCommand::to_city(expected_revision, &command.unit_id, city),
                None => BuildRoadCommand::new(expected_revision, &command.unit_id),
            }),
            ReplayCommandDto::BuildRoad {
                expected_revision,
                unit_id,
                report_stop: destination.is_some_and(|order| order.report_stop),
                destination: destination.map(|order| order.city.as_str().to_owned()),
                bypass: destination
                    .and_then(|order| order.bypass)
                    .map(|site| CoordinateDto {
                        col: site.col(),
                        row: site.row(),
                    }),
            },
        ),
        RuntimeWorkerCommandKind::Automate => (
            PlayerCommand::AutomateWorker(AutomateWorkerCommand::new(
                expected_revision,
                &command.unit_id,
            )),
            ReplayCommandDto::AutomateWorker {
                expected_revision,
                unit_id,
            },
        ),
    };
    dispatch_player(session, player, ReplayRecordDto::Player { command: replay })
}

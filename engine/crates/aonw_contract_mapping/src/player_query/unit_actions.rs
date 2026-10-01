use aonw_contracts::{
    CombatTargetDto, CoordinateDto,
    client::{
        ActiveUnitOrderDto, ActiveUnitOrderKindDto, ClientQueryResultDto, QueuedUnitMoveDto,
        UnitAttackOptionsDto, UnitAttackTargetDto, UnitOrderCancelCommandDto,
    },
};
use aonw_engine::{
    ActiveUnitOrder, ActiveUnitOrderKind, UnitActionOptions, UnitOrderCancelCommand,
};
use aonw_projection::SessionStamp;

use crate::{encode_client_stamp, encode_command_rejection};

/// Encodes selected-unit routine capabilities for local and online clients.
#[must_use]
pub fn encode_unit_action_options(
    stamp: SessionStamp,
    value: &UnitActionOptions,
) -> ClientQueryResultDto {
    ClientQueryResultDto::UnitActionOptions {
        stamp: encode_client_stamp(stamp),
        unit_id: value.unit_id.as_str().to_owned(),
        attack: UnitAttackOptionsDto {
            supports_attack: value.attack.supports_attack,
            can_start_targeting: value.attack.can_start_targeting,
            rejection_code: value.attack.rejection_code.map(encode_command_rejection),
            targets: value
                .attack
                .targets
                .iter()
                .map(|target| UnitAttackTargetDto {
                    coordinate: CoordinateDto {
                        col: target.coordinate.col(),
                        row: target.coordinate.row(),
                    },
                    target: match &target.target {
                        aonw_engine::CombatTarget::Unit(id) => CombatTargetDto::Unit {
                            unit_id: id.as_str().to_owned(),
                        },
                        aonw_engine::CombatTarget::City(id) => CombatTargetDto::City {
                            city_id: id.as_str().to_owned(),
                        },
                    },
                })
                .collect(),
        },
        can_fortify: value.can_fortify,
        can_skip: value.can_skip,
        can_cancel: value.can_cancel,
        can_heal: value.can_heal,
        active_order: value.active_order.as_ref().map(encode_active_order),
        queued_move: value
            .queued_move
            .as_ref()
            .map(|movement| QueuedUnitMoveDto {
                future_turns: movement.future_turns,
            }),
        fortify_rejection_code: value.fortify_rejection_code.map(encode_command_rejection),
        skip_rejection_code: value.skip_rejection_code.map(encode_command_rejection),
        cancel_rejection_code: value.cancel_rejection_code.map(encode_command_rejection),
        is_turn_skipped: value.is_turn_skipped,
        has_cancelable_order: value.has_cancelable_order,
        movement_units: value.movement_units,
        maximum_movement_units: value.maximum_movement_units,
        movement_units_per_point: value.movement_units_per_point,
    }
}

fn encode_active_order(value: &ActiveUnitOrder) -> ActiveUnitOrderDto {
    ActiveUnitOrderDto {
        kind: match value.kind {
            ActiveUnitOrderKind::Founding => ActiveUnitOrderKindDto::Founding,
            ActiveUnitOrderKind::AutoExplore => ActiveUnitOrderKindDto::AutoExplore,
            ActiveUnitOrderKind::AutoWork => ActiveUnitOrderKindDto::AutoWork,
            ActiveUnitOrderKind::WorkerJob => ActiveUnitOrderKindDto::WorkerJob,
            ActiveUnitOrderKind::WorkerAssignment => ActiveUnitOrderKindDto::WorkerAssignment,
            ActiveUnitOrderKind::Excavation => ActiveUnitOrderKindDto::Excavation,
            ActiveUnitOrderKind::Healing => ActiveUnitOrderKindDto::Healing,
            ActiveUnitOrderKind::Fortification => ActiveUnitOrderKindDto::Fortification,
            ActiveUnitOrderKind::Other => ActiveUnitOrderKindDto::Other,
        },
        cancel_command: match value.cancel_command {
            UnitOrderCancelCommand::UnitCancel => UnitOrderCancelCommandDto::UnitCancel,
            UnitOrderCancelCommand::WorkerJobCancel => UnitOrderCancelCommandDto::WorkerJobCancel,
            UnitOrderCancelCommand::WorkerAssignmentCancel => {
                UnitOrderCancelCommandDto::WorkerAssignmentCancel
            }
        },
        cancellation_rejection_code: value
            .cancellation_rejection_code
            .map(encode_command_rejection),
    }
}

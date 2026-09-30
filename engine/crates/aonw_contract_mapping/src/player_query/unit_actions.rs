use aonw_contracts::client::ClientQueryResultDto;
use aonw_engine::UnitActionOptions;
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
        can_fortify: value.can_fortify,
        can_skip: value.can_skip,
        can_cancel: value.can_cancel,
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

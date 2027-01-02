use aonw_contract_mapping::{
    encode_client_event, encode_command_rejection, encode_player_view_patch,
    encode_recipient_evidence,
};
use aonw_contracts::client::{
    ClientCommandOutcomeDto, ClientCommandResultDto, ClientResponseBodyDto,
};

use crate::CommandResult;

mod capability;
mod map_view;
mod query;
mod simple;
#[cfg(test)]
mod tests;

pub(super) use aonw_contract_mapping::{
    encode_client_stamp as stamp, encode_player_view_snapshot as snapshot,
};
pub(super) use capability::capabilities;
pub(super) use map_view::map;
#[cfg(test)]
use map_view::{objective_type, resource, terrain};
pub(super) use query::query_result;
#[cfg(test)]
use query::{merchant_destination, movement_metrics};
pub(super) use simple::replay_verification;

pub(super) fn replay_frame(value: &crate::ReplayFrame) -> ClientResponseBodyDto {
    ClientResponseBodyDto::ReplayFrame {
        position: value.position,
        entry_count: value.entry_count,
        recipient_player_id: value.snapshot.recipient_player_id().as_str().to_owned(),
        snapshot: snapshot(&value.snapshot),
        command: value
            .command
            .as_ref()
            .map(|value| Box::new(command_result(value))),
    }
}

/// The projection-2 archive predates supply eligibility, stop messages and
/// private damage flags. Preserve its patch shape for both export and replay.
/// Live command responses and replay frames always use the current API.
pub(crate) fn replay_receipt(value: &CommandResult) -> ClientCommandResultDto {
    let mut receipt = command_result(value);
    for road in &mut receipt.view_patch.upserted_roads {
        road.owned_damage = false;
    }
    for unit in &mut receipt.view_patch.upserted_units {
        if let Some(details) = &mut unit.owned_details {
            details.needs_army_supply = false;
            details.supply_return_stop = None;
            details.bypass_stop = None;
            details.repair_stop = None;
            details.improvement_repair_stop = None;
        }
    }
    receipt
}

pub(crate) fn command_result(value: &CommandResult) -> ClientCommandResultDto {
    ClientCommandResultDto {
        stamp: stamp(value.stamp),
        outcome: value
            .rejection
            .map_or(ClientCommandOutcomeDto::Accepted, |code| {
                ClientCommandOutcomeDto::Rejected {
                    code: encode_command_rejection(code),
                }
            }),
        events: value
            .events
            .iter()
            .filter(|event| value.recipient_disclosure.allows_event(event))
            .map(encode_client_event)
            .collect(),
        evidence: value
            .evidence
            .as_ref()
            .and_then(|evidence| encode_recipient_evidence(evidence, &value.recipient_disclosure)),
        view_patch: encode_player_view_patch(&value.view_patch),
    }
}

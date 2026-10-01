use aonw_contract_mapping::decode_game_state;
use aonw_contracts::client::{ClientCommandOutcomeDto, ClientCommandResultDto};
use aonw_contracts::server::{
    MAX_SERVER_REPLAY_BATCH_STEPS, PlayerCommandServerRequestDto, ServerReplayBatchRequestDto,
    ServerReplayBatchResultDto, ServerReplayRecordDto, SystemCommandServerRequestDto,
};
use aonw_engine::ENGINE_BEHAVIOR_FINGERPRINT;

use crate::{
    PreparedServerWorld, ServerBoundaryError, apply_player_command_dto, apply_system_command_dto,
    project_server_state, require_api_version, validate_content_identity,
};

/// Replays a bounded journal slice through the authoritative command path.
///
/// Canonical output is exclusively for trusted server continuation. Only the
/// selected snapshot and command may be forwarded to the authenticated player.
///
/// # Errors
/// Fails atomically on incompatible content/behavior, invalid checkpoints,
/// unknown recipients, rejected/no-op commands, or any persisted evidence drift.
pub fn replay_server_batch_dto(
    world: &PreparedServerWorld,
    request: ServerReplayBatchRequestDto,
) -> Result<ServerReplayBatchResultDto, ServerBoundaryError> {
    require_api_version(request.api_version)?;
    validate_content_identity(world, &request.map_hash, &request.ruleset_hash)?;
    if request.behavior_fingerprint != ENGINE_BEHAVIOR_FINGERPRINT
        || request.steps.len() > MAX_SERVER_REPLAY_BATCH_STEPS
    {
        return Err(ServerBoundaryError::ReplayMismatch);
    }
    let state = decode_game_state(request.initial_state.clone())
        .map_err(|error| ServerBoundaryError::InvalidCanonicalState(error.to_string()))?;
    let activity_histories =
        crate::activity::ServerActivity::restore(request.activity_histories, &state, world)?
            .checkpoint();
    let projection = project_server_state(world, &state)?;
    if projection.stamp.state_digest != request.initial_state_digest {
        return Err(ServerBoundaryError::ReplayMismatch);
    }
    let recipient = projection
        .recipients
        .into_iter()
        .find(|recipient| recipient.recipient_player_id == request.recipient_player_id)
        .ok_or(ServerBoundaryError::ReplayMismatch)?;
    let mut result = ServerReplayBatchResultDto {
        state: request.initial_state,
        activity_histories,
        stamp: projection.stamp,
        final_event_offset: request.initial_event_offset,
        recipient_player_id: request.recipient_player_id,
        snapshot: recipient.snapshot,
        command: None,
    };
    for step in request.steps {
        if result.stamp.revision.checked_add(1) != Some(step.revision)
            || step.initial_event_offset != result.final_event_offset
        {
            return Err(ServerBoundaryError::ReplayMismatch);
        }
        let applied = match step.record {
            ServerReplayRecordDto::Player {
                actor_player_id,
                command,
            } => apply_player_command_dto(
                world.clone(),
                PlayerCommandServerRequestDto {
                    api_version: request.api_version,
                    behavior_fingerprint: Some(request.behavior_fingerprint.clone()),
                    authenticated_actor_player_id: actor_player_id,
                    command,
                    initial_event_offset: result.final_event_offset,
                    map_hash: request.map_hash.clone(),
                    ruleset_hash: request.ruleset_hash.clone(),
                    state: result.state,
                    activity_histories: result.activity_histories,
                },
            )?,
            ServerReplayRecordDto::System { command } => apply_system_command_dto(
                world.clone(),
                SystemCommandServerRequestDto {
                    api_version: request.api_version,
                    behavior_fingerprint: Some(request.behavior_fingerprint.clone()),
                    command,
                    initial_event_offset: result.final_event_offset,
                    map_hash: request.map_hash.clone(),
                    ruleset_hash: request.ruleset_hash.clone(),
                    state: result.state,
                    activity_histories: result.activity_histories,
                },
            )?,
        };
        if applied.rejection.is_some()
            || applied.stamp.revision != step.revision
            || applied.stamp.state_digest != step.state_digest
            || applied.initial_event_offset != step.initial_event_offset
            || applied.final_event_offset != step.final_event_offset
        {
            return Err(ServerBoundaryError::ReplayMismatch);
        }
        result = retain_verified_result(result.recipient_player_id, applied)?;
    }
    Ok(result)
}

fn retain_verified_result(
    recipient_player_id: String,
    applied: aonw_contracts::server::ServerCommandResultDto,
) -> Result<ServerReplayBatchResultDto, ServerBoundaryError> {
    let mut selected = None;
    let mut activity_histories = Vec::with_capacity(applied.recipients.len());
    for recipient in applied.recipients {
        activity_histories.push(recipient.activity_history);
        if recipient.recipient_player_id == recipient_player_id {
            selected = Some((
                recipient.snapshot,
                recipient.events,
                recipient.evidence,
                recipient.patch,
            ));
        }
    }
    let (snapshot, events, evidence, patch) =
        selected.ok_or(ServerBoundaryError::ReplayMismatch)?;
    let command = Some(ClientCommandResultDto {
        stamp: applied.stamp.clone(),
        outcome: ClientCommandOutcomeDto::Accepted,
        events,
        evidence,
        view_patch: patch,
    });
    Ok(ServerReplayBatchResultDto {
        state: applied.state,
        stamp: applied.stamp,
        final_event_offset: applied.final_event_offset,
        recipient_player_id,
        snapshot,
        command,
        activity_histories,
    })
}

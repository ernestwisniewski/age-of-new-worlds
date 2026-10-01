use aonw_contract_mapping::decode_game_state;
use aonw_contracts::ReplaySystemCommandDto;
use aonw_contracts::server::PrepareTurnTimeoutRequestDto;
use aonw_domain::UtcTimestamp;
use aonw_engine::GameEngine;

use crate::{
    PreparedServerWorld, ServerBoundaryError, require_api_version, require_behavior_fingerprint,
    validate_content_identity, validate_state,
};

/// Prepares a trusted timeout command without projecting players or applying it.
///
/// The scheduler still owns its deadline and persistence transaction. The
/// resulting existing replay command records the exact engine-selected scope.
///
/// # Errors
///
/// Rejects incompatible content, invalid checkpoints/timestamps or stale revisions.
pub fn prepare_turn_timeout_dto(
    world: &PreparedServerWorld,
    request: PrepareTurnTimeoutRequestDto,
) -> Result<Option<ReplaySystemCommandDto>, ServerBoundaryError> {
    require_api_version(request.api_version)?;
    validate_content_identity(world, &request.map_hash, &request.ruleset_hash)?;
    require_behavior_fingerprint(request.behavior_fingerprint.as_deref())?;
    let state = decode_game_state(request.state)
        .map_err(|error| ServerBoundaryError::InvalidCanonicalState(error.to_string()))?;
    validate_state(&state, world).map_err(ServerBoundaryError::Host)?;
    UtcTimestamp::new(request.next_turn_started_at.clone())
        .map_err(|error| ServerBoundaryError::InvalidSystemCommand(error.to_string()))?;
    let scope = GameEngine::timed_out_turn_scope(&state, request.expected_revision)
        .map_err(|error| ServerBoundaryError::InvalidSystemCommand(format!("{error:?}")))?;
    Ok(
        scope.map(|scope| ReplaySystemCommandDto::FinalizeTimedOutTurn {
            expected_revision: request.expected_revision,
            player_ids: scope.player_ids().iter().map(ToString::to_string).collect(),
            skipped_player_ids: scope
                .skipped_player_ids()
                .iter()
                .map(ToString::to_string)
                .collect(),
            next_turn_started_at: Some(request.next_turn_started_at),
        }),
    )
}

use aonw_contract_mapping::{
    ActivityQuery, activity_query_error_code, decode_activity_history, query_activity,
};
use aonw_contracts::activity::ActivityHistoryDto;
use aonw_contracts::server::ServerPlayerQueryOutcomeDto;
use aonw_domain::{GameState, PlayerId};
use aonw_engine::GameEngine;
use aonw_projection::SessionStamp;
use aonw_projection::activity::history::ActivityHistory;

use crate::{
    PreparedServerWorld, ServerBoundaryError, ServerHostError, query_failure, validate_state,
};

pub(crate) fn execute(
    world: &PreparedServerWorld,
    state: &GameState,
    actor: &PlayerId,
    archive: Option<ActivityHistoryDto>,
    query: ActivityQuery,
) -> Result<ServerPlayerQueryOutcomeDto, ServerBoundaryError> {
    validate_state(state, world).map_err(ServerBoundaryError::Host)?;
    if !state.match_lifecycle().identity().contains(actor) {
        return Err(ServerBoundaryError::Host(
            ServerHostError::UnknownAuthenticatedActor(actor.clone()),
        ));
    }
    let stamp = SessionStamp {
        revision: state.revision(),
        state_digest: GameEngine::state_digest(state),
        map_hash: world.map_hash(),
        ruleset_hash: world.ruleset_hash(),
    };
    let history = match archive {
        Some(archive) => decode_activity_history(archive, actor, stamp, state)
            .map_err(ServerBoundaryError::Activity)?,
        None => ActivityHistory::new(actor.clone(), stamp),
    };
    Ok(
        match query_activity(&history, actor, stamp, state.turn(), query) {
            Ok(result) => ServerPlayerQueryOutcomeDto::Success {
                result: Box::new(result),
            },
            Err(error) => query_failure(
                activity_query_error_code(error),
                format!("invalid activity query: {error:?}"),
            ),
        },
    )
}

use crate::session::Session;
use crate::{RuntimeError, RuntimeQueryResult};
use aonw_domain::PlayerId;
use aonw_engine::{
    DiplomacyHistoryQuery, GameEngine, GameQuery, MovementSearchWorkspace, QueryResult,
};

/// Recipient's bounded bilateral history request.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct DiplomacyHistoryRequest {
    pub expected_revision: u64,
    pub counterpart_player_id: PlayerId,
    pub before_ordinal: Option<u64>,
}

pub(super) fn dispatch(
    session: &Session,
    request: &DiplomacyHistoryRequest,
    workspace: &mut MovementSearchWorkspace,
) -> Result<RuntimeQueryResult, RuntimeError> {
    let result = GameEngine::query_with_workspace(
        session.state(),
        session.context(),
        GameQuery::DiplomacyHistory(DiplomacyHistoryQuery::new(
            request.expected_revision,
            &request.counterpart_player_id,
            request.before_ordinal,
        )),
        workspace,
    )
    .map_err(RuntimeError::Query)?;
    let QueryResult::DiplomacyHistory(history) = result else {
        unreachable!("history query returns bilateral evidence")
    };
    Ok(RuntimeQueryResult::DiplomacyHistory {
        stamp: session.stamp(),
        history,
    })
}

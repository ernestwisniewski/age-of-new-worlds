use aonw_domain::UnitId;
use aonw_engine::{
    GameEngine, GameQuery, MovementSearchWorkspace, QueryResult, UnitActionOptionsQuery,
};

use super::RuntimeQueryResult;
use crate::{RuntimeError, session::Session};

/// Revision-bound routine action inspection for one controlled selected unit.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct UnitActionOptionsRequest {
    /// Revision observed by the client.
    pub expected_revision: u64,
    /// Recipient-owned unit to inspect.
    pub unit_id: UnitId,
}

pub(super) fn dispatch(
    session: &Session,
    request: &UnitActionOptionsRequest,
    workspace: &mut MovementSearchWorkspace,
) -> Result<RuntimeQueryResult, RuntimeError> {
    let result = GameEngine::query_with_workspace(
        session.state(),
        session.context(),
        GameQuery::UnitActionOptions(UnitActionOptionsQuery::new(
            request.expected_revision,
            &request.unit_id,
        )),
        workspace,
    )
    .map_err(RuntimeError::Query)?;
    let QueryResult::UnitActionOptions(options) = result else {
        unreachable!("routine unit query returns routine actions")
    };
    Ok(RuntimeQueryResult::UnitActionOptions {
        stamp: session.stamp(),
        options,
    })
}

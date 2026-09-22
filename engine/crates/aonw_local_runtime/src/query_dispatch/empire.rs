use crate::session::Session;
use crate::{RuntimeError, RuntimeQueryResult};
use aonw_engine::{
    EmpireOverviewQuery, GameEngine, GameQuery, MovementSearchWorkspace, QueryResult,
};

/// Current actor-owned empire-overview request.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct EmpireOverviewRequest {
    /// Expected canonical revision.
    pub expected_revision: u64,
}

pub(super) fn dispatch(
    session: &Session,
    request: EmpireOverviewRequest,
    workspace: &mut MovementSearchWorkspace,
) -> Result<RuntimeQueryResult, RuntimeError> {
    let result = GameEngine::query_with_workspace(
        session.state(),
        session.context(),
        GameQuery::EmpireOverview(EmpireOverviewQuery::new(request.expected_revision)),
        workspace,
    )
    .map_err(RuntimeError::Query)?;
    let QueryResult::EmpireOverview(overview) = result else {
        unreachable!("empire overview query returns the recipient census")
    };
    Ok(RuntimeQueryResult::EmpireOverview {
        stamp: session.stamp(),
        overview,
    })
}

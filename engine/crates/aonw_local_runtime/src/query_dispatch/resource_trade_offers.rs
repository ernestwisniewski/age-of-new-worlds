use crate::{RuntimeError, RuntimeQueryResult, session::Session};
use aonw_domain::PlayerId;
use aonw_engine::{
    GameEngine, GameQuery, MovementSearchWorkspace, QueryResult, ResourceTradeOffersQuery,
};

/// Offers for the session recipient and one known contact.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ResourceTradeOffersRequest {
    pub expected_revision: u64,
    pub counterpart_player_id: PlayerId,
}

pub(super) fn dispatch(
    session: &Session,
    request: &ResourceTradeOffersRequest,
    workspace: &mut MovementSearchWorkspace,
) -> Result<RuntimeQueryResult, RuntimeError> {
    let result = GameEngine::query_with_workspace(
        session.state(),
        session.context(),
        GameQuery::ResourceTradeOffers(ResourceTradeOffersQuery::new(
            request.expected_revision,
            &request.counterpart_player_id,
        )),
        workspace,
    )
    .map_err(RuntimeError::Query)?;
    let QueryResult::ResourceTradeOffers(offers) = result else {
        unreachable!("trade query returns resource offers")
    };
    Ok(RuntimeQueryResult::ResourceTradeOffers {
        stamp: session.stamp(),
        offers,
    })
}

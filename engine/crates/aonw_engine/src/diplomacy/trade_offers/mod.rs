mod model;
mod query;

pub use model::{ResourceExchangeOffer, ResourceTradeOffers, ResourceTradeOffersQuery};
pub use query::ResourceTradeOffersError;

impl crate::GameEngine {
    /// Inspects bounded trade choices for a known contact without exposing its inventory.
    /// Commands still validate actor control, current revision and submitted terms.
    ///
    /// # Errors
    /// Rejects stale revisions, unknown recipients/contacts and invalid resource accounting.
    pub fn resource_trade_offers(
        state: &aonw_domain::GameState,
        context: crate::EngineContext<'_>,
        query: ResourceTradeOffersQuery<'_>,
    ) -> Result<ResourceTradeOffers, ResourceTradeOffersError> {
        query::offers(state, context.with_world(state), query)
    }
}

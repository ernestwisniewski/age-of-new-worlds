mod model;
mod query;

pub use model::{
    DIPLOMACY_HISTORY_PAGE_SIZE, DiplomacyHistory, DiplomacyHistoryPoint, DiplomacyHistoryQuery,
};
pub use query::DiplomacyHistoryError;

impl crate::GameEngine {
    /// Reads a bounded page of the recipient's own relationship with a known contact.
    ///
    /// # Errors
    /// Rejects stale revisions, unavailable contacts, invalid recipients and page cursors.
    pub fn diplomacy_history(
        state: &aonw_domain::GameState,
        context: crate::EngineContext<'_>,
        query: DiplomacyHistoryQuery<'_>,
    ) -> Result<DiplomacyHistory, DiplomacyHistoryError> {
        query::history(state, context, query)
    }
}

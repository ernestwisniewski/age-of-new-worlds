mod model;
mod query;
#[cfg(test)]
mod tests;

pub use model::{
    EmpireCitySummary, EmpireOverview, EmpireOverviewQuery, EmpireStatistics, EmpireUnitSummary,
};
pub use query::EmpireQueryError;

impl crate::GameEngine {
    /// Inspects only the recipient's units and cities without mutating the game.
    ///
    /// # Errors
    /// Rejects stale revisions, unknown recipients and invalid or overflowing economy data.
    pub fn empire_overview(
        state: &aonw_domain::GameState,
        context: crate::EngineContext<'_>,
        query: EmpireOverviewQuery,
    ) -> Result<EmpireOverview, EmpireQueryError> {
        query::overview(state, context, query)
    }
}

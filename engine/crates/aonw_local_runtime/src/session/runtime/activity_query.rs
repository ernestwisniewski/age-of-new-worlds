use aonw_contract_mapping::{ActivityQuery, query_activity};
use aonw_contracts::client::ClientQueryResultDto;

use super::LocalRuntime;
use crate::RuntimeError;

impl LocalRuntime {
    /// Reads the current recipient's auxiliary page or timeline without changing canonical state.
    ///
    /// # Errors
    /// Rejects a missing session, stale identity or an invalid exclusive cursor.
    pub fn query_activity(
        &self,
        query: ActivityQuery,
    ) -> Result<ClientQueryResultDto, RuntimeError> {
        let session = self.session_ref()?;
        let history = self.activity_history(session.stamp().revision.get())?;
        query_activity(
            history,
            session.actor(),
            session.stamp(),
            session.state().turn(),
            query,
        )
        .map_err(RuntimeError::ActivityHistory)
    }
}

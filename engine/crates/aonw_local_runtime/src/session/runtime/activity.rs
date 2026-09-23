use aonw_contracts::activity::ActivityHistoryDto;
use aonw_contracts::client::ClientEventDto;
use aonw_projection::activity::history::ActivityHistory;

use super::LocalRuntime;
use crate::{PersistenceError, RuntimeError};

impl LocalRuntime {
    /// Returns only the current recipient's retained activity at the requested revision.
    ///
    /// # Errors
    /// Rejects stale revisions, missing sessions and simulation runtimes without journals.
    pub fn activity_history(
        &self,
        expected_revision: u64,
    ) -> Result<&ActivityHistory<ClientEventDto>, RuntimeError> {
        let session = self.session_ref()?;
        if session.stamp().revision.get() != expected_revision {
            return Err(RuntimeError::ActivityHistory(
                aonw_projection::activity::history::ActivityHistoryError::StampMismatch,
            ));
        }
        session
            .activity_history(session.actor())
            .ok_or(RuntimeError::ActivityUnavailable)
    }

    pub(crate) fn restore_activity_checkpoint(
        &mut self,
        values: Vec<ActivityHistoryDto>,
    ) -> Result<(), PersistenceError> {
        let session = self.session_mut().map_err(PersistenceError::Runtime)?;
        session.restore_activity(values)?;
        session.reset_replay_checkpoint();
        Ok(())
    }
}

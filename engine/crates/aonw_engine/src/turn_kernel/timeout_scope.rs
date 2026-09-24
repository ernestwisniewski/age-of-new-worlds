use aonw_domain::{GameState, PlayerId, TurnMode};

use crate::{CommandRejectionCode, GameEngine};

use super::support::ordered_submission_scope;

/// Canonically ordered participants settled after a trusted host deadline.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct TimedOutTurnScope {
    player_ids: Vec<PlayerId>,
    skipped_player_ids: Vec<PlayerId>,
}

impl TimedOutTurnScope {
    /// All active participants required by the current simultaneous turn.
    #[must_use]
    pub fn player_ids(&self) -> &[PlayerId] {
        &self.player_ids
    }

    /// Required participants who have not submitted their turn.
    #[must_use]
    pub fn skipped_player_ids(&self) -> &[PlayerId] {
        &self.skipped_player_ids
    }
}

impl GameEngine {
    /// Prepares the same participant scope used by normal turn submission.
    ///
    /// The host owns wall-clock deadlines. This read only selects canonical
    /// participants; it never changes readiness, revision or game state.
    /// Terminal, sequential and fully submitted turns have no timeout work.
    ///
    /// # Errors
    ///
    /// Rejects a revision that no longer identifies the supplied checkpoint.
    pub fn timed_out_turn_scope(
        state: &GameState,
        expected_revision: u64,
    ) -> Result<Option<TimedOutTurnScope>, CommandRejectionCode> {
        if state.revision().get() != expected_revision {
            return Err(CommandRejectionCode::StaleRevision);
        }
        if state.outcome().is_terminal()
            || state.match_lifecycle().identity().turn_mode() != TurnMode::Simultaneous
        {
            return Ok(None);
        }
        let player_ids = ordered_submission_scope(state);
        let submitted = state.match_lifecycle().turn().submitted_player_ids();
        let skipped_player_ids: Vec<_> = player_ids
            .iter()
            .filter(|player| !submitted.contains(*player))
            .cloned()
            .collect();
        Ok(
            (!skipped_player_ids.is_empty()).then_some(TimedOutTurnScope {
                player_ids,
                skipped_player_ids,
            }),
        )
    }
}

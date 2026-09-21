use crate::{ActorHandoffError, LocalRuntime};
use aonw_domain::{GameMode, PlayerId, PlayerTurnState};

impl LocalRuntime {
    /// Returns the next active local participant in canonical roster order.
    ///
    /// Re-query after each AI turn: turn completion can reset the round or end the match.
    /// This operation never changes the recipient or discloses another player's projection.
    ///
    /// # Errors
    /// Returns an error for an invalid session, game mode, or roster identifier.
    pub fn next_local_participant(
        &self,
        after: &PlayerId,
    ) -> Result<Option<PlayerId>, ActorHandoffError> {
        if self.poisoned {
            return Err(ActorHandoffError::SessionPoisoned);
        }
        let session = self
            .session
            .as_ref()
            .ok_or(ActorHandoffError::SessionNotOpen)?;
        let state = session.state();
        let lifecycle = state.match_lifecycle();
        let identity = lifecycle.identity();
        if identity.game_mode() != GameMode::HotSeat {
            return Err(ActorHandoffError::NotHotSeat);
        }
        let participants = identity.participants();
        let start = participants
            .iter()
            .position(|participant| participant.id() == after)
            .ok_or_else(|| ActorHandoffError::UnknownPlayer(after.clone()))?;
        if state.outcome().is_terminal() {
            return Ok(None);
        }
        let turn = lifecycle.turn();
        Ok((1..=participants.len())
            .map(|offset| participants[(start + offset) % participants.len()].id())
            .find(|player| {
                !turn.is_removed(player)
                    && !turn.submitted_player_ids().contains(*player)
                    && turn.turn_states_by_player_id().get(*player)
                        == Some(&PlayerTurnState::Active)
            })
            .cloned())
    }
}

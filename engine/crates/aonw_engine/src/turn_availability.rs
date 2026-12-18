use aonw_domain::{GameState, PlayerId, PlayerTurnState};

/// Whether the actor has an active, unsubmitted turn in an ongoing match.
///
/// Pending interactions do not change the actor's lifecycle eligibility.
#[must_use]
pub fn end_turn_eligible(state: &GameState, actor: &PlayerId) -> bool {
    !state.outcome().is_terminal()
        && state
            .match_lifecycle()
            .turn()
            .turn_states_by_player_id()
            .get(actor)
            == Some(&PlayerTurnState::Active)
        && crate::application::player_action_lifecycle_rejection(state, actor, true).is_none()
}

use aonw_domain::{GameState, PendingInteraction, PlayerId, PlayerTurnState};

/// Whether a recipient may offer end turn without abandoning an open workflow.
///
/// This is a presentation policy; commands retain their independent lifecycle validation.
#[must_use]
pub fn can_offer_end_turn(state: &GameState, actor: &PlayerId) -> bool {
    if state.outcome().is_terminal()
        || state
            .match_lifecycle()
            .turn()
            .turn_states_by_player_id()
            .get(actor)
            != Some(&PlayerTurnState::Active)
        || crate::application::player_action_lifecycle_rejection(state, actor, true).is_some()
    {
        return false;
    }
    state.interaction().pending().is_none_or(|pending| {
        pending.owner_player_id() != actor
            || matches!(pending, PendingInteraction::UnitTurnSkip { .. })
    })
}

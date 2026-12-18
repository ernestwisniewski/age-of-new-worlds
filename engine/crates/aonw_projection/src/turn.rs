use aonw_domain::{GameState, PlayerId, PlayerTurnState};

/// Recipient-safe turn state without per-opponent readiness identities.
#[derive(Clone, Copy, Debug, Default, Eq, PartialEq)]
pub struct PlayerTurnLifecycleView {
    own_state: Option<PlayerTurnState>,
    own_submitted: bool,
    can_end_turn: bool,
    required_submission_count: u32,
    submitted_count: u32,
}

impl PlayerTurnLifecycleView {
    pub(crate) fn new(state: &GameState, actor: &PlayerId) -> Self {
        let turn = state.match_lifecycle().turn();
        let required = turn.required_submission_player_ids();
        let required_submission_count = if required.is_empty() {
            state
                .match_lifecycle()
                .identity()
                .participants()
                .iter()
                .filter(|participant| !turn.kicked_player_ids().contains(participant.id()))
                .count()
        } else {
            required.len()
        };
        let submitted_count = turn
            .submitted_player_ids()
            .iter()
            .filter(|player| required.is_empty() || required.contains(*player))
            .count();
        Self {
            own_state: turn.turn_states_by_player_id().get(actor).copied(),
            own_submitted: turn.submitted_player_ids().contains(actor),
            can_end_turn: aonw_engine::end_turn_eligible(state, actor),
            required_submission_count: u32::try_from(required_submission_count).unwrap_or(u32::MAX),
            submitted_count: u32::try_from(submitted_count).unwrap_or(u32::MAX),
        }
    }

    /// Returns the recipient's lifecycle eligibility to end the current turn.
    #[must_use]
    pub const fn can_end_turn(self) -> bool {
        self.can_end_turn
    }

    /// Returns the recipient's own lifecycle status.
    #[must_use]
    pub const fn own_state(self) -> Option<PlayerTurnState> {
        self.own_state
    }

    /// Returns whether the recipient submitted.
    #[must_use]
    pub const fn own_submitted(self) -> bool {
        self.own_submitted
    }

    /// Returns the required submission count.
    #[must_use]
    pub const fn required_submission_count(self) -> u32 {
        self.required_submission_count
    }

    /// Returns the received required-submission count.
    #[must_use]
    pub const fn submitted_count(self) -> u32 {
        self.submitted_count
    }
}

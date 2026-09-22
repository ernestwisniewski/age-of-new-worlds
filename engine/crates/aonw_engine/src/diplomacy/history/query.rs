use aonw_domain::{GameState, PlayerPair};

use super::{
    DIPLOMACY_HISTORY_PAGE_SIZE, DiplomacyHistory, DiplomacyHistoryPoint, DiplomacyHistoryQuery,
};
use crate::EngineContext;

/// Normal rejection of a bilateral history inspection.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum DiplomacyHistoryError {
    StaleRevision,
    PlayerNotInMatch,
    ContactUnavailable,
    InvalidCursor,
    InvalidTimeline,
}

impl DiplomacyHistoryError {
    /// Stable client error code, independent of host transport.
    #[must_use]
    pub const fn code(self) -> &'static str {
        match self {
            Self::StaleRevision => "stale_revision",
            Self::PlayerNotInMatch => "diplomacy_history_player_not_in_match",
            Self::ContactUnavailable => "diplomacy_history_contact_unavailable",
            Self::InvalidCursor => "diplomacy_history_invalid_cursor",
            Self::InvalidTimeline => "diplomacy_history_invalid_timeline",
        }
    }
}
impl core::fmt::Display for DiplomacyHistoryError {
    fn fmt(&self, formatter: &mut core::fmt::Formatter<'_>) -> core::fmt::Result {
        formatter.write_str(self.code())
    }
}
impl std::error::Error for DiplomacyHistoryError {}

pub(super) fn history(
    state: &GameState,
    context: EngineContext<'_>,
    query: DiplomacyHistoryQuery<'_>,
) -> Result<DiplomacyHistory, DiplomacyHistoryError> {
    if query.expected_revision != state.revision().get() {
        return Err(DiplomacyHistoryError::StaleRevision);
    }
    let actor = context.actor_player_id();
    if !state.match_lifecycle().identity().contains(actor) {
        return Err(DiplomacyHistoryError::PlayerNotInMatch);
    }
    let diplomacy = state.diplomacy();
    if !diplomacy.has_contact(actor, query.counterpart) {
        return Err(DiplomacyHistoryError::ContactUnavailable);
    }
    let pair = PlayerPair::new(actor.clone(), query.counterpart.clone())
        .ok_or(DiplomacyHistoryError::ContactUnavailable)?;
    let entries = diplomacy.score_history();
    // Canonical histories are sorted by pair, turn and source; unrelated entries
    // neither enter the result nor influence the pair-local pagination cursor.
    let first = entries.partition_point(|entry| entry.pair() < &pair);
    let end = entries.partition_point(|entry| entry.pair() <= &pair);
    let entries = &entries[first..end];
    if entries
        .last()
        .is_some_and(|entry| entry.turn() > state.turn())
    {
        return Err(DiplomacyHistoryError::InvalidTimeline);
    }
    let before = match query.before_ordinal {
        None => entries.len(),
        Some(value) => usize::try_from(value)
            .ok()
            .filter(|value| *value <= entries.len())
            .ok_or(DiplomacyHistoryError::InvalidCursor)?,
    };
    let start = before.saturating_sub(DIPLOMACY_HISTORY_PAGE_SIZE);
    Ok(DiplomacyHistory {
        revision: state.revision().get(),
        counterpart_player_id: query.counterpart.clone(),
        current_turn: state.turn(),
        current_score: diplomacy
            .relation_between(actor, query.counterpart)
            .map_or(0, aonw_domain::DiplomaticRelation::relation_score),
        earlier_cursor: if start == 0 {
            None
        } else {
            Some(u64::try_from(start).map_err(|_| DiplomacyHistoryError::InvalidCursor)?)
        },
        points: entries[start..before]
            .iter()
            .map(|entry| DiplomacyHistoryPoint {
                turn: entry.turn(),
                delta: entry.delta(),
                score_after: entry.score_after(),
                reason: entry.reason(),
            })
            .collect(),
    })
}

use aonw_domain::{DiplomaticScoreChangeReason, PlayerId};

/// Maximum chronological points returned in one history page.
pub const DIPLOMACY_HISTORY_PAGE_SIZE: usize = 128;

/// Recipient-scoped history of one known bilateral relationship.
#[derive(Clone, Copy, Debug)]
pub struct DiplomacyHistoryQuery<'query> {
    pub(super) expected_revision: u64,
    pub(super) counterpart: &'query PlayerId,
    pub(super) before_ordinal: Option<u64>,
}

impl<'query> DiplomacyHistoryQuery<'query> {
    /// Requests the latest page or entries preceding a previously returned ordinal.
    #[must_use]
    pub const fn new(
        expected_revision: u64,
        counterpart: &'query PlayerId,
        before_ordinal: Option<u64>,
    ) -> Self {
        Self {
            expected_revision,
            counterpart,
            before_ordinal,
        }
    }
}

/// A bounded view of the recipient's own diplomatic history.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct DiplomacyHistory {
    pub revision: u64,
    pub counterpart_player_id: PlayerId,
    pub current_turn: u32,
    /// Current effective score, including when no audit entry exists.
    pub current_score: i64,
    /// Exclusive ordinal for the preceding page, scoped to this player pair.
    pub earlier_cursor: Option<u64>,
    /// Canonically ordered points; several points may belong to the same turn.
    pub points: Box<[DiplomacyHistoryPoint]>,
}

/// Safe score evidence, without canonical source identifiers or unrelated pairs.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct DiplomacyHistoryPoint {
    pub turn: u32,
    pub delta: i64,
    pub score_after: i64,
    pub reason: DiplomaticScoreChangeReason,
}

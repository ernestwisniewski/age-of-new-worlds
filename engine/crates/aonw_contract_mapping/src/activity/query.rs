use aonw_contracts::client::{
    ActivityTimelinePointDto, ClientEventDto, ClientQueryDto, ClientQueryResultDto,
};
use aonw_domain::PlayerId;
use aonw_projection::SessionStamp;
use aonw_projection::activity::ActivityCategory;
use aonw_projection::activity::history::{ActivityHistory, ActivityHistoryError};

use super::{decode_activity_category, encode_activity_category, encode_activity_record};
use crate::encode_client_stamp;

/// Auxiliary reads executed against the host's recipient journal, not canonical gameplay.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum ActivityQuery {
    History {
        expected_revision: u64,
        before_sequence: Option<u64>,
        category: Option<ActivityCategory>,
    },
    Timeline {
        expected_revision: u64,
    },
}

impl ActivityQuery {
    /// Revision supplied by the client, independently checked against the journal stamp.
    #[must_use]
    pub const fn expected_revision(self) -> u64 {
        match self {
            Self::History {
                expected_revision, ..
            }
            | Self::Timeline { expected_revision } => expected_revision,
        }
    }
}

/// Separates auxiliary reads before the canonical query decoder is invoked.
#[must_use]
pub fn decode_activity_query(query: &ClientQueryDto) -> Option<ActivityQuery> {
    match query {
        ClientQueryDto::ActivityHistory {
            expected_revision,
            before_sequence,
            category,
        } => Some(ActivityQuery::History {
            expected_revision: *expected_revision,
            before_sequence: *before_sequence,
            category: category.map(decode_activity_category),
        }),
        ClientQueryDto::ActivityTimeline { expected_revision } => Some(ActivityQuery::Timeline {
            expected_revision: *expected_revision,
        }),
        _ => None,
    }
}

/// Maps engine-owned pages and turn counts for both local and authenticated online hosts.
///
/// # Errors
/// Rejects stale identity, another recipient or an invalid exclusive cursor.
pub fn query_activity(
    history: &ActivityHistory<ClientEventDto>,
    recipient: &PlayerId,
    expected: SessionStamp,
    current_turn: u32,
    query: ActivityQuery,
) -> Result<ClientQueryResultDto, ActivityHistoryError> {
    if query.expected_revision() != expected.revision.get() {
        return Err(ActivityHistoryError::StampMismatch);
    }
    match query {
        ActivityQuery::History {
            before_sequence,
            category,
            ..
        } => {
            let page = history.page(recipient, expected, before_sequence, category)?;
            Ok(ClientQueryResultDto::ActivityHistory {
                stamp: encode_client_stamp(expected),
                recipient_player_id: recipient.as_str().to_owned(),
                current_turn,
                started_at_revision: page.started_at_revision,
                truncated: page.truncated,
                category: category.map(encode_activity_category),
                next_before_sequence: page.next_before_sequence,
                entries: page
                    .entries
                    .into_iter()
                    .map(encode_activity_record)
                    .collect(),
            })
        }
        ActivityQuery::Timeline { .. } => {
            let points = history.timeline(recipient, expected)?;
            Ok(ClientQueryResultDto::ActivityTimeline {
                stamp: encode_client_stamp(expected),
                recipient_player_id: recipient.as_str().to_owned(),
                current_turn,
                started_at_revision: history.started_at_revision(),
                truncated: history.truncated(),
                points: points
                    .into_iter()
                    .map(|p| ActivityTimelinePointDto {
                        turn: p.turn,
                        combat: p.combat,
                        city: p.city,
                        diplomacy: p.diplomacy,
                        technology: p.technology,
                        other: p.other,
                    })
                    .collect(),
            })
        }
    }
}

/// Stable query rejection vocabulary shared by every host adapter.
#[must_use]
pub const fn activity_query_error_code(error: ActivityHistoryError) -> &'static str {
    match error {
        ActivityHistoryError::StampMismatch => "stale_revision",
        ActivityHistoryError::RecipientMismatch => "activity_recipient_mismatch",
        ActivityHistoryError::InvalidSequence => "invalid_activity_cursor",
        ActivityHistoryError::OrderMismatch
        | ActivityHistoryError::InvalidSubjects
        | ActivityHistoryError::SequenceOverflow => "activity_history_failed",
    }
}

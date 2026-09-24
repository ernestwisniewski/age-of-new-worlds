//! Restores auxiliary facts only after the host has verified the canonical checkpoint.

use aonw_contracts::activity::{
    ACTIVITY_HISTORY_FORMAT_VERSION, ActivityCategoryDto, ActivityHistoryDto, ActivityRecordDto,
};
use aonw_contracts::client::ClientEventDto;
use aonw_domain::{GameState, PlayerId};
use aonw_projection::SessionStamp;
use aonw_projection::activity::ActivityCategory;
use aonw_projection::activity::history::{
    ActivityHistory, ActivityHistoryError, ActivityRecord, ActivityRecordData,
};

use crate::encode_client_stamp;

mod query;
pub use query::{ActivityQuery, activity_query_error_code, decode_activity_query, query_activity};
mod subjects;
#[cfg(test)]
mod tests;

/// Invalid auxiliary history; it never changes the decoded canonical state.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum ActivityMappingError {
    /// Archive version or bounded collections are invalid.
    Contract,
    /// Archive recipient is not the authenticated checkpoint participant.
    Recipient,
    /// Archives omit or repeat a participant from the checkpoint roster.
    Recipients,
    /// Archive identity differs from the verified checkpoint.
    Stamp,
    /// Subject identifiers, owners, coordinates or names are invalid.
    Subject,
    /// An event is dated beyond the canonical checkpoint.
    Turn,
    /// History sequence or ordering invariants failed.
    History(ActivityHistoryError),
}

impl core::fmt::Display for ActivityMappingError {
    fn fmt(&self, formatter: &mut core::fmt::Formatter<'_>) -> core::fmt::Result {
        write!(formatter, "invalid activity history: {self:?}")
    }
}

impl std::error::Error for ActivityMappingError {}

/// Restores a complete recipient set, or starts recording when an older checkpoint has none.
///
/// # Errors
/// Rejects partial, repeated, foreign or invalid journals before returning any result.
pub fn decode_activity_histories(
    archives: Vec<ActivityHistoryDto>,
    stamp: SessionStamp,
    state: &GameState,
) -> Result<
    std::collections::BTreeMap<PlayerId, ActivityHistory<ClientEventDto>>,
    ActivityMappingError,
> {
    let participants = state.match_lifecycle().identity().participants();
    if archives.is_empty() {
        return Ok(participants
            .iter()
            .map(|p| (p.id().clone(), ActivityHistory::new(p.id().clone(), stamp)))
            .collect());
    }
    if archives.len() != participants.len() {
        return Err(ActivityMappingError::Recipients);
    }
    let mut histories = std::collections::BTreeMap::new();
    for archive in archives {
        let recipient = PlayerId::new(archive.recipient_player_id.clone())
            .map_err(|_| ActivityMappingError::Recipient)?;
        let history = decode_activity_history(archive, &recipient, stamp, state)?;
        if histories.insert(recipient, history).is_some() {
            return Err(ActivityMappingError::Recipients);
        }
    }
    Ok(histories)
}

/// Encodes an engine-generated journal without canonical world data.
#[must_use]
pub fn encode_activity_history(history: &ActivityHistory<ClientEventDto>) -> ActivityHistoryDto {
    ActivityHistoryDto {
        format_version: ACTIVITY_HISTORY_FORMAT_VERSION,
        recipient_player_id: history.recipient().as_str().to_owned(),
        stamp: encode_client_stamp(history.stamp()),
        started_at_revision: history.started_at_revision(),
        next_sequence: history.next_sequence(),
        entries: history.entries().map(encode_activity_record).collect(),
    }
}

/// Encodes one historical event for both persistence and paginated queries.
#[must_use]
pub fn encode_activity_record(entry: &ActivityRecord<ClientEventDto>) -> ActivityRecordDto {
    ActivityRecordDto {
        sequence: entry.sequence,
        revision: entry.revision,
        turn: entry.data.turn,
        category: encode_activity_category(entry.data.category),
        subjects: subjects::encode(&entry.data.subjects),
        event: entry.data.event.clone(),
    }
}

/// Restores bounded auxiliary data attached to an already verified checkpoint.
///
/// This validates identity and structure, not authenticity. Online hosts must
/// supply only their own engine-generated archives, never a client's journal.
///
/// # Errors
/// Rejects another recipient/world, malformed context, future turns and invalid ordering.
pub fn decode_activity_history(
    archive: ActivityHistoryDto,
    recipient: &PlayerId,
    stamp: SessionStamp,
    state: &GameState,
) -> Result<ActivityHistory<ClientEventDto>, ActivityMappingError> {
    archive
        .validate_bounds()
        .map_err(|_| ActivityMappingError::Contract)?;
    if archive.recipient_player_id != recipient.as_str()
        || !state.match_lifecycle().identity().contains(recipient)
    {
        return Err(ActivityMappingError::Recipient);
    }
    if archive.stamp != encode_client_stamp(stamp) || stamp.revision != state.revision() {
        return Err(ActivityMappingError::Stamp);
    }
    let entries = archive
        .entries
        .into_iter()
        .map(|entry| {
            if entry.turn > state.turn() {
                return Err(ActivityMappingError::Turn);
            }
            Ok(ActivityRecord {
                sequence: entry.sequence,
                revision: entry.revision,
                data: ActivityRecordData {
                    turn: entry.turn,
                    category: decode_activity_category(entry.category),
                    subjects: subjects::decode(entry.subjects, state)?,
                    event: entry.event,
                },
            })
        })
        .collect::<Result<Vec<_>, ActivityMappingError>>()?;
    ActivityHistory::restore(
        recipient.clone(),
        stamp,
        archive.started_at_revision,
        archive.next_sequence,
        entries,
    )
    .map_err(ActivityMappingError::History)
}

/// Converts the closed history category without recreating event classification.
#[must_use]
pub const fn encode_activity_category(value: ActivityCategory) -> ActivityCategoryDto {
    match value {
        ActivityCategory::Combat => ActivityCategoryDto::Combat,
        ActivityCategory::City => ActivityCategoryDto::City,
        ActivityCategory::Diplomacy => ActivityCategoryDto::Diplomacy,
        ActivityCategory::Technology => ActivityCategoryDto::Technology,
        ActivityCategory::Other => ActivityCategoryDto::Other,
    }
}

/// Converts a strict filter into the shared history query vocabulary.
#[must_use]
pub const fn decode_activity_category(value: ActivityCategoryDto) -> ActivityCategory {
    match value {
        ActivityCategoryDto::Combat => ActivityCategory::Combat,
        ActivityCategoryDto::City => ActivityCategory::City,
        ActivityCategoryDto::Diplomacy => ActivityCategory::Diplomacy,
        ActivityCategoryDto::Technology => ActivityCategory::Technology,
        ActivityCategoryDto::Other => ActivityCategory::Other,
    }
}

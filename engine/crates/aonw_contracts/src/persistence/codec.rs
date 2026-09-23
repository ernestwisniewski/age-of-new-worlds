use super::{
    MAX_REPLAY_ENTRY_COUNT, MAX_REPLAY_LOG_JSON_BYTES, MAX_REPLAY_SEGMENT_COUNT,
    MAX_SAVE_GAME_JSON_BYTES, PERSISTENCE_FORMAT_VERSION, PersistenceCodecError, ReplayLogDto,
    SaveGameDto,
};
use crate::bounded_json::{parse_bounded, serialize_bounded};

impl SaveGameDto {
    /// Parses a bounded strict save document.
    ///
    /// # Errors
    ///
    /// Returns an error for oversized or structurally invalid input.
    pub fn from_json(input: &str) -> Result<Self, PersistenceCodecError> {
        let save: Self = parse_bounded(input, MAX_SAVE_GAME_JSON_BYTES)?;
        validate_format_version(save.format_version)?;
        validate_histories(
            &save.activity_histories,
            save.state.match_identity.participants.len(),
        )?;
        Ok(save)
    }

    /// Serializes compact save JSON.
    ///
    /// # Errors
    ///
    /// Returns an error if serialization fails.
    pub fn to_json(&self) -> Result<String, PersistenceCodecError> {
        validate_format_version(self.format_version)?;
        validate_histories(
            &self.activity_histories,
            self.state.match_identity.participants.len(),
        )?;
        serialize_bounded(self, MAX_SAVE_GAME_JSON_BYTES)
    }
}

impl ReplayLogDto {
    /// Parses a bounded strict replay document.
    ///
    /// # Errors
    ///
    /// Returns an error for oversized, structurally invalid, or unbounded input.
    pub fn from_json(input: &str) -> Result<Self, PersistenceCodecError> {
        let replay: Self = parse_bounded(input, MAX_REPLAY_LOG_JSON_BYTES)?;
        validate_format_version(replay.format_version)?;
        replay.validate_bounds()?;
        Ok(replay)
    }

    /// Serializes compact replay JSON.
    ///
    /// # Errors
    ///
    /// Returns an error if serialization fails.
    pub fn to_json(&self) -> Result<String, PersistenceCodecError> {
        validate_format_version(self.format_version)?;
        self.validate_bounds()?;
        serialize_bounded(self, MAX_REPLAY_LOG_JSON_BYTES)
    }

    fn validate_bounds(&self) -> Result<(), PersistenceCodecError> {
        if self.segments.is_empty() {
            return Err(PersistenceCodecError::EmptyReplayArchive);
        }
        if self.segments.len() > MAX_REPLAY_SEGMENT_COUNT {
            return Err(PersistenceCodecError::TooManyReplaySegments {
                actual: self.segments.len(),
                maximum: MAX_REPLAY_SEGMENT_COUNT,
            });
        }
        for segment in &self.segments {
            validate_histories(
                &segment.initial_activity_histories,
                segment.initial_state.match_identity.participants.len(),
            )?;
            if segment.entries.len() > MAX_REPLAY_ENTRY_COUNT {
                return Err(PersistenceCodecError::TooManyReplayEntries {
                    actual: segment.entries.len(),
                    maximum: MAX_REPLAY_ENTRY_COUNT,
                });
            }
        }
        Ok(())
    }
}

fn validate_histories(
    values: &[crate::activity::ActivityHistoryDto],
    participants: usize,
) -> Result<(), PersistenceCodecError> {
    if values.len() > participants {
        return Err(PersistenceCodecError::InvalidActivityHistory);
    }
    for value in values {
        value.validate_bounds()?;
    }
    Ok(())
}

fn validate_format_version(found: u16) -> Result<(), PersistenceCodecError> {
    if found == 2 || found == PERSISTENCE_FORMAT_VERSION {
        Ok(())
    } else {
        Err(PersistenceCodecError::UnsupportedFormatVersion {
            found,
            supported: PERSISTENCE_FORMAT_VERSION,
        })
    }
}

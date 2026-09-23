//! Durable recipient history, separate from canonical gameplay and its digest.

use serde::{Deserialize, Serialize};

use crate::bounded_json::{parse_bounded, serialize_bounded_with_capacity};
use crate::client::{ClientEventDto, ClientSessionStampDto};
use crate::{CoordinateDto, PersistenceCodecError, UnitKindDto};

/// Maximum encoded auxiliary history for one participant.
pub const MAX_ACTIVITY_HISTORY_JSON_BYTES: usize = 4 * 1024 * 1024;
/// Current auxiliary archive schema, independent of canonical persistence.
pub const ACTIVITY_HISTORY_FORMAT_VERSION: u16 = 1;
/// Maximum milestones retained per participant.
pub const MAX_ACTIVITY_HISTORY_ENTRIES: usize = 2048;

/// Disjoint filters and timeline series selected by the engine.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum ActivityCategoryDto {
    Combat,
    City,
    Diplomacy,
    Technology,
    Other,
}

/// A unit's disclosed identity at the time of an event, including removed units.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ActivityUnitDto {
    pub id: String,
    pub owner_player_id: String,
    pub kind: UnitKindDto,
    pub name: String,
    pub coordinate: CoordinateDto,
}

/// A city's disclosed identity at the time of an event, including removed cities.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ActivityCityDto {
    pub id: String,
    pub owner_player_id: String,
    pub name: String,
    pub coordinate: CoordinateDto,
}

/// Compact event context without private orders, armies or economy.
#[allow(missing_docs)]
#[derive(Clone, Debug, Default, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ActivitySubjectsDto {
    pub units: Vec<ActivityUnitDto>,
    pub cities: Vec<ActivityCityDto>,
}

/// One milestone with a recipient-local sequence independent of undisclosed events.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ActivityRecordDto {
    pub sequence: u64,
    pub revision: u64,
    pub turn: u32,
    pub category: ActivityCategoryDto,
    pub subjects: ActivitySubjectsDto,
    pub event: ClientEventDto,
}

/// Bounded auxiliary checkpoint bound to a verified recipient and canonical stamp.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ActivityHistoryDto {
    pub format_version: u16,
    pub recipient_player_id: String,
    pub stamp: ClientSessionStampDto,
    pub started_at_revision: u64,
    pub next_sequence: u64,
    pub entries: Vec<ActivityRecordDto>,
}

impl ActivityHistoryDto {
    /// Parses strict, size-bounded JSON; semantic validation belongs to contract mapping.
    ///
    /// # Errors
    /// Rejects malformed JSON, unknown fields, unsupported versions and excessive collections.
    pub fn from_json(input: &str) -> Result<Self, PersistenceCodecError> {
        let value: Self = parse_bounded(input, MAX_ACTIVITY_HISTORY_JSON_BYTES)?;
        value.validate_bounds()?;
        Ok(value)
    }

    /// Serializes without allocating output beyond the archive byte boundary.
    ///
    /// # Errors
    /// Rejects unsupported versions, excessive collections and encoded payloads.
    pub fn to_json(&self) -> Result<String, PersistenceCodecError> {
        self.validate_bounds()?;
        serialize_bounded_with_capacity(self, MAX_ACTIVITY_HISTORY_JSON_BYTES, 4096)
    }

    /// Checks nested archives embedded in a save or replay checkpoint.
    ///
    /// # Errors
    /// Rejects an incompatible schema or excessive event/subject collections.
    pub fn validate_bounds(&self) -> Result<(), PersistenceCodecError> {
        if self.format_version != ACTIVITY_HISTORY_FORMAT_VERSION {
            return Err(PersistenceCodecError::UnsupportedFormatVersion {
                found: self.format_version,
                supported: ACTIVITY_HISTORY_FORMAT_VERSION,
            });
        }
        if self.entries.len() > MAX_ACTIVITY_HISTORY_ENTRIES
            || self
                .entries
                .iter()
                .any(|entry| entry.subjects.units.len() > 3 || entry.subjects.cities.len() > 1)
        {
            return Err(PersistenceCodecError::InvalidActivityHistory);
        }
        Ok(())
    }
}

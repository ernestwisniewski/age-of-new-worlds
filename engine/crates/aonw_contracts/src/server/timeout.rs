use serde::{Deserialize, Serialize};

use crate::GameStateDto;

/// Read-only preparation of a timeout command from a trusted locked checkpoint.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct PrepareTurnTimeoutRequestDto {
    /// Independently deployed server-host protocol version.
    pub api_version: u16,
    /// Stored behavior identity; explicit null identifies an historical unknown.
    #[serde(deserialize_with = "Option::deserialize")]
    pub behavior_fingerprint: Option<String>,
    /// Exact map identity stored with the match row.
    pub map_hash: String,
    /// Exact ruleset identity stored with the match row.
    pub ruleset_hash: String,
    /// Canonical state locked by the trusted scheduler transaction.
    pub state: GameStateDto,
    /// Revision locked by the trusted scheduler transaction.
    pub expected_revision: u64,
    /// UTC clock reading supplied by the trusted scheduler.
    pub next_turn_started_at: String,
}

impl PrepareTurnTimeoutRequestDto {
    /// Parses one bounded strict request without caller-supplied participant IDs.
    ///
    /// # Errors
    ///
    /// Returns an error for oversized or structurally invalid JSON.
    pub fn from_json(input: &str) -> Result<Self, super::ServerHostCodecError> {
        super::codec::parse_bounded(input)
    }
}

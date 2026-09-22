use crate::DiplomaticScoreChangeReasonDto;
use serde::{Deserialize, Serialize};

/// Disclosed score change without canonical source identifiers.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct DiplomacyHistoryPointDto {
    pub turn: u32,
    pub delta: i64,
    pub score_after: i64,
    pub reason: DiplomaticScoreChangeReasonDto,
}

use serde::{Deserialize, Serialize};

/// Counts of disclosed milestones, bounded by the retained recipient journal.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ActivityTimelinePointDto {
    pub turn: u32,
    pub combat: u32,
    pub city: u32,
    pub diplomacy: u32,
    pub technology: u32,
    pub other: u32,
}

use serde::{Deserialize, Deserializer, Serialize};

/// Independent saved movement timing; ordinary movement and skip may coexist.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct QueuedUnitMoveDto {
    /// Positive turns after the current turn, or null for current-turn/unknown timing.
    #[serde(deserialize_with = "positive_nullable_turns")]
    pub future_turns: Option<u32>,
}

fn positive_nullable_turns<'de, D: Deserializer<'de>>(
    deserializer: D,
) -> Result<Option<u32>, D::Error> {
    let turns = Option::<u32>::deserialize(deserializer)?;
    if turns == Some(0) {
        return Err(serde::de::Error::custom(
            "futureTurns must be positive or null",
        ));
    }
    Ok(turns)
}

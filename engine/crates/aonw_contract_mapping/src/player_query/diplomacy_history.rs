use aonw_contracts::client::{ClientQueryResultDto, DiplomacyHistoryPointDto};
use aonw_engine::DiplomacyHistory;
use aonw_projection::SessionStamp;

/// Encodes engine-filtered history using the shared score-reason mapping.
#[must_use]
pub fn encode_diplomacy_history(
    stamp: SessionStamp,
    value: &DiplomacyHistory,
) -> ClientQueryResultDto {
    ClientQueryResultDto::DiplomacyHistory {
        stamp: crate::encode_client_stamp(stamp),
        counterpart_player_id: value.counterpart_player_id.as_str().to_owned(),
        current_turn: value.current_turn,
        current_score: value.current_score,
        earlier_cursor: value.earlier_cursor,
        points: value
            .points
            .iter()
            .map(|point| DiplomacyHistoryPointDto {
                turn: point.turn,
                delta: point.delta,
                score_after: point.score_after,
                reason: crate::encode_score_reason(point.reason),
            })
            .collect(),
    }
}

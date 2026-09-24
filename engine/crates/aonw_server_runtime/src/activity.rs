//! Transaction-owned journals; neither client input nor process-local mutable state.

use std::collections::BTreeMap;

use aonw_contract_mapping::{
    decode_activity_histories, encode_activity_history, encode_client_event,
};
use aonw_contracts::activity::ActivityHistoryDto;
use aonw_contracts::client::ClientEventDto;
use aonw_domain::{GameState, PlayerId};
use aonw_engine::GameEngine;
use aonw_projection::SessionStamp;
use aonw_projection::activity::history::{ActivityBatch, ActivityHistory, ActivityRecordData};

use crate::{PreparedServerWorld, ServerBoundaryError, ServerCommandOutcome};

pub(crate) struct ServerActivity {
    histories: BTreeMap<PlayerId, ActivityHistory<ClientEventDto>>,
}

impl ServerActivity {
    pub(crate) fn restore(
        archives: Vec<ActivityHistoryDto>,
        state: &GameState,
        world: &PreparedServerWorld,
    ) -> Result<Self, ServerBoundaryError> {
        let stamp = SessionStamp {
            revision: state.revision(),
            state_digest: GameEngine::state_digest(state),
            map_hash: world.map_hash(),
            ruleset_hash: world.ruleset_hash(),
        };
        let histories = decode_activity_histories(archives, stamp, state)
            .map_err(ServerBoundaryError::Activity)?;
        Ok(Self { histories })
    }

    pub(crate) fn advance(
        mut self,
        outcome: &ServerCommandOutcome,
    ) -> Result<BTreeMap<PlayerId, ActivityHistoryDto>, ServerBoundaryError> {
        for recipient in &outcome.recipients {
            let history = self
                .histories
                .get_mut(&recipient.recipient_player_id)
                .ok_or(ServerBoundaryError::Activity(
                    aonw_contract_mapping::ActivityMappingError::Recipients,
                ))?;
            if history.stamp() == outcome.stamp {
                continue;
            }
            let entries = recipient
                .activity
                .iter()
                .map(|entry| ActivityRecordData {
                    turn: entry.turn,
                    category: entry.category,
                    subjects: entry.subjects.clone(),
                    event: encode_client_event(&entry.event),
                })
                .collect();
            history
                .append(ActivityBatch {
                    recipient: recipient.recipient_player_id.clone(),
                    before: history.stamp(),
                    after: outcome.stamp,
                    entries,
                })
                .map_err(|error| {
                    ServerBoundaryError::Activity(
                        aonw_contract_mapping::ActivityMappingError::History(error),
                    )
                })?;
        }
        Ok(self
            .histories
            .into_iter()
            .map(|(id, history)| (id, encode_activity_history(&history)))
            .collect())
    }

    pub(crate) fn checkpoint(self) -> Vec<ActivityHistoryDto> {
        self.histories
            .values()
            .map(encode_activity_history)
            .collect()
    }
}

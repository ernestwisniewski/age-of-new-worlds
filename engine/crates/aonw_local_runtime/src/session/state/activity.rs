use std::collections::BTreeMap;
use std::sync::Arc;

use aonw_contract_mapping::{
    decode_activity_histories, encode_activity_history, encode_client_event,
};
use aonw_contracts::activity::ActivityHistoryDto;
use aonw_contracts::client::ClientEventDto;
use aonw_domain::{GameState, PlayerId};
use aonw_engine::{DomainEvent, ExecutionEvidence, StateDigest};
use aonw_projection::activity::history::{ActivityBatch, ActivityHistory, ActivityRecordData};
use aonw_projection::activity::{ActivityObservation, project_observed_activity};
use aonw_projection::{ProjectedView, SessionStamp};

use super::Session;
use crate::{PersistenceError, RuntimeError};

#[derive(Clone, Debug)]
pub(super) struct SessionActivity {
    recipients: BTreeMap<PlayerId, RecipientActivity>,
}

#[derive(Clone, Debug)]
struct RecipientActivity {
    view: ActivityObservation,
    history: ActivityHistory<ClientEventDto>,
}

impl Session {
    pub(super) fn initialize_activity(&mut self) {
        let recipients = self
            .state()
            .match_lifecycle()
            .identity()
            .participants()
            .iter()
            .map(|p| {
                let view = if p.id() == self.actor() {
                    ActivityObservation::from_projected(self.projection())
                } else {
                    ActivityObservation::for_recipient(self.state(), p.id())
                        .expect("validated participant")
                };
                (
                    p.id().clone(),
                    RecipientActivity {
                        view,
                        history: ActivityHistory::new(p.id().clone(), self.stamp()),
                    },
                )
            })
            .collect();
        self.activity = Some(Arc::new(SessionActivity { recipients }));
    }

    pub(crate) fn disable_activity(&mut self) {
        self.activity = None;
    }

    pub(crate) fn activity_history(
        &self,
        recipient: &PlayerId,
    ) -> Option<&ActivityHistory<ClientEventDto>> {
        Some(&self.activity.as_ref()?.recipients.get(recipient)?.history)
    }

    pub(crate) fn activity_checkpoint(&self) -> Vec<ActivityHistoryDto> {
        self.activity.as_ref().map_or_else(Vec::new, |activity| {
            activity
                .recipients
                .values()
                .map(|r| encode_activity_history(&r.history))
                .collect()
        })
    }

    pub(crate) fn restore_activity(
        &mut self,
        archives: Vec<ActivityHistoryDto>,
    ) -> Result<(), PersistenceError> {
        let restored = decode_activity_histories(archives, self.stamp(), self.state())
            .map_err(PersistenceError::Activity)?;
        let activity = self
            .activity
            .as_mut()
            .expect("opened session records activity");
        for (recipient, history) in restored {
            Arc::make_mut(activity)
                .recipients
                .get_mut(&recipient)
                .expect("mapping validated participant")
                .history = history;
        }
        Ok(())
    }

    pub(crate) fn record_activity(
        &mut self,
        state: &GameState,
        digest: StateDigest,
        actor_view: &ProjectedView,
        events: &[DomainEvent],
        evidence: Option<&ExecutionEvidence>,
    ) -> Result<(), RuntimeError> {
        let Some(activity) = self.activity.as_ref() else {
            return Ok(());
        };
        let stamp = SessionStamp {
            revision: state.revision(),
            state_digest: digest,
            map_hash: self.world.map_hash(),
            ruleset_hash: self.world.ruleset_hash(),
        };
        if activity
            .recipients
            .values()
            .all(|current| current.history.stamp() == stamp)
        {
            // An accepted hidden-occupancy no-op has no authoritative transition to record.
            return Ok(());
        }
        let updates = activity
            .recipients
            .iter()
            .map(|(recipient, current)| {
                let view = if recipient == self.actor() {
                    ActivityObservation::from_projected(actor_view)
                } else {
                    ActivityObservation::for_recipient(state, recipient)
                        .expect("immutable participant roster")
                };
                let entries = project_observed_activity(&current.view, &view, events, evidence)
                    .map_err(RuntimeError::ActivityProjection)?
                    .iter()
                    .map(|entry| ActivityRecordData::from_projection(entry, encode_client_event))
                    .collect();
                Ok((
                    recipient.clone(),
                    view,
                    ActivityBatch {
                        recipient: recipient.clone(),
                        before: current.history.stamp(),
                        after: stamp,
                        entries,
                    },
                ))
            })
            .collect::<Result<Vec<_>, RuntimeError>>()?;
        let activity = Arc::make_mut(self.activity.as_mut().expect("activity enabled"));
        for (recipient, view, batch) in updates {
            let current = activity
                .recipients
                .get_mut(&recipient)
                .expect("same recipient set");
            current
                .history
                .append(batch)
                .map_err(RuntimeError::ActivityHistory)?;
            current.view = view;
        }
        Ok(())
    }
}

//! Bounded recipient history shared by storage and transport adapters.

use std::collections::VecDeque;

use aonw_domain::PlayerId;
use aonw_engine::DomainEvent;

use super::{ActivityCategory, ActivitySubjectsView, RecipientActivityView};
use crate::SessionStamp;

mod query;
#[cfg(test)]
mod tests;
pub use query::{ActivityHistoryPage, ActivityTimelinePoint};

/// Maximum retained milestones for one recipient; older entries are explicitly marked truncated.
pub const ACTIVITY_HISTORY_CAPACITY: usize = 2048;
/// Maximum entries in one history response.
pub const ACTIVITY_HISTORY_PAGE_SIZE: usize = 64;

/// Historical context with an adapter's typed, recipient-safe event representation.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ActivityRecordData<T> {
    /// Turn captured by the engine projection.
    pub turn: u32,
    /// Shared activity category.
    pub category: ActivityCategory,
    /// Entity names and positions known at the time.
    pub subjects: ActivitySubjectsView,
    /// Typed representation of the disclosed domain event.
    pub event: T,
}

impl<T> ActivityRecordData<T> {
    /// Encodes an already disclosed event without reimplementing visibility policy.
    #[must_use]
    pub fn from_projection(
        value: &RecipientActivityView<'_>,
        encode: impl FnOnce(&DomainEvent) -> T,
    ) -> Self {
        Self {
            turn: value.turn(),
            category: value.category(),
            subjects: value.subjects().clone(),
            event: encode(value.event()),
        }
    }
}

/// One durable milestone with a recipient-local, monotonic identity.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ActivityRecord<T> {
    /// Sequence among this recipient's milestones, independent of hidden events.
    pub sequence: u64,
    /// Authoritative revision that produced this event.
    pub revision: u64,
    /// Projected historical content.
    pub data: ActivityRecordData<T>,
}

/// An atomic append prepared from one accepted transition.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ActivityBatch<T> {
    /// Recipient for whom disclosure was computed.
    pub recipient: PlayerId,
    /// Identity before command application.
    pub before: SessionStamp,
    /// Identity after command application.
    pub after: SessionStamp,
    /// Milestones in authoritative event order.
    pub entries: Vec<ActivityRecordData<T>>,
}

/// Rejected history operation; failures leave the existing journal intact.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum ActivityHistoryError {
    /// The request or append belongs to a different participant.
    RecipientMismatch,
    /// The request, batch, or restored identity is incompatible with the journal.
    StampMismatch,
    /// Revisions or entry turns are not monotonic.
    OrderMismatch,
    /// Persisted sequences, bounds or cursor are invalid.
    InvalidSequence,
    /// Persisted context exceeds subject bounds or repeats an identity.
    InvalidSubjects,
    /// A sequence would exceed the representable identity range.
    SequenceOverflow,
}

/// An auxiliary read model; it never participates in canonical gameplay or its digest.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ActivityHistory<T> {
    recipient: PlayerId,
    stamp: SessionStamp,
    next_sequence: u64,
    started_at_revision: u64,
    entries: VecDeque<ActivityRecord<T>>,
}

impl<T> ActivityHistory<T> {
    /// Starts a recipient's history at an authenticated session checkpoint.
    #[must_use]
    pub fn new(recipient: PlayerId, stamp: SessionStamp) -> Self {
        Self {
            recipient,
            stamp,
            next_sequence: 1,
            started_at_revision: stamp.revision.get(),
            entries: VecDeque::new(),
        }
    }

    /// Restores a bounded, ordered read model after the caller validates its saved session identity.
    ///
    /// # Errors
    /// Rejects malformed bounds, future revisions, gaps and reversed turns.
    pub fn restore(
        recipient: PlayerId,
        stamp: SessionStamp,
        started_at_revision: u64,
        next_sequence: u64,
        entries: Vec<ActivityRecord<T>>,
    ) -> Result<Self, ActivityHistoryError> {
        let history = Self {
            recipient,
            stamp,
            next_sequence,
            started_at_revision,
            entries: entries.into(),
        };
        history.validate_restored()?;
        Ok(history)
    }

    /// Atomically appends one consecutive transition and trims only oldest visible milestones.
    ///
    /// Empty accepted batches still advance the history identity. Repeated delivery
    /// is rejected so a host's idempotency ledger cannot accidentally count twice.
    ///
    /// # Errors
    /// Rejects mismatched recipients, worlds, revisions, reversed turns and sequence overflow.
    pub fn append(&mut self, batch: ActivityBatch<T>) -> Result<(), ActivityHistoryError> {
        self.validate_batch(&batch)?;
        let count = u64::try_from(batch.entries.len())
            .map_err(|_| ActivityHistoryError::SequenceOverflow)?;
        let next_sequence = self
            .next_sequence
            .checked_add(count)
            .ok_or(ActivityHistoryError::SequenceOverflow)?;
        for data in batch.entries {
            if self.entries.len() == ACTIVITY_HISTORY_CAPACITY {
                self.entries.pop_front();
            }
            self.entries.push_back(ActivityRecord {
                sequence: self.next_sequence,
                revision: batch.after.revision.get(),
                data,
            });
            self.next_sequence += 1;
        }
        self.next_sequence = next_sequence;
        self.stamp = batch.after;
        Ok(())
    }

    /// Returns the last identity consumed, including transitions with no milestones.
    #[must_use]
    pub const fn stamp(&self) -> SessionStamp {
        self.stamp
    }
    /// Returns the owner of every stored milestone.
    #[must_use]
    pub const fn recipient(&self) -> &PlayerId {
        &self.recipient
    }
    /// Returns the checkpoint revision at which recording began; preceding history is unknown.
    #[must_use]
    pub const fn started_at_revision(&self) -> u64 {
        self.started_at_revision
    }
    /// Returns the next visible milestone identity for persistence.
    #[must_use]
    pub const fn next_sequence(&self) -> u64 {
        self.next_sequence
    }
    /// Returns oldest-to-newest entries without materializing a second collection.
    #[must_use]
    pub fn entries(&self) -> impl ExactSizeIterator<Item = &ActivityRecord<T>> {
        self.entries.iter()
    }
    /// Returns whether retained history omits earlier milestones.
    #[must_use]
    pub fn truncated(&self) -> bool {
        self.next_sequence - 1 > u64::try_from(self.entries.len()).unwrap_or(u64::MAX)
    }

    fn validate_batch(&self, batch: &ActivityBatch<T>) -> Result<(), ActivityHistoryError> {
        if batch.recipient != self.recipient {
            return Err(ActivityHistoryError::RecipientMismatch);
        }
        if batch.before != self.stamp
            || batch.after.map_hash != self.stamp.map_hash
            || batch.after.ruleset_hash != self.stamp.ruleset_hash
        {
            return Err(ActivityHistoryError::StampMismatch);
        }
        if batch.before.revision.checked_next() != Some(batch.after.revision) {
            return Err(ActivityHistoryError::OrderMismatch);
        }
        let mut turn = self.entries.back().map_or(0, |entry| entry.data.turn);
        for entry in &batch.entries {
            if entry.turn < turn {
                return Err(ActivityHistoryError::OrderMismatch);
            }
            turn = entry.turn;
        }
        Ok(())
    }

    fn validate_restored(&self) -> Result<(), ActivityHistoryError> {
        let count =
            u64::try_from(self.entries.len()).map_err(|_| ActivityHistoryError::InvalidSequence)?;
        if self.entries.len() > ACTIVITY_HISTORY_CAPACITY
            || self.next_sequence == 0
            || count >= self.next_sequence
        {
            return Err(ActivityHistoryError::InvalidSequence);
        }
        if self.started_at_revision > self.stamp.revision.get() {
            return Err(ActivityHistoryError::OrderMismatch);
        }
        let first = self.next_sequence - count;
        let mut previous = (0, 0);
        for (offset, entry) in self.entries.iter().enumerate() {
            if entry.sequence
                != first
                    + u64::try_from(offset).map_err(|_| ActivityHistoryError::InvalidSequence)?
            {
                return Err(ActivityHistoryError::InvalidSequence);
            }
            if entry.revision <= self.started_at_revision
                || entry.revision > self.stamp.revision.get()
                || entry.revision < previous.0
                || entry.data.turn < previous.1
            {
                return Err(ActivityHistoryError::OrderMismatch);
            }
            previous = (entry.revision, entry.data.turn);
        }
        Ok(())
    }
}

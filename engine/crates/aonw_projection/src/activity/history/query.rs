use std::collections::BTreeMap;

use super::{
    ACTIVITY_HISTORY_PAGE_SIZE, ActivityCategory, ActivityHistory, ActivityHistoryError,
    ActivityRecord,
};
use crate::SessionStamp;
use aonw_domain::PlayerId;

/// One descending history page from a fixed authoritative identity.
#[derive(Debug, Eq, PartialEq)]
pub struct ActivityHistoryPage<'a, T> {
    /// Newest-to-oldest matching milestones, at most the page size.
    pub entries: Vec<&'a ActivityRecord<T>>,
    /// Exclusive cursor for the next page, absent when no matching older entries remain.
    pub next_before_sequence: Option<u64>,
    /// Whether capacity trimming removed earlier visible milestones.
    pub truncated: bool,
    /// Recording started at this checkpoint; preceding history is unknown.
    pub started_at_revision: u64,
}

/// Disjoint category counts for one turn of retained history.
#[derive(Clone, Copy, Debug, Default, Eq, PartialEq)]
pub struct ActivityTimelinePoint {
    /// Authoritative event turn.
    pub turn: u32,
    /// Resolved combat milestones.
    pub combat: u32,
    /// City and construction milestones.
    pub city: u32,
    /// Bilateral diplomatic milestones.
    pub diplomacy: u32,
    /// Completed research milestones.
    pub technology: u32,
    /// Other retained milestones.
    pub other: u32,
}

impl<T> ActivityHistory<T> {
    /// Reads a bounded page using the same recipient and stamp as the current map view.
    ///
    /// # Errors
    /// Rejects another recipient, a stale view or a cursor beyond recorded history.
    pub fn page(
        &self,
        recipient: &PlayerId,
        expected: SessionStamp,
        before_sequence: Option<u64>,
        category: Option<ActivityCategory>,
    ) -> Result<ActivityHistoryPage<'_, T>, ActivityHistoryError> {
        self.authorize(recipient, expected)?;
        let before = before_sequence.unwrap_or(self.next_sequence);
        if before == 0 || before > self.next_sequence {
            return Err(ActivityHistoryError::InvalidSequence);
        }
        let mut matching = self.entries.iter().rev().filter(|entry| {
            entry.sequence < before
                && category.is_none_or(|category| entry.data.category == category)
        });
        let entries: Vec<_> = matching.by_ref().take(ACTIVITY_HISTORY_PAGE_SIZE).collect();
        let next_before_sequence = matching
            .next()
            .and_then(|_| entries.last().map(|entry| entry.sequence));
        Ok(ActivityHistoryPage {
            entries,
            next_before_sequence,
            truncated: self.truncated(),
            started_at_revision: self.started_at_revision,
        })
    }

    /// Counts the retained journal, independent of the current page or UI filter.
    ///
    /// # Errors
    /// Rejects another recipient or a stale map identity.
    pub fn timeline(
        &self,
        recipient: &PlayerId,
        expected: SessionStamp,
    ) -> Result<Vec<ActivityTimelinePoint>, ActivityHistoryError> {
        self.authorize(recipient, expected)?;
        let mut turns = BTreeMap::new();
        for entry in &self.entries {
            let point = turns
                .entry(entry.data.turn)
                .or_insert(ActivityTimelinePoint {
                    turn: entry.data.turn,
                    ..ActivityTimelinePoint::default()
                });
            // At most ACTIVITY_HISTORY_CAPACITY entries contribute to any counter.
            match entry.data.category {
                ActivityCategory::Combat => point.combat += 1,
                ActivityCategory::City => point.city += 1,
                ActivityCategory::Diplomacy => point.diplomacy += 1,
                ActivityCategory::Technology => point.technology += 1,
                ActivityCategory::Other => point.other += 1,
            }
        }
        Ok(turns.into_values().collect())
    }

    fn authorize(
        &self,
        recipient: &PlayerId,
        expected: SessionStamp,
    ) -> Result<(), ActivityHistoryError> {
        if recipient != &self.recipient {
            return Err(ActivityHistoryError::RecipientMismatch);
        }
        if expected != self.stamp {
            return Err(ActivityHistoryError::StampMismatch);
        }
        Ok(())
    }
}

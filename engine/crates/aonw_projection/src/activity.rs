//! Historical presentation facts captured at the time of an authoritative transition.

mod category;
mod observation;
pub use observation::ActivityObservation;
/// Bounded historical read models and their recipient-scoped queries.
pub mod history;
mod subjects;
#[cfg(test)]
mod tests;

pub use category::{ActivityCategory, activity_category};
pub use subjects::{ActivityCityView, ActivitySubjectsView, ActivityUnitView};

use aonw_engine::{DomainEvent, ExecutionEvidence};

use crate::{ProjectedView, RecipientDisclosure};

/// A disclosed historical event and the entity names known when it occurred.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct RecipientActivityView<'a> {
    turn: u32,
    category: ActivityCategory,
    event: &'a DomainEvent,
    subjects: ActivitySubjectsView,
}

impl RecipientActivityView<'_> {
    /// Returns the authoritative event's turn, before the next turn begins.
    #[must_use]
    pub const fn turn(&self) -> u32 {
        self.turn
    }

    /// Returns the shared history filter and timeline category.
    #[must_use]
    pub const fn category(&self) -> ActivityCategory {
        self.category
    }

    /// Returns a disclosed event for the existing recipient-safe wire encoder.
    #[must_use]
    pub const fn event(&self) -> &DomainEvent {
        self.event
    }

    /// Returns compact historical names and positions, including removed subjects.
    #[must_use]
    pub const fn subjects(&self) -> &ActivitySubjectsView {
        &self.subjects
    }
}

/// Failure to project a transition for one stable recipient.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum ActivityProjectionError {
    /// Before and after views belong to different recipients.
    RecipientChanged,
    /// A transition moved backwards in authoritative turn order.
    TurnRegressed,
}

/// Captures only history-worthy events disclosed during this exact transition.
///
/// Entity context is drawn from visible projections, never from the canonical
/// world. Later renaming, removal or visibility changes cannot rewrite it.
/// Rejected commands and hidden events contribute no entries or timeline counts.
///
/// # Errors
/// Returns an error if the views change recipient or reverse turn order.
pub fn project_recipient_activity<'a>(
    before: &ProjectedView,
    after: &ProjectedView,
    events: &'a [DomainEvent],
    evidence: Option<&ExecutionEvidence>,
) -> Result<Box<[RecipientActivityView<'a>]>, ActivityProjectionError> {
    if before.recipient_player_id() != after.recipient_player_id() {
        return Err(ActivityProjectionError::RecipientChanged);
    }
    if before.turn_number() > after.turn_number() {
        return Err(ActivityProjectionError::TurnRegressed);
    }
    if !events
        .iter()
        .any(|event| activity_category(event).is_some())
    {
        return Ok(Box::new([]));
    }
    project_observed_activity(
        &ActivityObservation::from_projected(before),
        &ActivityObservation::from_projected(after),
        events,
        evidence,
    )
}

/// Captures history from compact engine observations using the same disclosure as full views.
///
/// # Errors
/// Rejects changed recipients and reversed turns.
pub fn project_observed_activity<'a>(
    before: &ActivityObservation,
    after: &ActivityObservation,
    events: &'a [DomainEvent],
    evidence: Option<&ExecutionEvidence>,
) -> Result<Box<[RecipientActivityView<'a>]>, ActivityProjectionError> {
    if before.recipient != after.recipient {
        return Err(ActivityProjectionError::RecipientChanged);
    }
    if before.turn > after.turn {
        return Err(ActivityProjectionError::TurnRegressed);
    }
    if !events
        .iter()
        .any(|event| activity_category(event).is_some())
    {
        return Ok(Box::new([]));
    }
    let disclosure = RecipientDisclosure::observed_subjects(
        before.recipient.clone(),
        before.disclosure_subjects(),
        after.disclosure_subjects(),
        evidence,
    );
    Ok(events
        .iter()
        .filter_map(|event| {
            let category = activity_category(event)?;
            if !disclosure.allows_event(event) {
                return None;
            }
            Some(RecipientActivityView {
                turn: event_turn(event, before.turn),
                category,
                event,
                subjects: ActivitySubjectsView::capture(event, before, after),
            })
        })
        .collect())
}

fn event_turn(event: &DomainEvent, current: u32) -> u32 {
    match event {
        DomainEvent::AllPlayersSubmitted(value) => value.turn(),
        DomainEvent::PlayerTimedOut(value) => value.turn(),
        DomainEvent::PlayerKicked(value) => value.turn(),
        DomainEvent::PlayerResigned(value) => value.turn(),
        DomainEvent::MatchEnded(value) => value.turn(),
        _ => current,
    }
}

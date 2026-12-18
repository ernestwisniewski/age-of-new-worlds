use std::num::NonZeroU32;

use aonw_content::{
    TechnologyBoost, TechnologyDefinition, TechnologyEffect, TechnologyEra, TechnologyUnlock,
};
use aonw_domain::{PlayerId, TechnologyId};

use super::ResearchRecommendation;
use crate::{ScienceYieldBreakdown, TechnologyAvailability};

/// Revision-bound selection of one active research target.
#[derive(Clone, Copy, Debug)]
pub struct SelectTechnologyCommand {
    expected_revision: u64,
    technology: TechnologyId,
}

impl SelectTechnologyCommand {
    /// Creates a current authenticated research command.
    #[must_use]
    pub const fn new(expected_revision: u64, technology: TechnologyId) -> Self {
        Self {
            expected_revision,
            technology,
        }
    }

    pub(crate) const fn expected_revision(self) -> u64 {
        self.expected_revision
    }

    pub(crate) const fn technology(self) -> TechnologyId {
        self.technology
    }
}

/// Revision-bound dismissal of the actor's pending research choice.
#[derive(Clone, Copy, Debug)]
pub struct CancelResearchSelectionCommand {
    expected_revision: u64,
}

impl CancelResearchSelectionCommand {
    /// Creates a command whose actor comes from the authenticated context.
    #[must_use]
    pub const fn new(expected_revision: u64) -> Self {
        Self { expected_revision }
    }

    pub(crate) const fn expected_revision(self) -> u64 {
        self.expected_revision
    }
}

/// Revision-bound query for all engine-owned technology choices of the actor.
#[derive(Clone, Copy, Debug)]
pub struct ResearchOptionsQuery {
    expected_revision: u64,
}

impl ResearchOptionsQuery {
    /// Creates the query.
    #[must_use]
    pub const fn new(expected_revision: u64) -> Self {
        Self { expected_revision }
    }

    pub(crate) const fn expected_revision(self) -> u64 {
        self.expected_revision
    }
}

/// One technology's complete current selection view.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ResearchOption {
    definition: &'static TechnologyDefinition,
    availability: TechnologyAvailability,
    effective_cost: u32,
    progress: i64,
    turns_remaining: Option<NonZeroU32>,
    boost_discount_basis_points: u32,
    prerequisites: Box<[TechnologyId]>,
    blocked_by: Box<[TechnologyId]>,
}

impl ResearchOption {
    pub(super) fn new(
        definition: &'static TechnologyDefinition,
        availability: TechnologyAvailability,
        effective_cost: u32,
        progress: i64,
        boost_discount_basis_points: u32,
    ) -> Self {
        Self {
            definition,
            availability,
            effective_cost,
            progress,
            turns_remaining: None,
            boost_discount_basis_points,
            prerequisites: definition
                .prerequisites()
                .iter()
                .map(|key| key.domain())
                .collect(),
            blocked_by: definition
                .blocked_by()
                .iter()
                .map(|key| key.domain())
                .collect(),
        }
    }

    /// Returns the canonical technology identity.
    #[must_use]
    pub const fn technology(&self) -> TechnologyId {
        self.definition.id()
    }

    /// Returns the era of the technology in this ruleset.
    #[must_use]
    pub const fn era(&self) -> TechnologyEra {
        self.definition.era()
    }

    /// Returns the passive effects this technology grants on completion.
    #[must_use]
    pub const fn effects(&self) -> &[TechnologyEffect] {
        self.definition.effects()
    }

    /// Returns every authored boost, including conditions the actor has not met.
    #[must_use]
    pub const fn boosts(&self) -> &[TechnologyBoost] {
        self.definition.boosts()
    }

    /// Returns exact current availability.
    #[must_use]
    pub const fn availability(&self) -> TechnologyAvailability {
        self.availability
    }
    /// Returns the exact pace-, city-, and boost-adjusted cost.
    #[must_use]
    pub const fn effective_cost(&self) -> u32 {
        self.effective_cost
    }
    /// Returns persisted progress for this technology.
    #[must_use]
    pub const fn progress(&self) -> i64 {
        self.progress
    }
    /// Estimates positive ticks at the current science yield. Available choices
    /// include capped stored science applied by selecting now; active choices
    /// use persisted progress only. Locked/completed choices and zero yield have
    /// no forecast. Even fully covered cost needs one positive tick to complete.
    #[must_use]
    pub fn turns_remaining(&self) -> Option<i64> {
        self.turns_remaining.map(|turns| i64::from(turns.get()))
    }

    pub(super) fn with_science_forecast(mut self, science: i64, stored_science: i64) -> Self {
        self.turns_remaining = super::forecast::turns_remaining(&self, science, stored_science);
        self
    }
    /// Returns the best currently fulfilled boost discount.
    #[must_use]
    pub const fn boost_discount_basis_points(&self) -> u32 {
        self.boost_discount_basis_points
    }
    /// Returns prerequisite identities in catalog order.
    #[must_use]
    pub const fn prerequisites(&self) -> &[TechnologyId] {
        &self.prerequisites
    }
    /// Returns mutually exclusive completed identities in catalog order.
    #[must_use]
    pub const fn blocked_by(&self) -> &[TechnologyId] {
        &self.blocked_by
    }
    /// Returns the ruleset-owned capability breakdown.
    #[must_use]
    pub const fn unlocks(&self) -> &[TechnologyUnlock] {
        self.definition.unlocks()
    }
}

/// Complete actor-owned research selection view.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ResearchOptions {
    player_id: PlayerId,
    active_technology: Option<TechnologyId>,
    science_overflow: i64,
    science_yield: ScienceYieldBreakdown,
    options: Box<[ResearchOption]>,
    recommendations: Box<[ResearchRecommendation]>,
}

impl ResearchOptions {
    pub(crate) fn new(
        player_id: PlayerId,
        active_technology: Option<TechnologyId>,
        science_overflow: i64,
        science_yield: ScienceYieldBreakdown,
        options: impl Into<Box<[ResearchOption]>>,
        recommendations: Box<[ResearchRecommendation]>,
    ) -> Self {
        Self {
            player_id,
            active_technology,
            science_overflow,
            science_yield,
            options: options.into(),
            recommendations,
        }
    }

    /// Returns the authenticated owner.
    #[must_use]
    pub const fn player_id(&self) -> &PlayerId {
        &self.player_id
    }
    /// Returns the current selected technology.
    #[must_use]
    pub const fn active_technology(&self) -> Option<TechnologyId> {
        self.active_technology
    }
    /// Returns stored science available for the next selection.
    #[must_use]
    pub const fn science_overflow(&self) -> i64 {
        self.science_overflow
    }
    /// Returns the engine-owned current per-turn science preview.
    #[must_use]
    pub const fn science_yield(&self) -> &ScienceYieldBreakdown {
        &self.science_yield
    }
    /// Returns every technology in immutable catalog order.
    #[must_use]
    pub const fn options(&self) -> &[ResearchOption] {
        &self.options
    }
    /// Returns scores for every available technology in catalog order.
    #[must_use]
    pub const fn recommendations(&self) -> &[ResearchRecommendation] {
        &self.recommendations
    }
}

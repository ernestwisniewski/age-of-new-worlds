use aonw_engine::DomainEvent;

/// Shared activity filters and disjoint timeline series.
#[derive(Clone, Copy, Debug, Eq, Ord, PartialEq, PartialOrd)]
pub enum ActivityCategory {
    /// Resolved combat, casualties and retreats.
    Combat,
    /// City development, conquest and completed worker construction.
    City,
    /// Bilateral relations, agreements and messages.
    Diplomacy,
    /// Completed technology research.
    Technology,
    /// Stability, objective and match lifecycle milestones.
    Other,
}

/// Selects persistent history milestones without repeating command substeps.
#[must_use]
pub const fn activity_category(event: &DomainEvent) -> Option<ActivityCategory> {
    use DomainEvent as E;
    match event {
        E::CombatResolved(_) | E::UnitKilled(_) | E::UnitRetreated(_) => {
            Some(ActivityCategory::Combat)
        }
        E::CityFounded(_)
        | E::CityBuiltBuilding(_)
        | E::CityProducedUnit(_)
        | E::CityBuiltWonder(_)
        | E::WonderProductionRefunded(_)
        | E::CityClaimedHex(_)
        | E::CityCaptured(_)
        | E::WorkerCompletedJob(_) => Some(ActivityCategory::City),
        E::DiplomaticScoreChanged(_)
        | E::DiplomaticProposalSent(_)
        | E::DiplomaticProposalResponded(_)
        | E::DiplomaticProposalExpired(_)
        | E::DiplomaticMessageSent(_)
        | E::DiplomaticMessageResponded(_)
        | E::DiplomaticPromiseBroken(_)
        | E::DiplomaticRelationChanged(_) => Some(ActivityCategory::Diplomacy),
        E::TechnologyResearched(_) => Some(ActivityCategory::Technology),
        E::CityDestroyed(_)
        | E::StabilityBandChanged(_)
        | E::MapObjectiveSecured(_)
        | E::DominationThresholdReached(_)
        | E::MatchEnded(_)
        | E::AllPlayersSubmitted(_)
        | E::PlayerTimedOut(_)
        | E::PlayerKicked(_)
        | E::PlayerResigned(_) => Some(ActivityCategory::Other),
        E::ArtifactExcavationStarted(_)
        | E::ArtifactCarried(_)
        | E::ArtifactStored(_)
        | E::ResearchPointsGained(_)
        | E::UnitMoved(_)
        | E::AutoExplorePlanned(_)
        | E::MerchantRouteAssigned(_)
        | E::MerchantTravelQueued(_)
        | E::TroopDetached(_)
        | E::TurnEnded(_)
        | E::UnitAttacked(_)
        | E::CityAttacked(_)
        | E::UnitGainedExperience(_) => None,
    }
}

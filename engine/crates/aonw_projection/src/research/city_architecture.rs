use aonw_content::technology_catalog_position;
use aonw_domain::{PlayerResearchState, TechnologyId};

/// Dominant architectural tradition implied by the recipient's completed research.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Default, Eq, PartialEq)]
pub enum CityArchitectureProfile {
    #[default]
    GrowthCivic,
    TradeKnowledgeMaritime,
    MilitaryFortified,
    IndustryModern,
}

impl CityArchitectureProfile {
    const ORDER: [Self; 4] = [
        Self::GrowthCivic,
        Self::TradeKnowledgeMaritime,
        Self::MilitaryFortified,
        Self::IndustryModern,
    ];

    pub(super) fn for_research(research: &PlayerResearchState) -> Self {
        let mut scores = [0_u16; 4];
        for technology in research.unlocked_technology_ids() {
            let profile = Self::for_technology(*technology);
            scores[profile as usize] += 1 + u16::from(technology_catalog_position(*technology).0);
        }
        let mut best = Self::default();
        for profile in Self::ORDER {
            if scores[profile as usize] > scores[best as usize] {
                best = profile;
            }
        }
        best
    }

    const fn for_technology(technology: TechnologyId) -> Self {
        match technology {
            TechnologyId::Agriculture
            | TechnologyId::AnimalHusbandry
            | TechnologyId::Storage
            | TechnologyId::WaterEngineering
            | TechnologyId::Irrigation
            | TechnologyId::Construction
            | TechnologyId::Medicine
            | TechnologyId::Administration
            | TechnologyId::CivilService
            | TechnologyId::Law
            | TechnologyId::UrbanPlanning
            | TechnologyId::Bureaucracy
            | TechnologyId::Specialization
            | TechnologyId::Urbanization => Self::GrowthCivic,
            TechnologyId::Trade
            | TechnologyId::Writing
            | TechnologyId::AdvancedTrade
            | TechnologyId::Banking
            | TechnologyId::Economy
            | TechnologyId::Education
            | TechnologyId::Mathematics
            | TechnologyId::ScientificMethod
            | TechnologyId::Fishing
            | TechnologyId::Navigation
            | TechnologyId::Shipbuilding
            | TechnologyId::Cartography
            | TechnologyId::NavalDoctrine => Self::TradeKnowledgeMaritime,
            TechnologyId::Hunting
            | TechnologyId::MilitaryOrganization
            | TechnologyId::HorsebackRiding
            | TechnologyId::Logistics
            | TechnologyId::Tactics
            | TechnologyId::Fortifications
            | TechnologyId::Siegecraft
            | TechnologyId::Strategy
            | TechnologyId::Nationalism => Self::MilitaryFortified,
            TechnologyId::Mining
            | TechnologyId::Woodworking
            | TechnologyId::Craftsmanship
            | TechnologyId::Stoneworking
            | TechnologyId::Metallurgy
            | TechnologyId::Engineering
            | TechnologyId::Guilds
            | TechnologyId::IronWorking
            | TechnologyId::CoalMining
            | TechnologyId::Machinery
            | TechnologyId::Steel
            | TechnologyId::SteamPower
            | TechnologyId::Electricity
            | TechnologyId::Combustion
            | TechnologyId::Flight
            | TechnologyId::MassProduction
            | TechnologyId::Radio
            | TechnologyId::NuclearPhysics => Self::IndustryModern,
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn profile(completed: &[TechnologyId]) -> CityArchitectureProfile {
        CityArchitectureProfile::for_research(
            &PlayerResearchState::try_new(completed.iter().copied(), None, [], 0)
                .expect("research"),
        )
    }

    #[test]
    fn completed_research_uses_authored_weights_and_stable_tie_order() {
        use CityArchitectureProfile as P;
        use TechnologyId as T;
        assert_eq!(profile(&[]), P::GrowthCivic);
        assert_eq!(profile(&[T::Agriculture, T::Mining]), P::GrowthCivic);
        assert_eq!(profile(&[T::Mining, T::Hunting]), P::MilitaryFortified);
        assert_eq!(
            profile(&[T::Trade, T::Woodworking]),
            P::TradeKnowledgeMaritime
        );
        assert_eq!(
            profile(&[T::Agriculture, T::Storage, T::Radio]),
            P::IndustryModern
        );
        assert_eq!(
            profile(&[T::Agriculture, T::Navigation]),
            P::TradeKnowledgeMaritime
        );
        assert_eq!(profile(&[T::Strategy]), P::MilitaryFortified);
    }

    #[test]
    fn active_research_and_progress_do_not_change_the_profile() {
        let research = PlayerResearchState::try_new(
            [TechnologyId::Agriculture],
            Some(TechnologyId::NuclearPhysics),
            [(TechnologyId::NuclearPhysics, 100)],
            500,
        )
        .expect("research");
        assert_eq!(
            CityArchitectureProfile::for_research(&research),
            CityArchitectureProfile::GrowthCivic
        );
    }
}

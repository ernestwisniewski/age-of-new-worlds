use crate::EngineContext;
use aonw_domain::{GameState, Unit};

/// Reusable action affordances disclosed only for a recipient-owned unit.
#[derive(Clone, Copy, Debug, Default, Eq, PartialEq)]
pub struct UnitActionAvailability {
    /// Unit has the founding capability; site selection uses `CityFoundingOptions`.
    pub can_offer_city_founding: bool,
    /// Excavation can start now according to the command's own preconditions.
    pub can_excavate_artifact: bool,
    /// Carried artifact can be stored in the current city.
    pub can_store_artifact: bool,
}

/// Evaluates recipient-owned capabilities using the same rules as commands.
#[must_use]
pub fn unit_action_availability(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
) -> UnitActionAvailability {
    if state.outcome().is_terminal()
        || unit.owner_player_id() != context.actor_player_id()
        || crate::application::player_action_lifecycle_rejection(
            state,
            context.actor_player_id(),
            context.can_act(),
        )
        .is_some()
    {
        return UnitActionAvailability::default();
    }
    UnitActionAvailability {
        can_offer_city_founding: crate::city::can_found_city(unit),
        can_excavate_artifact: crate::artifact::excavation_source(state, context, unit.id())
            .is_ok(),
        can_store_artifact: crate::artifact::storage_source(state, context, unit.id(), None)
            .is_ok(),
    }
}

use aonw_domain::{GameState, Unit, UnitKind, UnitPosture};

use super::logistics::MerchantDestinationOption;
use super::merchant::{MerchantPlanKind, origin_city};
use crate::EngineContext;
use crate::application::player_action_lifecycle_rejection;

/// Engine-owned reason why one merchant action can or cannot be started.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum MerchantActionAvailability {
    Available,
    NotMerchant,
    MatchFinished,
    TurnPlayerNotActive,
    StateRevisionOverflow,
    Working,
    Fortified,
    RouteConflict,
    MerchantNotInCity,
    NoDestination,
    NoPath,
}

pub(super) fn physical_blocker(
    unit: &Unit,
    kind: MerchantPlanKind,
) -> Option<MerchantActionAvailability> {
    if unit.kind() != UnitKind::Merchant {
        Some(MerchantActionAvailability::NotMerchant)
    } else if unit.activity().blocks_manual_movement() {
        Some(MerchantActionAvailability::Working)
    } else if unit.posture() == UnitPosture::Fortified {
        Some(MerchantActionAvailability::Fortified)
    } else if kind == MerchantPlanKind::ExplicitTravel && unit.merchant_trade_route().is_some() {
        Some(MerchantActionAvailability::RouteConflict)
    } else {
        None
    }
}

pub(super) fn availability(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    kind: MerchantPlanKind,
    destinations: &[MerchantDestinationOption],
) -> MerchantActionAvailability {
    if unit.kind() != UnitKind::Merchant {
        return MerchantActionAvailability::NotMerchant;
    }
    if state.outcome().is_terminal() {
        return MerchantActionAvailability::MatchFinished;
    }
    if player_action_lifecycle_rejection(state, context.actor_player_id(), context.can_act())
        .is_some()
    {
        return MerchantActionAvailability::TurnPlayerNotActive;
    }
    if state.revision().checked_next().is_none() {
        return MerchantActionAvailability::StateRevisionOverflow;
    }
    if let Some(blocker) = physical_blocker(unit, kind) {
        return blocker;
    }
    if kind == MerchantPlanKind::CyclicRoute && origin_city(state, unit).is_none() {
        return MerchantActionAvailability::MerchantNotInCity;
    }
    if !destinations.is_empty() {
        return MerchantActionAvailability::Available;
    }
    if state.cities().iter().any(|city| {
        city.owner_player_id() == unit.owner_player_id() && city.center() != unit.position()
    }) {
        MerchantActionAvailability::NoPath
    } else {
        MerchantActionAvailability::NoDestination
    }
}

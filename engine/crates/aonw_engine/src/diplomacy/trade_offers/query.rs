use aonw_domain::{DiplomaticRelationStatus, GameState, PlayerId, ResourceType};

use super::{ResourceExchangeOffer, ResourceTradeOffers, ResourceTradeOffersQuery};
use crate::{
    EngineContext,
    diplomacy::trade_policy::{
        controlled_resource_count, export_availability, has_active_duplicate, validate_target,
    },
};

/// Closed inspection failures that disclose no foreign economic details.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum ResourceTradeOffersError {
    StaleRevision,
    PlayerNotInMatch,
    ContactUnavailable,
    InvalidEconomy,
}

impl ResourceTradeOffersError {
    /// Stable error code shared by every transport.
    #[must_use]
    pub const fn code(self) -> &'static str {
        match self {
            Self::StaleRevision => "stale_revision",
            Self::PlayerNotInMatch => "resource_trade_offers_player_not_in_match",
            Self::ContactUnavailable => "resource_trade_offers_contact_unavailable",
            Self::InvalidEconomy => "resource_trade_offers_invalid_economy",
        }
    }
}
impl core::fmt::Display for ResourceTradeOffersError {
    fn fmt(&self, formatter: &mut core::fmt::Formatter<'_>) -> core::fmt::Result {
        formatter.write_str(self.code())
    }
}
impl std::error::Error for ResourceTradeOffersError {}

pub(super) fn offers(
    state: &GameState,
    context: EngineContext<'_>,
    query: ResourceTradeOffersQuery<'_>,
) -> Result<ResourceTradeOffers, ResourceTradeOffersError> {
    if state.revision().get() != query.expected_revision {
        return Err(ResourceTradeOffersError::StaleRevision);
    }
    let actor = context.actor_player_id();
    if !state.match_lifecycle().identity().contains(actor) {
        return Err(ResourceTradeOffersError::PlayerNotInMatch);
    }
    let target = query.counterpart;
    let policy = validate_target(state, actor, target)
        .map_err(|_| ResourceTradeOffersError::ContactUnavailable)?;
    let mut result = ResourceTradeOffers {
        revision: state.revision().get(),
        counterpart_player_id: target.clone(),
        blocked_by_war: policy.status() == DiplomaticRelationStatus::War,
        maximum_gold_per_turn: None,
        purchases: Box::new([]),
        exchanges: Box::new([]),
    };
    if result.blocked_by_war {
        return Ok(result);
    }
    let gold = state
        .economy()
        .player_gold()
        .get(actor)
        .copied()
        .unwrap_or(0);
    result.maximum_gold_per_turn = Some(gold);
    let requested = import_candidates(state, context, target)?;
    if requested.is_empty() {
        return Ok(result);
    }
    let offered = export_candidates(state, context, target)?;
    result.exchanges = offered
        .iter()
        .flat_map(|offered_resource| {
            requested.iter().filter_map(move |requested_resource| {
                (offered_resource != requested_resource).then_some(ResourceExchangeOffer {
                    offered_resource: *offered_resource,
                    requested_resource: *requested_resource,
                })
            })
        })
        .collect();
    result.purchases = requested.into_boxed_slice();
    Ok(result)
}

fn import_candidates(
    state: &GameState,
    context: EngineContext<'_>,
    target: &PlayerId,
) -> Result<Vec<ResourceType>, ResourceTradeOffersError> {
    let actor = context.actor_player_id();
    let agreements = state.diplomacy().resource_trade_agreements();
    let mut result = Vec::new();
    for resource in ResourceType::STRATEGIC {
        if has_active_duplicate(agreements, actor, target, resource)
            || (!resource.is_stockpiled()
                && controlled_resource_count(state, context, actor, resource) > 0)
        {
            continue;
        }
        if export_availability(state, context, target, resource)
            .map_err(|_| ResourceTradeOffersError::InvalidEconomy)?
            > 0
        {
            result.push(resource);
        }
    }
    Ok(result)
}

fn export_candidates(
    state: &GameState,
    context: EngineContext<'_>,
    target: &PlayerId,
) -> Result<Vec<ResourceType>, ResourceTradeOffersError> {
    let actor = context.actor_player_id();
    let agreements = state.diplomacy().resource_trade_agreements();
    let mut result = Vec::new();
    for resource in ResourceType::STRATEGIC {
        if !has_active_duplicate(agreements, target, actor, resource)
            && export_availability(state, context, actor, resource)
                .map_err(|_| ResourceTradeOffersError::InvalidEconomy)?
                > 0
        {
            result.push(resource);
        }
    }
    Ok(result)
}

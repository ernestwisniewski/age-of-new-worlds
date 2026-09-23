use std::collections::BTreeSet;

use super::DiplomacyError;
use crate::{
    CommandRejectionCode, DiplomacyDisclosure, DiplomacyPolicy, DiplomacyPolicyQuery,
    EngineContext, TechnologyUnlockQuery,
};
use aonw_domain::{GameState, PlayerId, ResourceTradeAgreement, ResourceType};

pub(super) fn validate_target(
    state: &GameState,
    actor: &PlayerId,
    target: &PlayerId,
) -> Result<DiplomacyPolicy, DiplomacyError> {
    if actor == target {
        return Err(CommandRejectionCode::InvalidResourceTradeTarget.into());
    }
    let policy = DiplomacyPolicyQuery::between(state, actor, target)
        .map_err(|_| CommandRejectionCode::DiplomacyTargetNotDiscovered)?;
    if !matches!(policy.disclosure(), DiplomacyDisclosure::Known(_)) {
        return Err(CommandRejectionCode::DiplomacyTargetNotDiscovered.into());
    }
    Ok(policy)
}

pub(super) fn has_active_duplicate(
    agreements: &[ResourceTradeAgreement],
    importer: &PlayerId,
    exporter: &PlayerId,
    resource: ResourceType,
) -> bool {
    agreements.iter().any(|agreement| {
        agreement.importer_player_id() == importer
            && agreement.exporter_player_id() == exporter
            && agreement.resource() == resource
    })
}

pub(super) fn export_availability(
    state: &GameState,
    context: EngineContext<'_>,
    exporter: &PlayerId,
    resource: ResourceType,
) -> Result<i64, DiplomacyError> {
    let output = if resource.is_stockpiled() {
        crate::economy::rules::strategic_resource_projection_for_player(state, context, exporter)
            .map_err(|error| DiplomacyError::InvalidState(error.to_string().into()))?
            .output()
            .get(&resource)
            .copied()
            .unwrap_or(0)
    } else {
        controlled_resource_count(state, context, exporter, resource)
    };
    let committed = state
        .diplomacy()
        .resource_trade_agreements()
        .iter()
        .filter(|agreement| {
            agreement.exporter_player_id() == exporter && agreement.resource() == resource
        })
        .try_fold(0_i64, |sum, agreement| {
            sum.checked_add(i64::from(agreement.amount_per_turn()))
        })
        .ok_or_else(|| DiplomacyError::InvalidState("resource commitment overflow".into()))?;
    Ok(output.saturating_sub(committed))
}

pub(super) fn controlled_resource_count(
    state: &GameState,
    context: EngineContext<'_>,
    exporter: &PlayerId,
    resource: ResourceType,
) -> i64 {
    let empty_research = aonw_domain::PlayerResearchState::default();
    let research = state
        .research()
        .players()
        .get(exporter)
        .unwrap_or(&empty_research);
    if !TechnologyUnlockQuery::new(context.ruleset(), research).is_resource_revealed(resource) {
        return 0;
    }
    let mut coordinates = BTreeSet::new();
    for city in state
        .cities()
        .iter()
        .filter(|city| city.owner_player_id() == exporter)
    {
        coordinates.insert(city.center());
        coordinates.extend(city.controlled_hexes().iter().copied());
    }
    coordinates
        .into_iter()
        .filter(|coordinate| {
            crate::economy::rules::resources_at(state, context, *coordinate).contains(&resource)
        })
        .count()
        .try_into()
        .unwrap_or(i64::MAX)
}

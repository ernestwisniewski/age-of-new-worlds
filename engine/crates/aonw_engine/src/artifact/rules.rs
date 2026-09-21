use super::ArtifactError;
use crate::{CommandRejectionCode, EngineContext};
use aonw_domain::{City, CityId, GameState, Unit, UnitId, WorldArtifact, WorldArtifactLocation};

pub(crate) fn excavation_source<'state>(
    state: &'state GameState,
    context: EngineContext<'_>,
    unit_id: &UnitId,
) -> Result<(&'state Unit, &'state WorldArtifact), ArtifactError> {
    let unit = controlled_unit(state, context, unit_id)?;
    if unit.activity().blocks_manual_movement()
        || unit.posture() == aonw_domain::UnitPosture::Fortified
    {
        return Err(CommandRejectionCode::UnitUnavailable.into());
    }
    if unit.carried_artifact_id().is_some() {
        return Err(CommandRejectionCode::UnitAlreadyCarryingArtifact.into());
    }
    let artifact = state
        .artifacts()
        .iter()
        .find(|artifact| artifact.location() == &WorldArtifactLocation::Map(unit.position()))
        .ok_or(CommandRejectionCode::ArtifactNotFound)?;
    Ok((unit, artifact))
}

pub(crate) fn storage_source<'state>(
    state: &'state GameState,
    context: EngineContext<'_>,
    unit_id: &UnitId,
    city_id: Option<&CityId>,
) -> Result<(&'state Unit, &'state WorldArtifact, &'state City), ArtifactError> {
    let unit = controlled_unit(state, context, unit_id)?;
    let artifact_id = unit
        .carried_artifact_id()
        .ok_or(CommandRejectionCode::UnitNotCarryingArtifact)?;
    let artifact = state
        .artifact(artifact_id)
        .ok_or_else(|| invalid("carried artifact is absent from canonical state"))?;
    if artifact.location() != &WorldArtifactLocation::Carried(unit.id().clone()) {
        return Err(invalid("carried artifact ownership is inconsistent"));
    }
    let city = city_id
        .map_or_else(
            || state.city_at(unit.position()),
            |city_id| state.city(city_id),
        )
        .ok_or(CommandRejectionCode::CityNotFound)?;
    if city.owner_player_id() != context.actor_player_id() {
        return Err(CommandRejectionCode::CityNotControlled.into());
    }
    if city.center() != unit.position() {
        return Err(CommandRejectionCode::UnitNotInCity.into());
    }
    if city_stores_artifact(state, city.id()) {
        return Err(CommandRejectionCode::CityArtifactSlotFull.into());
    }
    Ok((unit, artifact, city))
}

pub(super) fn controlled_unit<'state>(
    state: &'state GameState,
    context: EngineContext<'_>,
    unit_id: &aonw_domain::UnitId,
) -> Result<&'state aonw_domain::Unit, ArtifactError> {
    let unit = state
        .unit(unit_id)
        .ok_or(CommandRejectionCode::UnitNotFound)?;
    if !context.can_act() || unit.owner_player_id() != context.actor_player_id() {
        return Err(CommandRejectionCode::UnitNotControlled.into());
    }
    Ok(unit)
}

pub(super) fn city_stores_artifact(state: &GameState, city_id: &aonw_domain::CityId) -> bool {
    state
        .artifacts()
        .iter()
        .any(|artifact| artifact.location() == &WorldArtifactLocation::Stored(city_id.clone()))
}

pub(super) fn invalid(message: impl Into<Box<str>>) -> ArtifactError {
    ArtifactError::InvalidState(message.into())
}

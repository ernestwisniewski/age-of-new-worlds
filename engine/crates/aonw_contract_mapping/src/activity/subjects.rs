use aonw_contracts::CoordinateDto;
use aonw_contracts::activity::{ActivityCityDto, ActivitySubjectsDto, ActivityUnitDto};
use aonw_domain::{CityId, GameState, HexCoord, PlayerId, UnitId};
use aonw_projection::activity::{ActivityCityView, ActivitySubjectsView, ActivityUnitView};

use super::ActivityMappingError;
use crate::{decode_unit_kind, encode_unit_kind};

pub(super) fn encode(value: &ActivitySubjectsView) -> ActivitySubjectsDto {
    ActivitySubjectsDto {
        units: value
            .units()
            .iter()
            .map(|unit| ActivityUnitDto {
                id: unit.id.as_str().to_owned(),
                owner_player_id: unit.owner_player_id.as_str().to_owned(),
                kind: encode_unit_kind(unit.kind),
                name: unit.name.to_string(),
                coordinate: coordinate(unit.coordinate),
            })
            .collect(),
        cities: value
            .cities()
            .iter()
            .map(|city| ActivityCityDto {
                id: city.id.as_str().to_owned(),
                owner_player_id: city.owner_player_id.as_str().to_owned(),
                name: city.name.to_string(),
                coordinate: coordinate(city.coordinate),
            })
            .collect(),
    }
}

pub(super) fn decode(
    value: ActivitySubjectsDto,
    state: &GameState,
) -> Result<ActivitySubjectsView, ActivityMappingError> {
    let units = value
        .units
        .into_iter()
        .map(|unit| {
            Ok(ActivityUnitView {
                id: UnitId::new(unit.id).map_err(|_| ActivityMappingError::Subject)?,
                owner_player_id: owner(unit.owner_player_id, state)?,
                kind: decode_unit_kind(unit.kind),
                name: name(unit.name)?,
                coordinate: position(unit.coordinate, state)?,
            })
        })
        .collect::<Result<Vec<_>, ActivityMappingError>>()?;
    let cities = value
        .cities
        .into_iter()
        .map(|city| {
            Ok(ActivityCityView {
                id: CityId::new(city.id).map_err(|_| ActivityMappingError::Subject)?,
                owner_player_id: owner(city.owner_player_id, state)?,
                name: city.name.into_boxed_str(),
                coordinate: position(city.coordinate, state)?,
            })
        })
        .collect::<Result<Vec<_>, ActivityMappingError>>()?;
    ActivitySubjectsView::restore(units, cities).map_err(ActivityMappingError::History)
}

fn owner(value: String, state: &GameState) -> Result<PlayerId, ActivityMappingError> {
    let value = PlayerId::new(value).map_err(|_| ActivityMappingError::Subject)?;
    if !state.match_lifecycle().identity().contains(&value) {
        return Err(ActivityMappingError::Subject);
    }
    Ok(value)
}

fn name(value: String) -> Result<Box<str>, ActivityMappingError> {
    if value.trim().is_empty() || value.len() > 256 {
        return Err(ActivityMappingError::Subject);
    }
    Ok(value.into_boxed_str())
}

fn position(value: CoordinateDto, state: &GameState) -> Result<HexCoord, ActivityMappingError> {
    let value = HexCoord::new(value.col, value.row);
    state
        .bounds()
        .contains(value)
        .then_some(value)
        .ok_or(ActivityMappingError::Subject)
}

fn coordinate(value: HexCoord) -> CoordinateDto {
    CoordinateDto {
        col: value.col(),
        row: value.row(),
    }
}

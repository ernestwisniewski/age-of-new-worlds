//! Reconstructs historical construction deltas solely for digest verification.
//! Old hashes included changes on discovered tiles even outside current vision.
//! These records must never be returned as present-day recipient projections.

use aonw_content::TechnologyEra;
use aonw_contract_mapping::encode_improvement;
use aonw_contracts::{
    CoordinateDto, FieldImprovementKindDto, TransportConditionDto, client::RoadViewDto,
};
use aonw_domain::{FogVisibility, PlayerId, TransportCondition};
use serde::Serialize;

use crate::session::Session;

#[derive(Clone, Copy, Debug, Eq, PartialEq, Serialize)]
#[serde(rename_all = "camelCase")]
pub(super) struct Improvement {
    coordinate: CoordinateDto,
    #[serde(rename = "improvement")]
    kind: FieldImprovementKindDto,
    era_column: u8,
}

pub(super) fn project(session: &Session) -> Vec<Improvement> {
    let state = session.state();
    let actor = session.actor();
    state
        .field_improvements()
        .iter()
        .filter_map(|field| {
            let at = field.coordinate();
            let builder = field.built_by_city_id().and_then(|id| state.city(id));
            if state.fog_of_war().visibility(actor, at) == FogVisibility::Hidden
                && builder.is_none_or(|city| city.owner_player_id() != actor)
            {
                return None;
            }
            let owner = builder.or_else(|| {
                state
                    .cities()
                    .iter()
                    .find(|city| city.controlled_hexes().contains(&at))
            });
            Some(Improvement {
                coordinate: CoordinateDto {
                    col: at.col(),
                    row: at.row(),
                },
                kind: encode_improvement(field.kind()),
                era_column: owner.map_or(0, |city| legacy_column(session, city.owner_player_id())),
            })
        })
        .collect()
}

fn legacy_column(session: &Session, owner: &PlayerId) -> u8 {
    let Some(research) = session.state().research().players().get(owner) else {
        return 0;
    };
    let era = research
        .unlocked_technology_ids()
        .iter()
        .filter_map(|&id| session.ruleset().technology(id))
        .map(aonw_content::TechnologyDefinition::era)
        .max()
        .unwrap_or_default();
    match era {
        TechnologyEra::Foundation | TechnologyEra::Settlement => 0,
        TechnologyEra::Expansion | TechnologyEra::Specialization => 1,
        TechnologyEra::Industry => 2,
        TechnologyEra::Strategy => 3,
    }
}

pub(super) fn patch(
    before: &[Improvement],
    after: &[Improvement],
) -> (Vec<Improvement>, Vec<CoordinateDto>) {
    diff(before, after, |entry| entry.coordinate)
}

pub(super) fn project_roads(session: &Session) -> Vec<RoadViewDto> {
    let state = session.state();
    let actor = session.actor();
    state
        .transport_network()
        .segments()
        .iter()
        .filter(|road| {
            road.built_by_player_id() == actor
                || state.fog_of_war().visibility(actor, road.coordinate()) != FogVisibility::Hidden
        })
        .map(|road| RoadViewDto {
            owned_damage: false,
            network: None,
            coordinate: CoordinateDto {
                col: road.coordinate().col(),
                row: road.coordinate().row(),
            },
            condition: match road.condition() {
                TransportCondition::Operational => TransportConditionDto::Operational,
                TransportCondition::Pillaged => TransportConditionDto::Pillaged,
            },
        })
        .collect()
}

pub(super) fn road_patch(
    before: &[RoadViewDto],
    after: &[RoadViewDto],
) -> (Vec<RoadViewDto>, Vec<CoordinateDto>) {
    diff(before, after, |entry| entry.coordinate)
}

fn diff<T: Copy + Eq>(
    before: &[T],
    after: &[T],
    coordinate: impl Fn(&T) -> CoordinateDto + Copy,
) -> (Vec<T>, Vec<CoordinateDto>) {
    let key = |entry: &T| {
        let at = coordinate(entry);
        (at.col, at.row)
    };
    let upserted = after
        .iter()
        .copied()
        .filter(|current| {
            before
                .binary_search_by_key(&key(current), key)
                .map_or(true, |index| before[index] != *current)
        })
        .collect();
    let removed = before
        .iter()
        .filter(|previous| after.binary_search_by_key(&key(previous), key).is_err())
        .map(coordinate)
        .collect();
    (upserted, removed)
}

#[cfg(test)]
mod tests;

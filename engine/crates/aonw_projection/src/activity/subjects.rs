use aonw_domain::{CityId, HexCoord, PlayerId, UnitId, UnitKind};
use aonw_engine::{CombatTarget, DomainEvent};

use super::ActivityObservation;

/// Compact unit context, excluding army composition, orders and private details.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ActivityUnitView {
    /// Stable subject identity.
    pub id: UnitId,
    /// Disclosed owner at capture time.
    pub owner_player_id: PlayerId,
    /// Disclosed unit kind.
    pub kind: UnitKind,
    /// Disclosed name, retained after removal or renaming.
    pub name: Box<str>,
    /// Last position visible during this transition.
    pub coordinate: HexCoord,
}

/// Compact city context, excluding production, buildings and private economy.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ActivityCityView {
    /// Stable subject identity.
    pub id: CityId,
    /// Disclosed owner at capture time.
    pub owner_player_id: PlayerId,
    /// Disclosed name, retained after removal or renaming.
    pub name: Box<str>,
    /// City center known during this transition.
    pub coordinate: HexCoord,
}

/// Small sorted collections of only the subjects referenced by one event.
#[derive(Clone, Debug, Default, Eq, PartialEq)]
pub struct ActivitySubjectsView {
    units: Vec<ActivityUnitView>,
    cities: Vec<ActivityCityView>,
}

impl ActivitySubjectsView {
    /// Restores compact context without accepting duplicates or unsorted identities.
    ///
    /// The boundary adapter validates identifiers, names and map coordinates.
    ///
    /// # Errors
    /// Rejects excessive or noncanonical subject collections.
    pub fn restore(
        units: Vec<ActivityUnitView>,
        cities: Vec<ActivityCityView>,
    ) -> Result<Self, super::history::ActivityHistoryError> {
        if units.len() > 3
            || cities.len() > 1
            || units.windows(2).any(|pair| pair[0].id >= pair[1].id)
        {
            return Err(super::history::ActivityHistoryError::InvalidSubjects);
        }
        Ok(Self { units, cities })
    }

    /// Returns referenced units in stable identity order, at most three.
    #[must_use]
    pub fn units(&self) -> &[ActivityUnitView] {
        &self.units
    }
    /// Returns referenced cities in stable identity order, at most one.
    #[must_use]
    pub fn cities(&self) -> &[ActivityCityView] {
        &self.cities
    }

    pub(super) fn capture(
        event: &DomainEvent,
        before: &ActivityObservation,
        after: &ActivityObservation,
    ) -> Self {
        let mut subjects = Self::default();
        let (units, cities) = references(event);
        for id in units.into_iter().flatten() {
            if let Some(unit) = after.unit(id).or_else(|| before.unit(id)) {
                subjects.units.push(unit);
            }
        }
        if let Some(id) = cities
            && let Some(city) = after.city(id).or_else(|| before.city(id))
        {
            subjects.cities.push(city);
        }
        subjects
            .units
            .sort_unstable_by(|left, right| left.id.cmp(&right.id));
        subjects.units.dedup_by(|left, right| left.id == right.id);
        subjects
    }
}

type References<'a> = ([Option<&'a UnitId>; 3], Option<&'a CityId>);

fn references(event: &DomainEvent) -> References<'_> {
    use DomainEvent as E;
    match event {
        E::ArtifactExcavationStarted(value) => ([Some(value.unit_id()), None, None], None),
        E::ArtifactCarried(value) => ([Some(value.unit_id()), None, None], None),
        E::ArtifactStored(value) => ([value.source_unit_id(), None, None], Some(value.city_id())),
        E::CityFounded(value) => ([None; 3], Some(value.city_id())),
        E::CityBuiltBuilding(value) => ([None; 3], Some(value.city_id())),
        E::CityProducedUnit(value) => (
            [Some(value.produced_unit_id()), None, None],
            Some(value.city_id()),
        ),
        E::CityBuiltWonder(value) => ([None; 3], Some(value.city_id())),
        E::WonderProductionRefunded(value) => ([None; 3], Some(value.city_id())),
        E::CityClaimedHex(value) => ([None; 3], Some(value.city_id())),
        E::WorkerCompletedJob(value) => ([Some(value.unit_id()), None, None], None),
        E::CombatResolved(value)
        | E::UnitKilled(value)
        | E::UnitRetreated(value)
        | E::CityCaptured(value)
        | E::CityDestroyed(value) => {
            let (unit, city) = match value.target() {
                CombatTarget::Unit(id) => (Some(id), None),
                CombatTarget::City(id) => (None, Some(id)),
            };
            (
                [
                    Some(value.attacker_unit_id()),
                    unit,
                    value.subject_unit_id(),
                ],
                city,
            )
        }
        _ => ([None; 3], None),
    }
}

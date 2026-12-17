use std::sync::Arc;

use super::{ActivityCityView, ActivityUnitView};
use crate::disclosure::DisclosureSubjects;
use crate::{PlayerFogView, ProjectedView};
use aonw_domain::{CityId, GameState, HexCoord, PlayerId, UnitId};

/// Recipient observation without recalculating economy, path forecasts or action queries.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ActivityObservation {
    pub(super) recipient: PlayerId,
    pub(super) turn: u32,
    content: ObservationContent,
}

#[derive(Clone, Debug, Eq, PartialEq)]
#[allow(
    clippy::large_enum_variant,
    reason = "ProjectedView shares its heavy fields; retaining it inline avoids a per-command allocation."
)]
enum ObservationContent {
    Projected(ProjectedView),
    Compact {
        units: Arc<[ActivityUnitView]>,
        cities: Arc<[ActivityCityView]>,
        fog: PlayerFogView,
    },
}

impl ActivityObservation {
    /// Captures visible identities using shared fog policy, without building a complete HUD.
    /// Returns `None` for a recipient outside the immutable participant roster.
    #[must_use]
    pub fn for_recipient(state: &GameState, recipient: &PlayerId) -> Option<Self> {
        if !state.match_lifecycle().identity().contains(recipient) {
            return None;
        }
        let fog = PlayerFogView::visibility_only(state, recipient);
        let units = state
            .units()
            .iter()
            .filter(|unit| fog.discloses_entity(recipient, unit.owner_player_id(), unit.position()))
            .map(|unit| ActivityUnitView {
                id: unit.id().clone(),
                owner_player_id: unit.owner_player_id().clone(),
                kind: unit.kind(),
                name: unit.name().into(),
                coordinate: unit.position(),
            })
            .collect();
        let cities = state
            .cities()
            .iter()
            .filter(|city| fog.discloses_entity(recipient, city.owner_player_id(), city.center()))
            .map(|city| ActivityCityView {
                id: city.id().clone(),
                owner_player_id: city.owner_player_id().clone(),
                name: city.name().into(),
                coordinate: city.center(),
            })
            .collect();
        Some(Self {
            recipient: recipient.clone(),
            turn: state.turn(),
            content: ObservationContent::Compact { units, cities, fog },
        })
    }

    /// Reuses an existing recipient projection through its shared immutable fields.
    #[must_use]
    pub fn from_projected(view: &ProjectedView) -> Self {
        Self {
            recipient: view.recipient_player_id().clone(),
            turn: view.turn_number(),
            content: ObservationContent::Projected(view.clone()),
        }
    }

    pub(super) fn unit(&self, id: &UnitId) -> Option<ActivityUnitView> {
        match &self.content {
            ObservationContent::Compact { units, .. } => {
                Some(units[units.binary_search_by(|unit| unit.id.cmp(id)).ok()?].clone())
            }
            ObservationContent::Projected(view) => {
                let unit = &view.units()[view
                    .units()
                    .binary_search_by(|unit| unit.id().cmp(id))
                    .ok()?];
                let coordinate = HexCoord::new(unit.col(), unit.row());
                view.fog()
                    .discloses_entity(&self.recipient, unit.owner_player_id(), coordinate)
                    .then(|| ActivityUnitView {
                        id: unit.id().clone(),
                        owner_player_id: unit.owner_player_id().clone(),
                        kind: unit.kind(),
                        name: unit.name().into(),
                        coordinate,
                    })
            }
        }
    }

    pub(super) fn city(&self, id: &CityId) -> Option<ActivityCityView> {
        match &self.content {
            ObservationContent::Compact { cities, .. } => {
                Some(cities[cities.binary_search_by(|city| city.id.cmp(id)).ok()?].clone())
            }
            ObservationContent::Projected(view) => {
                let city = &view.cities()[view
                    .cities()
                    .binary_search_by(|city| city.id().cmp(id))
                    .ok()?];
                view.fog()
                    .discloses_entity(&self.recipient, city.owner_player_id(), city.center())
                    .then(|| ActivityCityView {
                        id: city.id().clone(),
                        owner_player_id: city.owner_player_id().clone(),
                        name: city.name().into(),
                        coordinate: city.center(),
                    })
            }
        }
    }

    pub(super) fn disclosure_subjects(&self) -> DisclosureSubjects {
        match &self.content {
            ObservationContent::Projected(view) => {
                DisclosureSubjects::from_projected(view, &self.recipient)
            }
            ObservationContent::Compact { units, cities, fog } => DisclosureSubjects {
                unit_ids: units.iter().map(|unit| unit.id.clone()).collect(),
                owned_unit_ids: units
                    .iter()
                    .filter(|unit| unit.owner_player_id == self.recipient)
                    .map(|unit| unit.id.clone())
                    .collect(),
                city_ids: cities.iter().map(|city| city.id.clone()).collect(),
                fog: fog.clone(),
            },
        }
    }
}

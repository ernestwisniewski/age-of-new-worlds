use crate::{
    City, DiplomacyState, FogOfWarState, GameState, GameStateBuildError, InteractionState,
    StateRevision, Unit, UnitKind,
};

/// Complete replacements for sections affected by a city command.
///
/// Fog-of-war and diplomacy are preserved from the existing game state.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct CityStateUpdate {
    /// Revision after the command.
    pub revision: StateRevision,
    /// Complete unit collection after the command, not a list of changes.
    pub units: Vec<Unit>,
    /// Complete city collection after the command, not a list of changes.
    pub cities: Vec<City>,
    /// Interaction state after the command.
    pub interaction: InteractionState,
}

/// Complete replacements produced by the city-founding turn phase.
///
/// The enclosing turn kernel owns the revision.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct CityFoundingStateUpdate {
    /// Complete unit collection after progressing or completing founding jobs.
    pub units: Vec<Unit>,
    /// Complete city collection, with new cities in the order their jobs completed.
    pub cities: Vec<City>,
    /// Visibility recomputed after founders are consumed and cities appear.
    pub fog_of_war: FogOfWarState,
    /// Diplomacy including contacts discovered by the resulting visibility.
    pub diplomacy: DiplomacyState,
}

impl GameState {
    /// Consumes the aggregate and applies one complete city command update.
    ///
    /// Unaffected sections, including fog-of-war and diplomacy, are preserved.
    ///
    /// # Errors
    /// Returns an error when any replacement violates aggregate invariants.
    pub fn into_after_city(self, update: CityStateUpdate) -> Result<Self, GameStateBuildError> {
        let mut builder = self.into_builder();
        builder.revision = update.revision;
        builder.units = update.units;
        builder.cities = update.cities;
        builder.interaction = update.interaction;
        builder.try_build()
    }

    /// Consumes the aggregate and applies one city-founding turn-phase update.
    ///
    /// # Errors
    /// Returns an error when any replacement violates aggregate invariants.
    pub fn into_after_city_founding(
        self,
        update: CityFoundingStateUpdate,
    ) -> Result<Self, GameStateBuildError> {
        let mut builder = self.into_builder();
        // A standalone founder disappears. A commander spends a troop and keeps its cargo.
        if update.units.len() < builder.units.len() {
            for settler in builder.units.iter().filter(|unit| {
                unit.kind() == UnitKind::Settler
                    && unit.activity().city_founding_job().is_some()
                    && !update
                        .units
                        .iter()
                        .any(|remaining| remaining.id() == unit.id())
            }) {
                builder.interaction = builder.interaction.without_unit(settler.id());
                if let Some(id) = settler.carried_artifact_id()
                    && let Some(artifact) =
                        builder.artifacts.iter_mut().find(|item| item.id() == id)
                {
                    artifact.release_from_carrier(settler.id(), settler.position());
                }
            }
        }
        builder.units = update.units;
        // Preserve the order of completed jobs before the registry is sorted by ID.
        if let Some(order) = &mut builder.city_founding_order {
            for city in &update.cities {
                if builder
                    .cities
                    .binary_search_by(|old| old.id().cmp(city.id()))
                    .is_err()
                {
                    order.push(city.id().clone());
                }
            }
        }
        builder.cities = update.cities;
        builder.fog_of_war = update.fog_of_war;
        builder.diplomacy = update.diplomacy;
        builder.try_build()
    }
}

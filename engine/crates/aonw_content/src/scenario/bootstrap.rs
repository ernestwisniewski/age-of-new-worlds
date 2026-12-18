use aonw_domain::{GameState, MatchIdentity, StateRevision, Unit};

use crate::{MapDefinition, RulesetDefinition};

use super::{ScenarioBootstrapError, ScenarioDefinition};

impl ScenarioDefinition {
    /// Materializes the scenario as revision-zero canonical state.
    ///
    /// # Errors
    ///
    /// Returns an error if referenced content differs from the validated scenario
    /// or if a unit/state invariant cannot be established.
    pub fn bootstrap(
        &self,
        map: &MapDefinition,
        ruleset: &RulesetDefinition,
    ) -> Result<GameState, ScenarioBootstrapError> {
        self.materialize(map, ruleset, None)
    }

    /// Starts a standard game using only the seats in the supplied identity.
    /// Authored v1 scenarios keep their original units and validation semantics.
    ///
    /// # Errors
    ///
    /// Rejects missing seats, content mismatches and invalid initial worlds.
    pub fn bootstrap_for_match(
        &self,
        map: &MapDefinition,
        ruleset: &RulesetDefinition,
        identity: &MatchIdentity,
    ) -> Result<GameState, ScenarioBootstrapError> {
        if self.start_seed.is_none() {
            return self.bootstrap(map, ruleset);
        }
        if identity.participants().len() < 2
            || identity.participants().iter().any(|player| {
                !self
                    .initial_units()
                    .iter()
                    .any(|unit| unit.owner_player_id() == player.id())
            })
        {
            return Err(ScenarioBootstrapError::InvalidStandardStart(
                "every participant needs a seat, with at least two players",
            ));
        }
        self.materialize(map, ruleset, Some(identity))
    }

    fn materialize(
        &self,
        map: &MapDefinition,
        ruleset: &RulesetDefinition,
        identity: Option<&MatchIdentity>,
    ) -> Result<GameState, ScenarioBootstrapError> {
        let map_hash = map
            .content_hash()
            .map_err(|error| ScenarioBootstrapError::ContentHash(error.to_string().into()))?;
        if map.map_id() != &*self.map_id || map_hash != self.map_hash {
            return Err(ScenarioBootstrapError::ContentMismatch("map"));
        }
        let ruleset_hash = ruleset
            .content_hash()
            .map_err(|error| ScenarioBootstrapError::ContentHash(error.to_string().into()))?;
        if ruleset.ruleset_id() != &*self.ruleset_id || ruleset_hash != self.ruleset_hash {
            return Err(ScenarioBootstrapError::ContentMismatch("ruleset"));
        }
        let units = self
            .initial_units
            .iter()
            .filter(|unit| identity.is_none_or(|roster| roster.contains(unit.owner_player_id())))
            .map(|initial| {
                let definition = ruleset.unit(initial.kind()).ok_or(
                    ScenarioBootstrapError::MissingUnitDefinition(initial.kind()),
                )?;
                Unit::builder(
                    initial.id().clone(),
                    initial.owner_player_id().clone(),
                    initial.kind(),
                    initial.name(),
                    initial.position(),
                    definition.maximum_movement(false),
                )
                .build()
                .map_err(ScenarioBootstrapError::InvalidUnit)
            })
            .collect::<Result<Vec<_>, _>>()?;
        let world = self
            .start_seed
            .map(|seed| super::standard::initial_world(map, ruleset, &units, i64::from(seed)))
            .transpose()?;
        let mut builder = GameState::builder(
            StateRevision::INITIAL,
            1,
            map.bounds(),
            ruleset.occupancy_policy(),
            units,
        );
        if let Some((economy, artifacts)) = world {
            builder = builder.with_economy(economy).with_artifacts(artifacts);
        }
        builder
            .with_city_founding_order(Some(Vec::new()))
            .try_build()
            .map_err(ScenarioBootstrapError::InvalidState)
    }
}

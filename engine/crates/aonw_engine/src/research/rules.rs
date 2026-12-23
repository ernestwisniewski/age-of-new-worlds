use std::sync::LazyLock;

use aonw_content::{TechnologyBoostCondition, TechnologyDefinition};
use aonw_domain::{GameState, PlayerId, PlayerResearchState, TechnologyId};

use super::{
    ResearchError, ResearchOption, ResearchOptions, ResearchOptionsQuery, ScienceYieldBreakdown,
};
use crate::{CommandRejectionCode, EngineContext, GameEngine, TechnologyUnlockQuery};

/// Current research for one authenticated participant, without the technology catalog.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ResearchSummary<'state> {
    /// Persisted progress, unlocked technologies and stored science.
    pub research: &'state PlayerResearchState,
    /// Accumulated science for the active technology, including a zero starting value.
    pub active_progress: Option<i64>,
    /// Current cost after pace, city and boost modifiers, if a technology is active.
    pub active_effective_cost: Option<u32>,
    /// Science from cities and selected projects for the next turn.
    pub science_yield: ScienceYieldBreakdown,
}

impl GameEngine {
    /// Computes the current research forecast without materializing selection options.
    ///
    /// # Errors
    ///
    /// Rejects stale revisions, unknown participants and invalid research inputs.
    pub fn research_summary<'state>(
        state: &'state GameState,
        context: EngineContext<'_>,
        query: ResearchOptionsQuery,
    ) -> Result<ResearchSummary<'state>, ResearchError> {
        let context = context.with_world(state);
        let (research, science_yield) = research_inputs(state, context, query)?;
        let active_effective_cost = research
            .active_technology_id()
            .map(|technology| selection_cost(state, context, context.actor_player_id(), technology))
            .transpose()?;
        let active_progress = research
            .active_technology_id()
            .map(|technology| progress(research, technology));
        Ok(ResearchSummary {
            research,
            active_progress,
            active_effective_cost,
            science_yield,
        })
    }
}

fn research_inputs<'state>(
    state: &'state GameState,
    context: EngineContext<'_>,
    query: ResearchOptionsQuery,
) -> Result<(&'state PlayerResearchState, ScienceYieldBreakdown), ResearchError> {
    validate_revision(state, query.expected_revision())?;
    let actor = context.actor_player_id();
    if !state.match_lifecycle().identity().contains(actor) {
        return Err(CommandRejectionCode::TechnologyPlayerNotControlled.into());
    }
    let research = player_research(state, actor);
    let project_science =
        crate::production::selected_research_project_science(state, context, actor)
            .map_err(|error| ResearchError::InvalidState(error.to_string().into()))?;
    let science_yield = super::turn::science_yield(state, context, actor, &project_science)?;
    Ok((research, science_yield))
}

pub(crate) fn query_options(
    state: &GameState,
    context: EngineContext<'_>,
    query: ResearchOptionsQuery,
) -> Result<ResearchOptions, ResearchError> {
    let (research, science_yield) = research_inputs(state, context, query)?;
    let actor = context.actor_player_id();
    let city_count = owned_city_count(state, actor)?;
    let pace = state
        .match_lifecycle()
        .identity()
        .match_rules()
        .game_length()
        .pace_profile();
    let unlocks = TechnologyUnlockQuery::new(context.ruleset(), research);
    let mut options = Vec::with_capacity(context.ruleset().technologies().len());
    for definition in context.ruleset().technologies() {
        let technology = definition.id();
        let discount = best_boost_discount(state, context, actor, *definition);
        options.push(
            ResearchOption::new(
                definition,
                unlocks.availability(technology)?,
                unlocks.effective_cost_with_discount(technology, city_count, discount, pace)?,
                progress(research, technology),
                discount,
            )
            .with_science_forecast(science_yield.total(), research.science_overflow()),
        );
    }
    let recommendations = super::recommendation::recommend(&options);
    Ok(ResearchOptions::new(
        actor.clone(),
        research.active_technology_id(),
        research.science_overflow(),
        science_yield,
        options,
        recommendations,
    ))
}

fn progress(research: &PlayerResearchState, technology: TechnologyId) -> i64 {
    research
        .progress_by_technology_id()
        .get(&technology)
        .copied()
        .unwrap_or(0)
}

pub(super) fn selection_overflow_cap(effective_cost: u32) -> i64 {
    i64::from(effective_cost / 2)
}

pub(super) fn selection_cost(
    state: &GameState,
    context: EngineContext<'_>,
    player: &PlayerId,
    technology: TechnologyId,
) -> Result<u32, ResearchError> {
    let definition = context.ruleset().technology(technology).ok_or(
        crate::TechnologyQueryError::TechnologyNotInRuleset(technology),
    )?;
    let discount = best_boost_discount(state, context, player, definition);
    let pace = state
        .match_lifecycle()
        .identity()
        .match_rules()
        .game_length()
        .pace_profile();
    TechnologyUnlockQuery::new(context.ruleset(), player_research(state, player))
        .effective_cost_with_discount(technology, owned_city_count(state, player)?, discount, pace)
        .map_err(Into::into)
}

pub(super) fn player_research<'state>(
    state: &'state GameState,
    player: &PlayerId,
) -> &'state PlayerResearchState {
    state
        .research()
        .players()
        .get(player)
        .unwrap_or_else(|| empty_research())
}

pub(super) fn validate_revision(state: &GameState, expected: u64) -> Result<(), ResearchError> {
    if state.revision().get() == expected {
        Ok(())
    } else {
        Err(CommandRejectionCode::StaleRevision.into())
    }
}

fn owned_city_count(state: &GameState, player: &PlayerId) -> Result<u32, ResearchError> {
    u32::try_from(
        state
            .cities()
            .iter()
            .filter(|city| city.owner_player_id() == player)
            .count(),
    )
    .map_err(|_| ResearchError::InvalidState("owned city count exceeds u32".into()))
}

fn best_boost_discount(
    state: &GameState,
    context: EngineContext<'_>,
    player: &PlayerId,
    definition: TechnologyDefinition,
) -> u32 {
    definition
        .boosts()
        .iter()
        .filter(|boost| boost_is_fulfilled(state, context, player, boost.condition()))
        .map(|boost| boost.discount_basis_points())
        .max()
        .unwrap_or(0)
}

fn boost_is_fulfilled(
    state: &GameState,
    context: EngineContext<'_>,
    player: &PlayerId,
    condition: TechnologyBoostCondition,
) -> bool {
    match condition {
        TechnologyBoostCondition::ImprovementCount { improvement, count } => {
            state
                .field_improvements()
                .iter()
                .filter(|candidate| {
                    candidate.kind() == improvement.domain()
                        && improvement_is_owned(state, player, candidate)
                })
                .count()
                >= usize::try_from(count).unwrap_or(usize::MAX)
        }
        TechnologyBoostCondition::ControlsAnyResource { resources } => state
            .cities()
            .iter()
            .filter(|city| city.owner_player_id() == player)
            .flat_map(|city| {
                std::iter::once(city.center()).chain(city.controlled_hexes().iter().copied())
            })
            .any(|coordinate| {
                crate::economy::rules::resources_at(state, context, coordinate)
                    .iter()
                    .any(|resource| {
                        resources
                            .iter()
                            .any(|candidate| candidate.domain() == *resource)
                    })
            }),
    }
}

fn improvement_is_owned(
    state: &GameState,
    player: &PlayerId,
    improvement: &aonw_domain::FieldImprovement,
) -> bool {
    let built_by_owned_city = improvement.built_by_city_id().is_some_and(|city_id| {
        state
            .city(city_id)
            .is_some_and(|city| city.owner_player_id() == player)
    });
    built_by_owned_city
        || state
            .cities()
            .iter()
            .any(|city| city.owner_player_id() == player && city.controls(improvement.coordinate()))
}

fn empty_research() -> &'static PlayerResearchState {
    static EMPTY: LazyLock<PlayerResearchState> = LazyLock::new(PlayerResearchState::default);
    &EMPTY
}

pub(crate) use super::tile_output::{checked_add, from_content, tile_base_yield};
use super::tile_output::{
    effective_city_worked_hexes, improvement_yield, scaled_rounded_up, tile_yield,
    worker_contribution,
};
use std::collections::{BTreeMap, BTreeSet};

use aonw_domain::{
    City, FieldImprovementKind, GameState, HexCoord, PlayerResearchState, ResourceType, UnitKind,
    WorldArtifactLocation, WorldArtifactType,
};

use crate::{CommandRejectionCode, EngineContext, TechnologyUnlockQuery};

use super::{
    CityYieldBreakdown, CityYieldContribution, CityYieldContributionKind, CityYieldQuery,
    StrategicResourceProjection, StrategicResourceProjectionQuery, StrategicResourceSource,
    YieldValue,
};

/// Failure from checked economy queries.
#[derive(Clone, Debug, Eq, PartialEq)]
pub enum EconomyQueryError {
    /// The request was rejected by stable authoritative rules.
    Rejected(CommandRejectionCode),
    /// A yield calculation exceeded the canonical integer range.
    ArithmeticOverflow,
    /// Authoritative economy state or content could not produce a forecast.
    ProjectionInvalid(Box<str>),
}

impl EconomyQueryError {
    /// Returns the stable wire-facing code.
    #[must_use]
    pub const fn code(&self) -> &'static str {
        match self {
            Self::Rejected(code) => code.as_str(),
            Self::ArithmeticOverflow => "economy_arithmetic_overflow",
            Self::ProjectionInvalid(_) => "economy_projection_invalid",
        }
    }
}

impl core::fmt::Display for EconomyQueryError {
    fn fmt(&self, formatter: &mut core::fmt::Formatter<'_>) -> core::fmt::Result {
        match self {
            Self::Rejected(code) => code.fmt(formatter),
            Self::ArithmeticOverflow => formatter.write_str("economy arithmetic overflow"),
            Self::ProjectionInvalid(message) => formatter.write_str(message),
        }
    }
}

pub(crate) fn query_strategic_resource_projection(
    state: &GameState,
    context: EngineContext<'_>,
    query: StrategicResourceProjectionQuery,
) -> Result<StrategicResourceProjection, EconomyQueryError> {
    if state.revision().get() != query.expected_revision() {
        return Err(EconomyQueryError::Rejected(
            CommandRejectionCode::StaleRevision,
        ));
    }
    strategic_resource_projection_for_player(state, context, context.actor_player_id())
}

/// Raw production of one operational strategic deposit per economy turn.
pub(crate) const EXTRACTION_PER_TURN: u32 = 1;

pub(crate) fn strategic_resource_projection_for_player(
    state: &GameState,
    context: EngineContext<'_>,
    player_id: &aonw_domain::PlayerId,
) -> Result<StrategicResourceProjection, EconomyQueryError> {
    let empty_research = PlayerResearchState::default();
    let research = state
        .research()
        .players()
        .get(player_id)
        .unwrap_or(&empty_research);
    let technology = TechnologyUnlockQuery::new(context.ruleset(), research);
    let mut output = BTreeMap::<ResourceType, i64>::new();
    let mut sources = Vec::new();
    for improvement in state.field_improvements() {
        if improvement.is_pillaged() {
            continue;
        }
        let Some(city) = improvement_owner(state, player_id, improvement) else {
            continue;
        };
        for resource in resources_at(state, context, improvement.coordinate()) {
            if !extracts(improvement.kind(), resource, technology) {
                continue;
            }
            let amount = output.entry(resource).or_default();
            *amount = amount
                .checked_add(i64::from(EXTRACTION_PER_TURN))
                .ok_or(EconomyQueryError::ArithmeticOverflow)?;
            sources.push(StrategicResourceSource::new(
                city.id().clone(),
                improvement.coordinate(),
                resource,
                improvement.kind(),
                i64::from(EXTRACTION_PER_TURN),
            ));
        }
    }
    Ok(StrategicResourceProjection::new(
        player_id.clone(),
        output,
        sources,
    ))
}

fn improvement_owner<'state>(
    state: &'state GameState,
    player_id: &aonw_domain::PlayerId,
    improvement: &aonw_domain::FieldImprovement,
) -> Option<&'state City> {
    let owns_and_controls = |city: &&City| {
        city.owner_player_id() == player_id && city.controls(improvement.coordinate())
    };
    match improvement.built_by_city_id() {
        Some(city_id) => state.city(city_id).filter(owns_and_controls),
        None => state.cities().iter().find(owns_and_controls),
    }
}

pub(crate) fn resources_at(
    state: &GameState,
    context: EngineContext<'_>,
    coordinate: HexCoord,
) -> BTreeSet<ResourceType> {
    context
        .map()
        .tile_at(coordinate)
        .into_iter()
        .flat_map(|tile| super::deposits::tile_resources(state, tile))
        .map(domain_resource)
        .collect()
}

/// Only the owner sees extraction forecasts, and only for deposits they already know.
pub(crate) fn extraction_after_repair(
    state: &GameState,
    context: EngineContext<'_>,
    improvement: &aonw_domain::FieldImprovement,
) -> Option<ResourceType> {
    let owner = context.actor_player_id();
    improvement_owner(state, owner, improvement)?;
    let research = state.research().players().get(owner)?;
    let technology = TechnologyUnlockQuery::new(context.ruleset(), research);
    resources_at(state, context, improvement.coordinate())
        .into_iter()
        .find(|&resource| extracts(improvement.kind(), resource, technology))
}

fn extracts(
    kind: FieldImprovementKind,
    resource: ResourceType,
    technology: TechnologyUnlockQuery<'_>,
) -> bool {
    extraction_improvement(resource) == Some(kind) && technology.is_resource_revealed(resource)
}

const fn extraction_improvement(resource: ResourceType) -> Option<FieldImprovementKind> {
    match resource {
        ResourceType::Oil => Some(FieldImprovementKind::OilWell),
        ResourceType::Aluminium => Some(FieldImprovementKind::BauxiteMine),
        ResourceType::Wheat
        | ResourceType::Fish
        | ResourceType::Deer
        | ResourceType::Sheep
        | ResourceType::Rice
        | ResourceType::Cow
        | ResourceType::Apple
        | ResourceType::Banana
        | ResourceType::Citrus
        | ResourceType::Gold
        | ResourceType::Silver
        | ResourceType::Gems
        | ResourceType::Silk
        | ResourceType::Spices
        | ResourceType::Cotton
        | ResourceType::Grapes
        | ResourceType::Ivory
        | ResourceType::Pearls
        | ResourceType::Coffee
        | ResourceType::Cocoa
        | ResourceType::Tobacco
        | ResourceType::Sugar
        | ResourceType::Iron
        | ResourceType::Coal
        | ResourceType::Uranium
        | ResourceType::Horses
        | ResourceType::Marble => None,
    }
}

pub(crate) const fn domain_resource(resource: aonw_content::ResourceType) -> ResourceType {
    match resource {
        aonw_content::ResourceType::Wheat => ResourceType::Wheat,
        aonw_content::ResourceType::Fish => ResourceType::Fish,
        aonw_content::ResourceType::Deer => ResourceType::Deer,
        aonw_content::ResourceType::Sheep => ResourceType::Sheep,
        aonw_content::ResourceType::Rice => ResourceType::Rice,
        aonw_content::ResourceType::Cow => ResourceType::Cow,
        aonw_content::ResourceType::Apple => ResourceType::Apple,
        aonw_content::ResourceType::Banana => ResourceType::Banana,
        aonw_content::ResourceType::Citrus => ResourceType::Citrus,
        aonw_content::ResourceType::Gold => ResourceType::Gold,
        aonw_content::ResourceType::Silver => ResourceType::Silver,
        aonw_content::ResourceType::Gems => ResourceType::Gems,
        aonw_content::ResourceType::Silk => ResourceType::Silk,
        aonw_content::ResourceType::Spices => ResourceType::Spices,
        aonw_content::ResourceType::Cotton => ResourceType::Cotton,
        aonw_content::ResourceType::Grapes => ResourceType::Grapes,
        aonw_content::ResourceType::Ivory => ResourceType::Ivory,
        aonw_content::ResourceType::Pearls => ResourceType::Pearls,
        aonw_content::ResourceType::Coffee => ResourceType::Coffee,
        aonw_content::ResourceType::Cocoa => ResourceType::Cocoa,
        aonw_content::ResourceType::Tobacco => ResourceType::Tobacco,
        aonw_content::ResourceType::Sugar => ResourceType::Sugar,
        aonw_content::ResourceType::Iron => ResourceType::Iron,
        aonw_content::ResourceType::Coal => ResourceType::Coal,
        aonw_content::ResourceType::Oil => ResourceType::Oil,
        aonw_content::ResourceType::Aluminium => ResourceType::Aluminium,
        aonw_content::ResourceType::Uranium => ResourceType::Uranium,
        aonw_content::ResourceType::Horses => ResourceType::Horses,
        aonw_content::ResourceType::Marble => ResourceType::Marble,
    }
}

impl std::error::Error for EconomyQueryError {}

pub(crate) fn query_city_yield(
    state: &GameState,
    context: EngineContext<'_>,
    query: CityYieldQuery<'_>,
) -> Result<CityYieldBreakdown, EconomyQueryError> {
    if state.revision().get() != query.expected_revision() {
        return Err(EconomyQueryError::Rejected(
            CommandRejectionCode::StaleRevision,
        ));
    }
    let city = state
        .city(query.city_id())
        .ok_or(EconomyQueryError::Rejected(
            CommandRejectionCode::CityNotFound,
        ))?;
    if !context.can_act() || city.owner_player_id() != context.actor_player_id() {
        return Err(EconomyQueryError::Rejected(
            CommandRejectionCode::CityNotControlled,
        ));
    }

    let balance = context.ruleset().economy();
    let worked = effective_city_worked_hexes(state, city, context);
    let assigned = assigned_worker_hexes(state, city);
    let mut full_yield_hexes = worked.iter().copied().collect::<BTreeSet<_>>();
    full_yield_hexes.extend(assigned.iter().copied());

    let mut contributions = Vec::new();
    push_contribution(
        &mut contributions,
        CityYieldContributionKind::Center,
        city.center(),
        from_content(balance.city_center_yield()),
    );
    for coordinate in &worked {
        let value = tile_yield(state, context, *coordinate)?;
        push_contribution(
            &mut contributions,
            CityYieldContributionKind::Population,
            *coordinate,
            value,
        );
    }
    for coordinate in &assigned {
        let tile = tile_yield(state, context, *coordinate)?;
        let value = worker_contribution(tile, worked.binary_search(coordinate).is_ok())?;
        if value != YieldValue::default() {
            push_contribution(
                &mut contributions,
                CityYieldContributionKind::Worker,
                *coordinate,
                value,
            );
        }
    }
    let (numerator, denominator) = balance.passive_improvement_scale();
    for improvement in state.field_improvements() {
        let coordinate = improvement.coordinate();
        if improvement.is_pillaged()
            || coordinate == city.center()
            || !city.controls(coordinate)
            || full_yield_hexes.contains(&coordinate)
        {
            continue;
        }
        let value = scaled_rounded_up(
            improvement_yield(context, improvement.kind())?,
            numerator,
            denominator,
        )?;
        if value != YieldValue::default() {
            push_contribution(
                &mut contributions,
                CityYieldContributionKind::PassiveImprovement,
                coordinate,
                value,
            );
        }
    }
    let artifact = artifact_yield(state, city)?;
    if artifact != YieldValue::default() {
        push_contribution(
            &mut contributions,
            CityYieldContributionKind::Artifact,
            city.center(),
            artifact,
        );
    }

    let total = contributions
        .iter()
        .try_fold(YieldValue::default(), |sum, contribution| {
            checked_add(sum, contribution.value())
        })?;
    Ok(CityYieldBreakdown::new(
        city.id().clone(),
        contributions,
        total,
    ))
}

fn assigned_worker_hexes(state: &GameState, city: &City) -> Vec<HexCoord> {
    state
        .units()
        .iter()
        .filter(|unit| {
            unit.kind() == UnitKind::Worker && unit.owner_player_id() == city.owner_player_id()
        })
        .filter_map(|unit| {
            let coordinate = unit.activity().worker_assignment()?;
            (unit.position() == coordinate
                && coordinate != city.center()
                && city.controls(coordinate)
                && state
                    .infrastructure()
                    .field_improvement_at(coordinate)
                    .is_some_and(aonw_domain::FieldImprovement::is_operational))
            .then_some(coordinate)
        })
        .collect::<BTreeSet<_>>()
        .into_iter()
        .collect()
}

fn artifact_yield(state: &GameState, city: &City) -> Result<YieldValue, EconomyQueryError> {
    state
        .artifacts()
        .iter()
        .filter(|artifact| {
            matches!(artifact.location(), WorldArtifactLocation::Stored(city_id) if city_id == city.id())
        })
        .try_fold(YieldValue::default(), |sum, artifact| {
            checked_add(sum, artifact_type_yield(artifact.artifact_type()))
        })
}

const fn artifact_type_yield(artifact: WorldArtifactType) -> YieldValue {
    match artifact {
        WorldArtifactType::AncientImperialCrown => YieldValue::new(0, 0, 0, 1),
        WorldArtifactType::AstronomersTablets | WorldArtifactType::HeroSword => {
            YieldValue::new(0, 0, 0, 0)
        }
        WorldArtifactType::ProphetMask | WorldArtifactType::QueensMirror => {
            YieldValue::new(0, 0, 1, 0)
        }
        WorldArtifactType::MerchantsSeal => YieldValue::new(0, 0, 2, 0),
        WorldArtifactType::FirstPeoplesChronicle => YieldValue::new(1, 0, 0, 0),
        WorldArtifactType::TempleReliquary => YieldValue::new(1, 0, 0, 1),
    }
}

fn push_contribution(
    contributions: &mut Vec<CityYieldContribution>,
    kind: CityYieldContributionKind,
    coordinate: HexCoord,
    value: YieldValue,
) {
    contributions.push(CityYieldContribution::new(kind, coordinate, value));
}

use aonw_domain::{
    City, DiplomacyState, FieldImprovementKind, FogOfWarState, FogVisibility, GameState,
    InfrastructureState, InteractionState, PendingInteraction, StateRevision, Unit, UnitKind,
    WorkerJob,
};

use super::cancellation::{WorkerCancellationKind, validate_cancellation, validate_worker_control};
use super::model::{
    AssignWorkerToHexCommand, BlockedWorkerImprovement, BuildRoadCommand,
    CancelWorkerAssignmentCommand, CancelWorkerJobCommand, ConfirmWorkerImprovementCommand,
    RoadOption, SelectWorkerImprovementCommand, WorkerImprovementBlocker as Blocker,
    WorkerImprovementOption, WorkerOptions, WorkerOptionsQuery,
};
use crate::movement::{MovementCost, terrain_entry_cost};
use crate::{CommandRejectionCode, EngineContext, TechnologyUnlockQuery};

/// Corrupt content/state failure or a normal worker rejection.
#[derive(Clone, Debug, Eq, PartialEq)]
pub(crate) enum WorkerRuleError {
    Rejected(CommandRejectionCode),
    Economy(crate::EconomyQueryError),
}

impl From<CommandRejectionCode> for WorkerRuleError {
    fn from(value: CommandRejectionCode) -> Self {
        Self::Rejected(value)
    }
}

impl From<crate::EconomyQueryError> for WorkerRuleError {
    fn from(value: crate::EconomyQueryError) -> Self {
        Self::Economy(value)
    }
}

/// Atomic replacement produced by a worker command.
pub(crate) enum WorkerMutation {
    Update(Box<WorkerUpdate>),
}

pub(crate) struct WorkerUpdate {
    pub(crate) revision: StateRevision,
    pub(crate) units: Vec<Unit>,
    pub(crate) infrastructure: InfrastructureState,
    pub(crate) interaction: InteractionState,
    pub(crate) fog_of_war: FogOfWarState,
    pub(crate) diplomacy: DiplomacyState,
    pub(crate) events: Box<[crate::DomainEvent]>,
    pub(crate) evidence: Option<crate::ExecutionEvidence>,
}

pub(crate) fn apply_select(
    state: &GameState,
    context: EngineContext<'_>,
    command: SelectWorkerImprovementCommand<'_>,
) -> Result<WorkerMutation, WorkerRuleError> {
    validate_revision(state, command.expected_revision())?;
    start_improvement(state, context, command.unit_id(), command.improvement())
}

pub(crate) fn apply_confirm(
    state: &GameState,
    context: EngineContext<'_>,
    command: ConfirmWorkerImprovementCommand<'_>,
) -> Result<WorkerMutation, WorkerRuleError> {
    validate_revision(state, command.expected_revision())?;
    let pending = matching_pending(state, command.unit_id());
    let improvement = command
        .improvement()
        .or_else(|| pending.and_then(|pending| pending.1))
        .ok_or(CommandRejectionCode::WorkerImprovementNotSelected)?;
    if let Some((owner, _)) = pending
        && owner != context.actor_player_id()
    {
        return Err(CommandRejectionCode::WorkerActionNotControlled.into());
    }
    start_improvement(state, context, command.unit_id(), improvement)
}

pub(crate) fn apply_cancel_job(
    state: &GameState,
    context: EngineContext<'_>,
    command: CancelWorkerJobCommand<'_>,
) -> Result<WorkerMutation, WorkerRuleError> {
    validate_revision(state, command.expected_revision())?;
    let unit = state
        .unit(command.unit_id())
        .ok_or(CommandRejectionCode::WorkerNotFound)?;
    validate_cancellation(state, context, unit, WorkerCancellationKind::Job)?;
    update_unit(
        state,
        unit.with_worker_job(None),
        clear_worker_pending(state, unit),
    )
}

pub(crate) fn apply_assign(
    state: &GameState,
    context: EngineContext<'_>,
    command: AssignWorkerToHexCommand<'_>,
) -> Result<WorkerMutation, WorkerRuleError> {
    validate_revision(state, command.expected_revision())?;
    let unit = controlled_worker(state, context, command.unit_id())?;
    assignment_city(state, context, unit, unit.position(), true)
        .ok_or(CommandRejectionCode::WorkerAssignmentUnavailable)?;
    update_unit(
        state,
        unit.after_worker_assigned(unit.position()),
        clear_worker_pending(state, unit),
    )
}

pub(crate) fn apply_cancel_assignment(
    state: &GameState,
    context: EngineContext<'_>,
    command: CancelWorkerAssignmentCommand<'_>,
) -> Result<WorkerMutation, WorkerRuleError> {
    validate_revision(state, command.expected_revision())?;
    let unit = state
        .unit(command.unit_id())
        .ok_or(CommandRejectionCode::WorkerNotFound)?;
    validate_cancellation(state, context, unit, WorkerCancellationKind::Assignment)?;
    update_unit(
        state,
        unit.after_worker_assignment_cancelled(),
        clear_worker_pending(state, unit),
    )
}

pub(crate) fn apply_build_road(
    state: &GameState,
    context: EngineContext<'_>,
    command: BuildRoadCommand<'_>,
) -> Result<WorkerMutation, WorkerRuleError> {
    validate_revision(state, command.expected_revision())?;
    let unit = controlled_worker(state, context, command.unit_id())?;
    if command.report_stop && command.bypass_target().is_none() {
        return Err(CommandRejectionCode::WorkerRoadUnavailable.into());
    }
    if let Some(destination) = command.destination() {
        return super::road_execution::begin(state, context, unit, destination, command);
    }
    let turns = validate_road(state, context, unit, unit.position(), true)?;
    let job = WorkerJob::RoadConstruction {
        target: unit.position(),
        remaining_turns: turns,
        total_turns: turns,
    };
    update_unit(
        state,
        unit.after_worker_job_started(job),
        clear_worker_pending(state, unit),
    )
}

pub(crate) fn query_options(
    state: &GameState,
    context: EngineContext<'_>,
    query: WorkerOptionsQuery<'_>,
) -> Result<WorkerOptions, WorkerRuleError> {
    validate_revision(state, query.expected_revision())?;
    let unit = controlled_worker(state, context, query.unit_id())?;
    let mut improvements = Vec::new();
    let disclose = unit.kind() == UnitKind::Worker
        && context.visibility_at(unit.position()) == FogVisibility::Visible;
    let balance = context.ruleset().worker();
    // Outside a city all definitions are blocked by the same requirement.
    let mut blocked = Vec::with_capacity(if disclose {
        balance.improvements().len()
    } else {
        0
    });
    let mut best = None;
    for &definition in balance.improvements() {
        let kind = definition.kind();
        if let Err(reason) = improvement_city(state, context, unit, unit.position(), kind, true) {
            if disclose {
                blocked.push(BlockedWorkerImprovement { kind, reason });
            }
            continue;
        }
        let priority = super::score::improvement_priority(definition);
        // Keep the first entry on ties, as in automation's best_improvement_at.
        if best.is_none_or(|(score, _)| priority > score) {
            best = Some((priority, improvements.len()));
        }
        improvements.push(WorkerImprovementOption::new(
            kind,
            balance.improvement_turns(definition.base_build_turns(), pace(state)),
            definition.yield_delta().into(),
        ));
    }
    if let Some((_, index)) = best {
        improvements[index].recommended = true;
    }
    let can_assign = assignment_city(state, context, unit, unit.position(), true).is_some();
    let road = match validate_road(state, context, unit, unit.position(), true) {
        Ok(turns) => RoadOption::Available(turns),
        Err(code) if disclose => RoadOption::Blocked(code),
        Err(_) => RoadOption::Undisclosed,
    };
    let automation = match super::automation::plan_automation(state, context, unit) {
        Ok(option) => Some(option),
        Err(WorkerRuleError::Rejected(_)) => None,
        Err(error) => return Err(error),
    };
    Ok(WorkerOptions::new(
        state.revision().get(),
        unit,
        improvements,
        blocked,
        can_assign,
        road,
        automation,
    )
    .with_road_plans(super::road_planning::options(state, context, unit)))
}

pub(super) fn start_improvement(
    state: &GameState,
    context: EngineContext<'_>,
    unit_id: &aonw_domain::UnitId,
    improvement: FieldImprovementKind,
) -> Result<WorkerMutation, WorkerRuleError> {
    let unit = controlled_worker(state, context, unit_id)?;
    improvement_city(state, context, unit, unit.position(), improvement, true)
        .map_err(|_| CommandRejectionCode::WorkerImprovementUnavailable)?;
    let definition = context
        .ruleset()
        .worker()
        .improvement(improvement)
        .ok_or(CommandRejectionCode::WorkerImprovementUnavailable)?;
    let turns = context
        .ruleset()
        .worker()
        .improvement_turns(definition.base_build_turns(), pace(state));
    let job = WorkerJob::FieldImprovement {
        target: unit.position(),
        improvement,
        remaining_turns: turns,
        total_turns: turns,
    };
    update_unit(
        state,
        unit.after_worker_job_started(job),
        clear_worker_pending(state, unit),
    )
}

pub(super) fn improvement_city<'state>(
    state: &'state GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    target: aonw_domain::HexCoord,
    improvement: FieldImprovementKind,
    require_ready: bool,
) -> Result<&'state City, Blocker> {
    if unit.kind() != UnitKind::Worker
        || require_ready
            && (unit.activity().blocks_manual_movement()
                || !unit.movement_units().is_positive()
                || unit.queued_path().is_some())
    {
        return Err(Blocker::Unavailable);
    }
    let tile = context.map().tile_at(target).ok_or(Blocker::Unavailable)?;
    let controller = state.city_controlling(target);
    if controller.is_some_and(|city| city.center() == target) {
        return Err(Blocker::CityCenter);
    }
    if state
        .infrastructure()
        .field_improvement_at(target)
        .is_some()
    {
        return Err(Blocker::AlreadyImproved);
    }
    let city = controller
        .filter(|city| city.owner_player_id() == unit.owner_player_id())
        .ok_or(Blocker::NotControlled)?;
    let definition = context
        .ruleset()
        .worker()
        .improvement(improvement)
        .ok_or(Blocker::Unavailable)?;
    if !definition.required_base_terrains().is_empty()
        && !definition
            .required_base_terrains()
            .contains(&tile.yield_terrain())
    {
        return Err(Blocker::RequiresTerrain);
    }
    if definition.requires_river()
        && !tile
            .terrain_tags()
            .contains(&aonw_content::TerrainType::River)
    {
        return Err(Blocker::RequiresRiver);
    }
    let research = state
        .research()
        .players()
        .get(unit.owner_player_id())
        .ok_or(Blocker::Unavailable)?;
    let tech = TechnologyUnlockQuery::new(context.ruleset(), research);
    let required = definition.required_resources();
    if !required.is_empty()
        && !crate::economy::deposits::tile_resources(state, tile)
            .any(|resource| required.contains(&resource))
    {
        return Err(Blocker::RequiresResource);
    }
    if !tech.is_improvement_unlocked(improvement) {
        // A locked improvement must look the same with and without a hidden deposit.
        if !required.is_empty()
            && !crate::economy::deposits::tile_resources(state, tile).any(|resource| {
                required.contains(&resource)
                    && tech.is_resource_revealed(crate::economy::rules::domain_resource(resource))
            })
        {
            return Err(Blocker::RequiresResource);
        }
        return Err(Blocker::RequiresResearch);
    }
    Ok(city)
}

pub(super) fn assignment_city<'state>(
    state: &'state GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    target: aonw_domain::HexCoord,
    require_ready: bool,
) -> Option<&'state City> {
    if unit.kind() != UnitKind::Worker
        || require_ready && unit.activity().blocks_manual_movement()
        || require_ready && !unit.movement_units().is_positive()
        || require_ready && unit.queued_path().is_some()
        || context.map().tile_at(target).is_none()
        || state
            .field_improvements()
            .iter()
            .all(|value| value.coordinate() != target)
        || state.units().iter().any(|other| {
            other.id() != unit.id()
                && other.owner_player_id() == unit.owner_player_id()
                && other.activity().worker_assignment() == Some(target)
        })
    {
        return None;
    }
    let city = state.cities().iter().find(|city| {
        city.owner_player_id() == unit.owner_player_id()
            && city.center() != target
            && city.controls(target)
    })?;
    let assigned = state
        .units()
        .iter()
        .filter(|other| {
            other.owner_player_id() == unit.owner_player_id()
                && other
                    .activity()
                    .worker_assignment()
                    .is_some_and(|coordinate| city.controls(coordinate))
        })
        .count();
    (assigned
        < usize::try_from(
            context
                .ruleset()
                .worker()
                .assignment_limit(city.population()),
        )
        .unwrap_or(usize::MAX))
    .then_some(city)
}

pub(super) fn validate_road(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    target: aonw_domain::HexCoord,
    require_ready: bool,
) -> Result<u32, CommandRejectionCode> {
    if unit.kind() != UnitKind::Worker
        || require_ready && unit.activity().blocks_manual_movement()
        || require_ready && !unit.movement_units().is_positive()
        || require_ready && unit.queued_path().is_some()
    {
        return Err(CommandRejectionCode::WorkerRoadUnavailable);
    }
    let tile = context
        .map()
        .tile_at(target)
        .ok_or(CommandRejectionCode::WorkerRoadUnavailable)?;
    if state.transport_network().at(target).is_some() {
        return Err(CommandRejectionCode::RoadConstructionExistingRoad);
    }
    if state.city_at(target).is_some() {
        return Err(CommandRejectionCode::RoadConstructionCity);
    }
    if let Some(controller) = state.city_controlling(target)
        && controller.owner_player_id() != unit.owner_player_id()
    {
        return Err(CommandRejectionCode::RoadConstructionEnemyTerritory);
    }
    if matches!(
        terrain_entry_cost(tile, aonw_domain::UnitMovementDomain::Land),
        MovementCost::Blocked
    ) {
        return Err(CommandRejectionCode::RoadConstructionImpassableTerrain);
    }
    Ok(context.ruleset().worker().road_build_turns(pace(state)))
}

fn controlled_worker<'state>(
    state: &'state GameState,
    context: EngineContext<'_>,
    unit_id: &aonw_domain::UnitId,
) -> Result<&'state Unit, WorkerRuleError> {
    let unit = state
        .unit(unit_id)
        .ok_or(CommandRejectionCode::WorkerNotFound)?;
    validate_worker_control(context, unit)?;
    Ok(unit)
}

fn validate_revision(state: &GameState, expected: u64) -> Result<(), WorkerRuleError> {
    if state.revision().get() == expected {
        Ok(())
    } else {
        Err(CommandRejectionCode::StaleRevision.into())
    }
}

fn pace(state: &GameState) -> aonw_domain::PaceProfile {
    state
        .match_lifecycle()
        .identity()
        .match_rules()
        .game_length()
        .pace_profile()
}

fn matching_pending<'state>(
    state: &'state GameState,
    unit_id: &aonw_domain::UnitId,
) -> Option<(&'state aonw_domain::PlayerId, Option<FieldImprovementKind>)> {
    match state.interaction().pending()? {
        PendingInteraction::WorkerActionSelection {
            owner_player_id,
            unit_id: selected,
            improvement,
        } if selected == unit_id => Some((owner_player_id, *improvement)),
        _ => None,
    }
}

pub(super) fn clear_worker_pending(state: &GameState, unit: &Unit) -> InteractionState {
    let interaction = state.interaction().clone();
    if matches!(
        interaction.pending(),
        Some(PendingInteraction::WorkerActionSelection { unit_id, .. }) if unit_id == unit.id()
    ) {
        interaction.with_pending(None)
    } else {
        interaction
    }
}

pub(super) fn update_unit(
    state: &GameState,
    replacement: Unit,
    interaction: InteractionState,
) -> Result<WorkerMutation, WorkerRuleError> {
    let revision = state
        .revision()
        .checked_next()
        .ok_or(CommandRejectionCode::StateRevisionOverflow)?;
    let mut units = state.units().to_vec();
    let target = units
        .iter_mut()
        .find(|unit| unit.id() == replacement.id())
        .ok_or(CommandRejectionCode::WorkerNotFound)?;
    *target = replacement;
    Ok(WorkerMutation::Update(Box::new(WorkerUpdate {
        revision,
        units,
        infrastructure: state.infrastructure().clone(),
        interaction,
        fog_of_war: state.fog_of_war().clone(),
        diplomacy: state.diplomacy().clone(),
        events: Box::new([]),
        evidence: None,
    })))
}

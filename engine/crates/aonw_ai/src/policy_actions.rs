use aonw_domain::{HexCoord, UnitKind, UnitPosture};
use aonw_engine::TechnologyAvailability;
use aonw_local_runtime::{
    ArtifactCommandRequest, CityFoundingOptionsRequest, CityFoundingPreview, DiplomacyRequest,
    FoundCityRequest, LocalRuntime, PendingActionView, PlayerViewSnapshot, ResearchOptionsRequest,
    RuntimeError, RuntimeQuery, RuntimeQueryResult, SelectTechnologyRequest, TurnCommandRequest,
    UnitActionRequest, WorkerImprovementRequest,
};

use crate::{
    AiProfile, PlannedCommand, StrategicAssessment,
    policy_scoring::{accept_proposal, message_response, research_utility},
};

macro_rules! query_variant {
    ($value:expr, $pattern:pat => $result:expr, $message:literal) => {{
        match $value {
            $pattern => $result,
            _ => unreachable!($message),
        }
    }};
}

macro_rules! runtime_result {
    ($value:expr) => {{
        match $value {
            Ok(value) => value,
            Err(error) => return Err(error),
        }
    }};
}

macro_rules! some_or_continue {
    ($value:expr) => {{
        match $value {
            Some(value) => value,
            None => continue,
        }
    }};
}

mod artifacts;
mod economy;
mod recovery;
mod settlement;
mod tactical;
mod trade;

use economy::{production_command, worker_command, worker_selection_command};
use tactical::{combat_command, logistics_command, merchant_pending_command, movement_command};

fn occupied(snapshot: &PlayerViewSnapshot, hex: HexCoord) -> bool {
    snapshot
        .units()
        .iter()
        .any(|unit| HexCoord::new(unit.col(), unit.row()) == hex)
}

pub(crate) struct PolicyDecision {
    pub(crate) command: PlannedCommand,
    pub(crate) tactical_search: Option<crate::TacticalSearchEvidence>,
}

impl PolicyDecision {
    pub(super) const fn direct(command: PlannedCommand) -> Self {
        Self {
            command,
            tactical_search: None,
        }
    }

    pub(super) const fn searched(
        command: PlannedCommand,
        tactical_search: crate::TacticalSearchEvidence,
    ) -> Self {
        Self {
            command,
            tactical_search: Some(tactical_search),
        }
    }
}

pub(crate) fn next_policy_command(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    assessment: &StrategicAssessment,
    profile: AiProfile,
    moved: &crate::actions::MovedUnits,
) -> Result<PolicyDecision, RuntimeError> {
    if let Some(command) = pending_command(runtime, snapshot, assessment, profile)? {
        return Ok(PolicyDecision::direct(command));
    }
    if let Some(command) = diplomacy_response(snapshot, assessment, profile) {
        return Ok(PolicyDecision::direct(command));
    }
    if let Some(command) = research_command(runtime, snapshot, assessment, profile)? {
        return Ok(PolicyDecision::direct(command));
    }
    if let Some(command) = artifact_command(snapshot, moved) {
        return Ok(PolicyDecision::direct(command));
    }
    if let Some(command) = founding_command(runtime, snapshot)? {
        return Ok(PolicyDecision::direct(command));
    }
    if let Some(command) = production_command(runtime, snapshot, assessment, profile)? {
        return Ok(PolicyDecision::direct(command));
    }
    if let Some(command) = worker_command(runtime, snapshot)? {
        return Ok(PolicyDecision::direct(command));
    }
    if let Some(request) = crate::actions::garrison::relief(runtime, snapshot, moved)? {
        return Ok(PolicyDecision::direct(PlannedCommand::MoveUnit(request)));
    }
    if let Some(command) = recovery::recovery_command(runtime, snapshot, moved)? {
        return Ok(PolicyDecision::direct(command));
    }
    if let Some(command) = artifacts::movement(runtime, snapshot, moved)? {
        return Ok(PolicyDecision::direct(command));
    }
    if let Some(command) = combat_command(runtime, snapshot, profile, moved)? {
        return Ok(PolicyDecision::direct(command));
    }
    if let Some(command) = logistics_command(runtime, snapshot, moved)? {
        return Ok(PolicyDecision::direct(command));
    }
    // A hold only excludes a unit from this decision's generic movement.
    // Other units can still scout and reveal a destination in the same turn.
    let mut unavailable = std::borrow::Cow::Borrowed(moved);
    if let Some(command) = settlement::movement(runtime, snapshot, moved, |id| {
        unavailable.to_mut().insert(id.clone());
    })? {
        return Ok(PolicyDecision::direct(command));
    }
    if let Some(decision) = movement_command(runtime, snapshot, assessment, profile, &unavailable)?
    {
        return Ok(decision);
    }
    Ok(PolicyDecision::direct(PlannedCommand::EndTurn(
        TurnCommandRequest {
            expected_revision: snapshot.stamp().revision.get(),
        },
    )))
}

fn pending_command(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    assessment: &StrategicAssessment,
    profile: AiProfile,
) -> Result<Option<PlannedCommand>, RuntimeError> {
    let Some(pending) = snapshot.pending_action() else {
        return Ok(None);
    };
    let revision = snapshot.stamp().revision.get();
    match pending {
        PendingActionView::ResearchSelection => {
            research_command(runtime, snapshot, assessment, profile)
        }
        PendingActionView::WorkerActionSelection {
            unit_id,
            improvement: Some(improvement),
        } => Ok(Some(PlannedCommand::ConfirmWorkerImprovement(
            WorkerImprovementRequest {
                expected_revision: revision,
                unit_id: unit_id.clone(),
                improvement: Some(*improvement),
            },
        ))),
        PendingActionView::WorkerActionSelection {
            unit_id,
            improvement: None,
        } => worker_selection_command(runtime, revision, unit_id),
        PendingActionView::MerchantTradeRouteSelection { unit_id } => {
            merchant_pending_command(runtime, snapshot, unit_id, true)
        }
        PendingActionView::MerchantMoveToCitySelection { unit_id } => {
            merchant_pending_command(runtime, snapshot, unit_id, false)
        }
        PendingActionView::AttackTargeting { unit_id, .. }
        | PendingActionView::CommanderMergeSelection { unit_id } => {
            Ok(Some(PlannedCommand::CancelUnitAction(UnitActionRequest {
                expected_revision: revision,
                unit_id: unit_id.clone(),
            })))
        }
        // A skip records the option to undo. Cancelling it would restore
        // movement and make the planner retry the same blocked route.
        PendingActionView::UnitTurnSkip { .. }
        | PendingActionView::CityWorkedHexSelection { .. }
        | PendingActionView::CityExpansionSelection { .. } => Ok(None),
    }
}

fn research_command(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    assessment: &StrategicAssessment,
    profile: AiProfile,
) -> Result<Option<PlannedCommand>, RuntimeError> {
    let revision = snapshot.stamp().revision.get();
    let result = runtime_result!(runtime.query(&RuntimeQuery::ResearchOptions(
        ResearchOptionsRequest {
            expected_revision: revision,
        }
    )));
    let options = query_variant!(
        result,
        RuntimeQueryResult::ResearchOptions { options, .. } => options,
        "research query returns research options"
    );
    if options.active_technology().is_some() {
        return Ok(None);
    }
    Ok(options
        .options()
        .iter()
        .filter(|option| option.availability() == TechnologyAvailability::Available)
        .max_by_key(|option| {
            (
                research_utility(option, assessment, profile),
                core::cmp::Reverse(option.effective_cost()),
                core::cmp::Reverse(option.technology()),
            )
        })
        .map(|option| {
            PlannedCommand::SelectTechnology(SelectTechnologyRequest {
                expected_revision: revision,
                technology: option.technology(),
            })
        }))
}

fn diplomacy_response(
    snapshot: &PlayerViewSnapshot,
    assessment: &StrategicAssessment,
    profile: AiProfile,
) -> Option<PlannedCommand> {
    let actor = snapshot.recipient_player_id();
    let revision = snapshot.stamp().revision.get();
    if let Some(proposal) = snapshot
        .diplomacy()
        .proposals()
        .iter()
        .find(|proposal| proposal.to_player_id() == actor)
    {
        return Some(PlannedCommand::Diplomacy(DiplomacyRequest::Respond {
            expected_revision: revision,
            proposal_id: proposal.id().to_owned(),
            accepted: accept_proposal(proposal.kind(), assessment, profile),
        }));
    }
    snapshot
        .diplomacy()
        .messages()
        .iter()
        .find(|message| message.to_player_id() == actor && message.response().is_none())
        .map(|message| {
            PlannedCommand::Diplomacy(DiplomacyRequest::RespondMessage {
                expected_revision: revision,
                message_id: message.id().to_owned(),
                response: message_response(assessment.mode(), profile),
            })
        })
}

fn artifact_command(
    snapshot: &PlayerViewSnapshot,
    moved: &crate::actions::MovedUnits,
) -> Option<PlannedCommand> {
    let revision = snapshot.stamp().revision.get();
    let mut owned = snapshot
        .units()
        .iter()
        .filter_map(|unit| Some((unit, unit.owned_details()?.actions())));
    if let Some((unit, _)) = owned
        .clone()
        .find(|(_, actions)| actions.can_store_artifact)
    {
        return Some(PlannedCommand::Artifact(
            ArtifactCommandRequest::StoreInCity {
                expected_revision: revision,
                unit_id: unit.id().clone(),
                city_id: None,
            },
        ));
    }
    // Leave workers and founders on their economic tasks. A commander
    // carrying a settler troop is also a founder.
    let (unit, _) = owned.find(|(unit, actions)| {
        actions.can_excavate_artifact
            && !actions.can_offer_city_founding
            && (unit.kind() == UnitKind::Scout
                || (crate::strategy::is_military(unit.kind())
                    && !crate::actions::garrison::assignments(snapshot, moved)
                        .contains_key(unit.id())))
            && artifacts::available(unit) && snapshot.artifacts().iter().any(|artifact| {
            matches!(artifact.location(), aonw_local_runtime::PlayerArtifactLocationView::Map(at)
                    if *at == HexCoord::new(unit.col(), unit.row()))
                && crate::strategy::culture::useful(snapshot, artifact.artifact_type())
        })
    })?;
    Some(PlannedCommand::Artifact(
        ArtifactCommandRequest::StartExcavation {
            expected_revision: revision,
            unit_id: unit.id().clone(),
        },
    ))
}

fn founding_command(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
) -> Result<Option<PlannedCommand>, RuntimeError> {
    let actor = snapshot.recipient_player_id();
    let revision = snapshot.stamp().revision.get();
    for unit in snapshot.units().iter().filter(|unit| {
        unit.owner_player_id() == actor
            && crate::strategy::is_founder(unit)
            && unit.posture() == UnitPosture::Active
    }) {
        let query = CityFoundingOptionsRequest {
            expected_revision: revision,
            founder_unit_id: unit.id().clone(),
            draft: None,
        };
        let Some(controlled_hexes) = founding_territory(runtime, snapshot, query)? else {
            continue;
        };
        let request = FoundCityRequest {
            expected_revision: revision,
            founder_unit_id: unit.id().clone(),
            controlled_hexes,
        };
        return Ok(Some(PlannedCommand::FoundCity(request)));
    }
    Ok(None)
}

// Every preview adds at least one legal tile. For the first city, check
// the newly connected choices after each pick. Other cities only need
// another preview when the current ring cannot complete the draft.
fn founding_territory(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    mut request: CityFoundingOptionsRequest,
) -> Result<Option<Box<[HexCoord]>>, RuntimeError> {
    let city_count = snapshot
        .cities()
        .iter()
        .filter(|city| city.owner_player_id() == snapshot.recipient_player_id())
        .count();
    loop {
        let query = RuntimeQuery::CityFoundingOptions(request.clone());
        let Some(RuntimeQueryResult::CityFoundingOptions { options, .. }) =
            optional_query(runtime, &query)?
        else {
            return Ok(None);
        };
        let selected = options.selected_controlled_hexes();
        let pick = if city_count == 0 {
            settlement::capital_tile(runtime, snapshot, &options)?
        } else {
            None
        };
        let available = match &pick {
            Some(tile) => std::slice::from_ref(tile),
            None if city_count == 1 && settlement::open_ring(snapshot, &options) => {
                options.ranked_available_controlled_hexes()
            }
            None => options.available_controlled_hexes(),
        };
        if let Some(territory) =
            complete_controlled_hexes(options.required_controlled_hexes(), selected, available)
        {
            return Ok(Some(territory));
        }
        if available.is_empty() {
            return Ok(None);
        }
        request.draft = Some(CityFoundingPreview {
            selected_controlled_hexes: [selected, available].concat().into_boxed_slice(),
            toggle: None,
        });
    }
}

fn complete_controlled_hexes(
    required: u32,
    selected: &[HexCoord],
    available: &[HexCoord],
) -> Option<Box<[HexCoord]>> {
    let required = usize::try_from(required).unwrap_or(usize::MAX);
    let mut controlled = selected.to_vec();
    controlled.extend(
        available
            .iter()
            .copied()
            .take(required.saturating_sub(controlled.len())),
    );
    (controlled.len() == required).then(|| controlled.into_boxed_slice())
}

pub(super) fn optional_query(
    runtime: &mut LocalRuntime,
    query: &RuntimeQuery,
) -> Result<Option<RuntimeQueryResult>, RuntimeError> {
    match runtime.query(query) {
        Ok(result) => Ok(Some(result)),
        Err(RuntimeError::Query(_)) => Ok(None),
        Err(error) => Err(error),
    }
}

#[cfg(test)]
mod tests {
    use aonw_domain::HexCoord;
    use aonw_domain::UnitId;
    use aonw_local_runtime::{LocalRuntime, ReachableRequest, RuntimeError, RuntimeQuery};

    use super::{complete_controlled_hexes, optional_query};

    #[test]
    fn controlled_hex_completion_is_exact_and_bounded() {
        let selected = [HexCoord::new(0, 0)];
        let available = [HexCoord::new(1, 0), HexCoord::new(2, 0)];
        assert_eq!(
            complete_controlled_hexes(2, &selected, &available).as_deref(),
            Some(
                &selected
                    .into_iter()
                    .chain([available[0]])
                    .collect::<Vec<_>>()[..]
            )
        );
        assert_eq!(complete_controlled_hexes(4, &selected, &available), None);
    }

    #[test]
    fn optional_query_only_suppresses_typed_query_rejections() {
        let mut runtime = LocalRuntime::default();
        let error = optional_query(
            &mut runtime,
            &RuntimeQuery::Reachable(ReachableRequest {
                expected_revision: 0,
                unit_id: UnitId::new("unit-1").expect("unit"),
            }),
        )
        .expect_err("closed session is not an optional query rejection");
        assert_eq!(error, RuntimeError::SessionNotOpen);
    }
}

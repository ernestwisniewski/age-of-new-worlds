use std::collections::BTreeSet;

use aonw_content::{MapDefinition, RulesetDefinition};
use aonw_domain::{GameState, InteractionState, PlayerId, Unit, UnitKind, UnitPosture, WorkerJob};

use super::MovementProgress;
use crate::{EngineContext, ExecutionEvidence};

fn has_infrastructure_order(unit: &Unit) -> bool {
    matches!(
        unit.activity().worker_job(),
        Some(
            WorkerJob::RoadPlan { .. }
                | WorkerJob::RoadRepair { .. }
                | WorkerJob::ImprovementRepair { .. }
        )
    )
}

pub(super) fn advance_worker_automation(
    state: &GameState,
    map: &MapDefinition,
    ruleset: &RulesetDefinition,
    scope: &BTreeSet<PlayerId>,
    progress: &mut MovementProgress,
    interaction: &mut InteractionState,
) -> Result<(), crate::CommandRejectionCode> {
    let worker_ids = progress
        .units
        .iter()
        .filter(|unit| {
            scope.contains(unit.owner_player_id())
                && unit.kind() == UnitKind::Worker
                && (unit.posture() == UnitPosture::AutoWorking || has_infrastructure_order(unit))
        })
        .map(|unit| unit.id().clone())
        .collect::<Vec<_>>();
    if worker_ids.is_empty() {
        return Ok(());
    }
    let mut temporary = state
        .clone()
        .into_after_worker(
            state.revision(),
            core::mem::take(&mut progress.units),
            state.infrastructure().clone(),
            core::mem::take(interaction),
            core::mem::take(&mut progress.fog),
            core::mem::take(&mut progress.diplomacy),
        )
        .map_err(|_| crate::CommandRejectionCode::InvalidUnit)?;
    for worker_id in worker_ids {
        let current = temporary
            .unit(&worker_id)
            .cloned()
            .ok_or(crate::CommandRejectionCode::WorkerNotFound)?;
        let context = EngineContext::canonical(current.owner_player_id(), map, ruleset);
        let mutation = if has_infrastructure_order(&current) {
            match crate::worker::advance_road_plan(&temporary, context, &current) {
                Ok(None) => continue,
                Ok(Some(mutation)) => Ok(mutation),
                Err(error) => Err(error),
            }
        } else {
            let command = crate::AutomateWorkerCommand::new(state.revision().get(), &worker_id);
            crate::worker::apply_automation(&temporary, context, command)
        };
        let Ok(crate::worker::WorkerMutation::Update(update)) = mutation else {
            let replacement = if has_infrastructure_order(&current) {
                progress.invalidated_order_unit_ids.push(worker_id.clone());
                crate::worker::release_road_worker(&temporary, &current, context)
            } else {
                current.after_worker_automation_finished()
            };
            let next_interaction = temporary.interaction().clone().without_unit(&worker_id);
            temporary = temporary
                .into_after_unit_action(state.revision(), replacement, next_interaction, None)
                .map_err(|_| crate::CommandRejectionCode::InvalidUnit)?;
            continue;
        };
        let crate::worker::WorkerUpdate {
            units,
            infrastructure,
            interaction: next_interaction,
            fog_of_war,
            diplomacy,
            events,
            evidence,
            ..
        } = *update;
        progress.events.extend(events);
        match evidence {
            Some(ExecutionEvidence::WorkerAutomation(execution)) => {
                progress.executions.extend(execution.movement().cloned());
            }
            Some(ExecutionEvidence::UnitMovement(execution)) => {
                if units
                    .iter()
                    .any(|unit| unit.id() == &worker_id && !has_infrastructure_order(unit))
                {
                    progress.invalidated_order_unit_ids.push(worker_id);
                }
                progress.executions.push(execution);
            }
            _ => {}
        }
        temporary = temporary
            .into_after_worker(
                state.revision(),
                units,
                infrastructure,
                next_interaction,
                fog_of_war,
                diplomacy,
            )
            .map_err(|_| crate::CommandRejectionCode::InvalidUnit)?;
    }
    progress.units = temporary.units().to_vec();
    progress.fog = temporary.fog_of_war().clone();
    progress.diplomacy = temporary.diplomacy().clone();
    *interaction = temporary.interaction().clone();
    Ok(())
}

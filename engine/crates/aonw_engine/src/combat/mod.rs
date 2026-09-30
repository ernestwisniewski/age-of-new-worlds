mod attack_options;
mod model;
mod preparation;
mod resolution;
mod rng;
mod stats;
mod threat;
mod unit_profile;

pub use model::{
    AttackHexCommand, CombatExecution, CombatModifier, CombatModifierKind, CombatOutcome,
    CombatPreview, CombatPreviewQuery, CombatRoll, CombatStatTarget, CombatTarget,
    EffectiveCombatStats,
};
pub use rng::CombatRng;
pub use threat::unit_threatened_hexes;

use aonw_content::{MapDefinition, RulesetDefinition};
use aonw_domain::{
    CombatBatchStepUpdate, CombatState, DiplomacyState, DiplomacyStateBuildError, FogOfWarState,
    GameState, HexCoord, PlayerId, StateRevision, Unit, WorldArtifact,
};

use crate::{CommandRejectionCode, DomainEvent, EngineContext};

use preparation::prepare_combatants;
use resolution::{refresh_batch_visibility, resolve, resolve_intended};

pub(crate) use attack_options::unit_attack_options;
pub(crate) use stats::new_unit_stats;
pub(crate) use unit_profile::unit_base_attack;
pub use unit_profile::unit_max_hit_points;

pub(crate) struct CombatUpdate {
    pub revision: StateRevision,
    pub units: Vec<Unit>,
    pub cities: Vec<aonw_domain::City>,
    pub artifacts: Vec<WorldArtifact>,
    pub combat: CombatState,
    pub fog_of_war: FogOfWarState,
    pub diplomacy: DiplomacyState,
    pub events: Box<[DomainEvent]>,
    pub evidence: CombatExecution,
}

pub(crate) enum CombatApplyError {
    Rejected(CommandRejectionCode),
    Diplomacy(DiplomacyStateBuildError),
}

pub(crate) struct CombatPhaseUpdate {
    pub state: GameState,
    pub events: Box<[DomainEvent]>,
    pub executions: Box<[CombatExecution]>,
}

struct IntendedCombatUpdate {
    state_update: CombatBatchStepUpdate,
    visibility_players: Box<[PlayerId]>,
    events: Box<[DomainEvent]>,
    evidence: CombatExecution,
}

pub(crate) enum CombatPhaseError {
    Diplomacy(DiplomacyStateBuildError),
    State(aonw_domain::GameStateBuildError),
}

struct PreparedCombatants {
    attacker_index: usize,
    defender: PreparedDefender,
    attacker: EffectiveCombatStats,
    distance: u32,
}

#[derive(Clone)]
struct PreparedCombat {
    attacker_index: usize,
    target: PreparedTarget,
    target_owner: PlayerId,
    preview: CombatPreview,
}

struct PreparedDefender {
    target: PreparedTarget,
    owner: PlayerId,
    identity: CombatTarget,
    stats: EffectiveCombatStats,
}

#[derive(Clone, Copy)]
enum PreparedTarget {
    Unit(usize),
    City(usize),
}

#[derive(Clone, Copy)]
enum PreparationMode {
    Direct { expected_revision: u64 },
    Intended,
}

pub(crate) fn preview(
    state: &GameState,
    context: EngineContext<'_>,
    query: CombatPreviewQuery<'_>,
) -> Result<CombatPreview, CommandRejectionCode> {
    prepare(
        state,
        context.with_world(state),
        PreparationMode::Direct {
            expected_revision: query.expected_revision,
        },
        query.attacker_unit_id,
        query.defender,
    )
    .map(|prepared| prepared.preview)
}

pub(crate) fn apply(
    state: &GameState,
    context: EngineContext<'_>,
    command: AttackHexCommand<'_>,
) -> Result<CombatUpdate, CombatApplyError> {
    let prepared = prepare(
        state,
        context.with_world(state),
        PreparationMode::Direct {
            expected_revision: command.expected_revision,
        },
        command.attacker_unit_id,
        command.defender,
    )
    .map_err(CombatApplyError::Rejected)?;
    resolve(state, context, prepared, command.city_conquest_action)
}

pub(crate) fn resolve_intended_attacks(
    state: GameState,
    map: &MapDefinition,
    ruleset: &RulesetDefinition,
) -> Result<CombatPhaseUpdate, CombatPhaseError> {
    let mut intended = state.combat().intended_attacks().to_vec();
    intended.sort_unstable_by(|left, right| {
        left.declared_at_tick()
            .cmp(&right.declared_at_tick())
            .then_with(|| left.attacker_unit_id().cmp(right.attacker_unit_id()))
    });
    if intended.is_empty() {
        return Ok(CombatPhaseUpdate {
            state,
            events: Box::default(),
            executions: Box::default(),
        });
    }
    let mut batch = state.into_combat_resolution_batch();
    let mut events = Vec::new();
    let mut executions = Vec::new();
    for intent in intended {
        let actor = intent.declaring_player_id().clone();
        let context = EngineContext::canonical(&actor, map, ruleset);
        let update = {
            let working = batch.state();
            let Ok(prepared) = prepare(
                working,
                context.with_world(working),
                PreparationMode::Intended,
                intent.attacker_unit_id(),
                intent.defender(),
            ) else {
                continue;
            };
            match resolve_intended(working, context, prepared, intent.city_conquest_action()) {
                Ok(value) => value,
                Err(CombatApplyError::Rejected(_)) => continue,
                Err(CombatApplyError::Diplomacy(error)) => {
                    return Err(CombatPhaseError::Diplomacy(error));
                }
            }
        };
        let IntendedCombatUpdate {
            state_update,
            visibility_players,
            events: attack_events,
            evidence,
        } = update;
        events.extend(attack_events);
        executions.push(evidence);
        batch = batch
            .into_after_step(state_update)
            .map_err(CombatPhaseError::State)?;
        let (fog, diplomacy) = refresh_batch_visibility(batch.state(), map, &visibility_players);
        batch = batch.after_visibility_refresh(fog, diplomacy);
    }
    let fog = batch.state().fog_of_war().clone();
    let diplomacy = batch.state().diplomacy().clone();
    let state = batch
        .finish(fog, diplomacy)
        .map_err(CombatPhaseError::State)?;
    Ok(CombatPhaseUpdate {
        state,
        events: events.into_boxed_slice(),
        executions: executions.into_boxed_slice(),
    })
}

fn prepare(
    state: &GameState,
    context: EngineContext<'_>,
    mode: PreparationMode,
    attacker_id: &aonw_domain::UnitId,
    defender_coordinate: HexCoord,
) -> Result<PreparedCombat, CommandRejectionCode> {
    let PreparedCombatants {
        attacker_index,
        defender,
        attacker: attacker_stats,
        distance,
    } = prepare_combatants(state, context, mode, attacker_id, defender_coordinate)?;
    let attacker = &state.units()[attacker_index];
    let variance = context.ruleset().combat().variance();
    let outgoing = damage_bounds(attacker_stats.attack, defender.stats.defense, variance);
    let retaliation =
        retaliation_percent(&defender.stats, distance, context.ruleset()).map(|percent| {
            scaled_bounds(
                damage_bounds(defender.stats.attack, attacker_stats.defense, variance),
                percent,
            )
        });
    Ok(PreparedCombat {
        attacker_index,
        target: defender.target,
        target_owner: defender.owner,
        preview: CombatPreview {
            attacker_unit_id: attacker.id().clone(),
            target: defender.identity,
            distance,
            attacker: attacker_stats,
            defender: defender.stats,
            outgoing_damage: outgoing,
            retaliation_damage: retaliation,
        },
    })
}

pub(crate) fn city_max_hit_points(
    state: &GameState,
    ruleset: &RulesetDefinition,
    city: &aonw_domain::City,
) -> Option<i64> {
    stats::for_city(state, ruleset, city).map(|stats| i64::from(stats.hit_points))
}

fn damage(attack: i32, defense: i32, variance: i32) -> u32 {
    if attack <= 0 {
        0
    } else {
        u32::try_from((attack - defense + variance).max(1)).unwrap_or(u32::MAX)
    }
}

fn damage_bounds(attack: i32, defense: i32, variance: u32) -> (u32, u32) {
    let variance = i32::try_from(variance).unwrap_or(i32::MAX);
    (
        damage(attack, defense, -variance),
        damage(attack, defense, variance),
    )
}

fn scaled_bounds(bounds: (u32, u32), percent: u32) -> (u32, u32) {
    (
        scale_damage(bounds.0, percent),
        scale_damage(bounds.1, percent),
    )
}

fn scale_damage(value: u32, percent: u32) -> u32 {
    if value == 0 || percent == 0 {
        0
    } else {
        value.saturating_mul(percent).saturating_div(100).max(1)
    }
}

fn retaliation_percent(
    stats: &EffectiveCombatStats,
    distance: u32,
    ruleset: &RulesetDefinition,
) -> Option<u32> {
    if stats.attack <= 0 || stats.range < distance {
        None
    } else if distance <= 1 {
        Some(100)
    } else {
        Some(ruleset.combat().ranged_retaliation_percent().min(100))
    }
}

#[cfg(test)]
mod tests;

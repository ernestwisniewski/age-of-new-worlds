use aonw_domain::{FogVisibility, GameState, HexCoord, MovementUnits, Unit};

use crate::{CommandRejectionCode, DiplomacyPolicyQuery, EngineContext};

use super::{
    CombatTarget, PreparationMode, PreparedCombatants, PreparedDefender, PreparedTarget, stats,
};

pub(super) fn prepare_combatants(
    state: &GameState,
    context: EngineContext<'_>,
    mode: PreparationMode,
    attacker_id: &aonw_domain::UnitId,
    defender_coordinate: HexCoord,
) -> Result<PreparedCombatants, CommandRejectionCode> {
    if let PreparationMode::Direct { expected_revision } = mode
        && state.revision().get() != expected_revision
    {
        return Err(CommandRejectionCode::StaleRevision);
    }
    let attacker_index = state
        .units()
        .binary_search_by(|unit| unit.id().cmp(attacker_id))
        .ok()
        .ok_or(CommandRejectionCode::AttackerNotFound)?;
    let attacker = &state.units()[attacker_index];
    validate_attacker(state, context, mode, attacker)?;
    if !state.bounds().contains(defender_coordinate) {
        return Err(CommandRejectionCode::AttackTargetOutOfBounds);
    }
    let attacker_tile = attack_origin(state, context, attacker)?;
    if matches!(mode, PreparationMode::Direct { .. })
        && state
            .fog_of_war()
            .visibility(context.actor_player_id(), defender_coordinate)
            != FogVisibility::Visible
    {
        return Err(CommandRejectionCode::AttackTargetNotVisible);
    }
    let defender = prepare_defender(state, context, attacker, defender_coordinate)?;
    let defender_unit = match defender.target {
        PreparedTarget::Unit(index) => Some(&state.units()[index]),
        PreparedTarget::City(_) => None,
    };
    let defender_tile = context
        .map()
        .tile_at(defender_coordinate)
        .ok_or(CommandRejectionCode::AttackTargetOutOfBounds)?;
    let attacker_stats = stats::for_unit(
        state,
        context.ruleset(),
        attacker,
        stats::UnitCombatSituation {
            opponent: defender_unit,
            defended_city: None,
            attacker: true,
            terrain_tags: attacker_tile.terrain_tags(),
            opponent_terrain_tags: defender_tile.terrain_tags(),
        },
    )
    .ok_or(CommandRejectionCode::UnitDefinitionMissing)?;
    if attacker_stats.attack <= 0 {
        return Err(CommandRejectionCode::AttackerCannotAttack);
    }
    let distance =
        u32::try_from(attacker.position().distance_to(defender_coordinate)).unwrap_or(u32::MAX);
    if distance > attacker_stats.range {
        return Err(CommandRejectionCode::AttackTargetOutOfRange);
    }
    Ok(PreparedCombatants {
        attacker_index,
        defender,
        attacker: attacker_stats,
        distance,
    })
}

pub(super) fn attack_origin<'context>(
    state: &GameState,
    context: EngineContext<'context>,
    attacker: &Unit,
) -> Result<&'context aonw_content::TileDefinition, CommandRejectionCode> {
    let attacker_tile = context
        .map()
        .tile_at(attacker.position())
        .ok_or(CommandRejectionCode::AttackerOutOfBounds)?;
    let base_attacker = stats::for_unit(
        state,
        context.ruleset(),
        attacker,
        stats::UnitCombatSituation {
            opponent: None,
            defended_city: None,
            attacker: true,
            terrain_tags: attacker_tile.terrain_tags(),
            opponent_terrain_tags: &[],
        },
    )
    .ok_or(CommandRejectionCode::UnitDefinitionMissing)?;
    if base_attacker.attack <= 0 {
        return Err(CommandRejectionCode::AttackerCannotAttack);
    }
    Ok(attacker_tile)
}

pub(super) fn validate_attacker(
    state: &GameState,
    context: EngineContext<'_>,
    mode: PreparationMode,
    attacker: &Unit,
) -> Result<(), CommandRejectionCode> {
    if attacker.owner_player_id() != context.actor_player_id()
        || matches!(mode, PreparationMode::Direct { .. }) && !context.can_act()
    {
        return Err(CommandRejectionCode::AttackerNotControlled);
    }
    if matches!(mode, PreparationMode::Direct { .. })
        && attacker.activity().blocks_manual_movement()
    {
        return Err(CommandRejectionCode::AttackerUnavailable);
    }
    if matches!(mode, PreparationMode::Direct { .. })
        && attacker.movement_units() == MovementUnits::ZERO
    {
        return Err(CommandRejectionCode::AttackerExhausted);
    }
    if !state.bounds().contains(attacker.position()) {
        return Err(CommandRejectionCode::AttackerOutOfBounds);
    }
    Ok(())
}

fn prepare_defender(
    state: &GameState,
    context: EngineContext<'_>,
    attacker: &Unit,
    coordinate: HexCoord,
) -> Result<PreparedDefender, CommandRejectionCode> {
    let target = state
        .units_at(coordinate)
        .find(|unit| unit.id() != attacker.id())
        .and_then(|unit| {
            state
                .units()
                .binary_search_by(|candidate| candidate.id().cmp(unit.id()))
                .ok()
        })
        .map(PreparedTarget::Unit)
        .or_else(|| {
            state
                .city_at(coordinate)
                .and_then(|city| {
                    state
                        .cities()
                        .binary_search_by(|candidate| candidate.id().cmp(city.id()))
                        .ok()
                })
                .map(PreparedTarget::City)
        })
        .ok_or(CommandRejectionCode::AttackTargetNotFound)?;
    match target {
        PreparedTarget::Unit(index) => {
            let defender = &state.units()[index];
            if defender.owner_player_id() == attacker.owner_player_id() {
                return Err(CommandRejectionCode::AttackTargetNotEnemy);
            }
            require_attack_policy(state, attacker, defender.owner_player_id())?;
            let tile = context
                .map()
                .tile_at(defender.position())
                .ok_or(CommandRejectionCode::AttackTargetOutOfBounds)?;
            let attacker_tile = context
                .map()
                .tile_at(attacker.position())
                .ok_or(CommandRejectionCode::AttackerOutOfBounds)?;
            let defended_city = state.cities().iter().find(|city| {
                city.center() == defender.position()
                    && city.owner_player_id() == defender.owner_player_id()
            });
            let defender_stats = stats::for_unit(
                state,
                context.ruleset(),
                defender,
                stats::UnitCombatSituation {
                    opponent: Some(attacker),
                    defended_city,
                    attacker: false,
                    terrain_tags: tile.terrain_tags(),
                    opponent_terrain_tags: attacker_tile.terrain_tags(),
                },
            )
            .ok_or(CommandRejectionCode::UnitDefinitionMissing)?;
            Ok(PreparedDefender {
                target,
                owner: defender.owner_player_id().clone(),
                identity: CombatTarget::Unit(defender.id().clone()),
                stats: defender_stats,
            })
        }
        PreparedTarget::City(index) => {
            let city = &state.cities()[index];
            if city.owner_player_id() == attacker.owner_player_id() {
                return Err(CommandRejectionCode::AttackTargetNotEnemy);
            }
            require_attack_policy(state, attacker, city.owner_player_id())?;
            let city_stats = stats::for_city(state, context.ruleset(), city)
                .ok_or(CommandRejectionCode::UnitDefinitionMissing)?;
            Ok(PreparedDefender {
                target,
                owner: city.owner_player_id().clone(),
                identity: CombatTarget::City(city.id().clone()),
                stats: city_stats,
            })
        }
    }
}

fn require_attack_policy(
    state: &GameState,
    attacker: &Unit,
    defender_owner: &aonw_domain::PlayerId,
) -> Result<(), CommandRejectionCode> {
    let policy = DiplomacyPolicyQuery::between(state, attacker.owner_player_id(), defender_owner)
        .map_err(|_| CommandRejectionCode::AttackTargetProtectedByTreaty)?;
    if policy.can_attack() {
        Ok(())
    } else {
        Err(CommandRejectionCode::AttackTargetProtectedByTreaty)
    }
}

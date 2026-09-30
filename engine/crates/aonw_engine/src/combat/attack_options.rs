use std::collections::BTreeSet;

use aonw_domain::{FogVisibility, GameState, Unit};

use crate::{CommandRejectionCode, EngineContext, UnitAttackOptions, UnitAttackTarget};

use super::{
    PreparationMode,
    preparation::{attack_origin, prepare_combatants, validate_attacker},
};

pub(crate) fn unit_attack_options(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    lifecycle_blocker: Option<CommandRejectionCode>,
) -> UnitAttackOptions {
    let mode = PreparationMode::Direct {
        expected_revision: state.revision().get(),
    };
    let capability = attack_origin(state, context, unit);
    let supports_attack = capability.is_ok();
    let rejection_code = lifecycle_blocker.or_else(|| {
        validate_attacker(state, context, mode, unit)
            .and_then(|()| capability.map(|_| ()))
            .and_then(|()| {
                state
                    .revision()
                    .checked_next()
                    .map(|_| ())
                    .ok_or(CommandRejectionCode::StateRevisionOverflow)
            })
            .err()
    });
    if rejection_code.is_some() {
        return UnitAttackOptions {
            supports_attack,
            can_start_targeting: false,
            rejection_code,
            targets: Vec::new(),
        };
    }
    let coordinates: BTreeSet<_> = state
        .units()
        .iter()
        .filter(|candidate| candidate.owner_player_id() != context.actor_player_id())
        .map(Unit::position)
        .chain(
            state
                .cities()
                .iter()
                .filter(|candidate| candidate.owner_player_id() != context.actor_player_id())
                .map(aonw_domain::City::center),
        )
        .filter(|coordinate| {
            state
                .fog_of_war()
                .visibility(context.actor_player_id(), *coordinate)
                == FogVisibility::Visible
        })
        .collect();
    let targets = coordinates
        .into_iter()
        .filter_map(|coordinate| {
            prepare_combatants(state, context, mode, unit.id(), coordinate)
                .ok()
                .map(|prepared| UnitAttackTarget {
                    coordinate,
                    target: prepared.defender.identity,
                })
        })
        .collect();
    UnitAttackOptions {
        supports_attack,
        can_start_targeting: true,
        rejection_code: None,
        targets,
    }
}

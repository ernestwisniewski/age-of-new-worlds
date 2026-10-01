use aonw_content::RulesetDefinition;
use aonw_domain::{GameState, Unit, UnitPosture};

use crate::{CommandRejectionCode, unit_max_hit_points};

/// Whether explicit current health is below the authoritative persistent maximum.
/// This is an injury fact; fortification command availability is evaluated separately.
#[must_use]
pub fn unit_can_heal(state: &GameState, ruleset: &RulesetDefinition, unit: &Unit) -> bool {
    matches!(injury(state, ruleset, unit), Ok(Some(_)))
}

pub(crate) fn recover_fortified_unit(
    state: &GameState,
    ruleset: &RulesetDefinition,
    unit: Unit,
) -> Result<Unit, CommandRejectionCode> {
    if unit.posture() != UnitPosture::Fortified {
        return Ok(unit);
    }
    let Some((current, maximum)) = injury(state, ruleset, &unit)? else {
        return Ok(unit);
    };
    // An injury is strictly below a u32 maximum, so adding one cannot overflow.
    let healed = current + 1;
    Ok(unit.after_health_recovery((healed < maximum).then_some(healed)))
}

fn injury(
    state: &GameState,
    ruleset: &RulesetDefinition,
    unit: &Unit,
) -> Result<Option<(u32, u32)>, CommandRejectionCode> {
    let Some(current) = unit.hit_points() else {
        return Ok(None);
    };
    let maximum = unit_max_hit_points(state, ruleset, unit)
        .ok_or(CommandRejectionCode::UnitDefinitionMissing)?;
    Ok((current < maximum).then_some((current, maximum)))
}

#[cfg(test)]
mod tests;

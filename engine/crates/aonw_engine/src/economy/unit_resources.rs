use aonw_content::{RulesetDefinition, UnitProductionDefinition};
use aonw_domain::{EconomyAccountChange, EconomyState, GameState, PlayerId, ResourceType, Unit};

use super::EconomyQueryError;

pub(super) fn oil_demand(
    ruleset: &RulesetDefinition,
    units: &[Unit],
    player: &PlayerId,
) -> Result<i64, EconomyQueryError> {
    let catalog = ruleset.production();
    units
        .iter()
        .filter(|unit| unit.owner_player_id() == player)
        .try_fold(0_i64, |total, unit| {
            let upkeep = catalog
                .unit(unit.kind())
                .map_or(0, UnitProductionDefinition::oil_upkeep);
            total
                .checked_add(upkeep)
                .ok_or(EconomyQueryError::ArithmeticOverflow)
        })
}

/// Use delivered stock and the surviving units after production and movement.
/// Production reservations have already been removed from free stock.
pub(crate) fn settle_unit_resource_upkeep(
    state: &GameState,
    ruleset: &RulesetDefinition,
    economy: EconomyState,
    units: &[Unit],
    scope: &[PlayerId],
) -> Result<EconomyState, EconomyQueryError> {
    let mut changes = Vec::new();
    for player in scope {
        let Some(&available) = economy
            .strategic_resources()
            .get(player)
            .and_then(|stockpile| stockpile.amounts().get(&ResourceType::Oil))
        else {
            continue;
        };
        let consumed = available.min(oil_demand(ruleset, units, player)?);
        if consumed > 0 {
            changes.push(EconomyAccountChange::StrategicResource {
                player: player.clone(),
                resource: ResourceType::Oil,
                delta: -consumed,
            });
        }
    }
    if changes.is_empty() {
        return Ok(economy);
    }
    economy
        .try_after_changes(state.match_lifecycle().identity(), state.bounds(), changes)
        .map_err(|error| EconomyQueryError::ProjectionInvalid(error.to_string().into()))
}

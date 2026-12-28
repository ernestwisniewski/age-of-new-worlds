use aonw_content::RulesetDefinition;
use aonw_domain::{MovementUnits, Unit, UnitKind};

/// Returns the per-turn movement allowance used by the standard ruleset.
#[must_use]
pub fn maximum_movement_units(
    ruleset: &RulesetDefinition,
    kind: UnitKind,
    carries_artifact: bool,
) -> MovementUnits {
    ruleset
        .unit(kind)
        .map_or(MovementUnits::ZERO, |definition| {
            definition.maximum_movement(carries_artifact)
        })
}

/// Shortages reduce the turn budget, not the set of passable terrain types.
pub(super) fn with_fuel_limit(maximum: MovementUnits, limited: bool) -> MovementUnits {
    if !limited || maximum.get() <= MovementUnits::PER_POINT {
        return maximum;
    }
    MovementUnits::new((maximum.get() - MovementUnits::PER_POINT).max(MovementUnits::PER_POINT))
}

/// Effective allowance for the current turn. Keep it independent of free
/// stock, which can change after the turn has started.
pub(crate) fn unit_turn_allowance(
    ruleset: &RulesetDefinition,
    unit: &Unit,
) -> Option<MovementUnits> {
    ruleset
        .maximum_movement(unit.kind(), unit.carried_artifact_id().is_some())
        .map(|maximum| with_fuel_limit(maximum, unit.fuel_limited()))
}

#[cfg(test)]
mod tests {
    use aonw_domain::{MovementUnits, UnitKind};

    use super::maximum_movement_units;
    use aonw_content::RulesetDefinition;

    #[test]
    fn standard_allowances_match_the_ruleset_balance() {
        assert_eq!(
            maximum_movement_units(RulesetDefinition::standard(), UnitKind::Commander, false),
            MovementUnits::new(10)
        );
        assert_eq!(
            maximum_movement_units(RulesetDefinition::standard(), UnitKind::Warrior, false),
            MovementUnits::new(6)
        );
        assert_eq!(
            maximum_movement_units(RulesetDefinition::standard(), UnitKind::FieldCannon, false),
            MovementUnits::new(4)
        );
        assert_eq!(
            maximum_movement_units(RulesetDefinition::standard(), UnitKind::ReconPlane, false),
            MovementUnits::new(14)
        );
        assert_eq!(
            maximum_movement_units(RulesetDefinition::standard(), UnitKind::ReconPlane, true),
            MovementUnits::new(4)
        );
    }
}

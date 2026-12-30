//! Advice for an unsupplied unit, based exclusively on its owner's current view.

use std::collections::BTreeSet;

use aonw_domain::{FogVisibility, GameState, HexCoord, MovementStep, Unit, UnitPosture};

use super::{ArmySupplyMap, SUPPLIED_RECOVERY};
use crate::{
    DiplomacyPolicy, DiplomacyPolicyQuery, EngineContext, movement, unit_threatened_hexes,
};

/// A proposed ordinary move back into the current supply network.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ArmySupplyRecovery {
    /// Fully visible route, including the unit's origin and a supplied destination.
    pub path: Vec<HexCoord>,
    /// Calendar turns including this turn, using the current movement budget.
    pub estimated_turns: u32,
    /// Complete route cost in fixed-point movement units.
    pub total_cost_units: u32,
    /// Potential health restored per turn once fortified at the destination.
    pub recovery_per_turn: u32,
}

impl ArmySupplyMap {
    pub(crate) fn find_recovery(
        &self,
        state: &GameState,
        context: EngineContext<'_>,
        unit: &Unit,
    ) -> Option<ArmySupplyRecovery> {
        let owner = unit.owner_player_id();
        let visible = |hex| state.fog_of_war().visibility(owner, hex) == FogVisibility::Visible;
        if !visible(unit.position())
            || !matches!(unit.posture(), UnitPosture::Active | UnitPosture::Fortified)
            || unit.queued_path().is_some()
            || state
                .interaction()
                .pending()
                .is_some_and(|action| action.owner_player_id() == owner)
            || state
                .interaction()
                .city_founding_draft()
                .is_some_and(|draft| draft.owner_player_id() == owner)
            || (self.city.is_empty() && self.road.is_empty())
        {
            return None;
        }
        let danger = self.danger(state, context);
        let safe = |hex| visible(hex) && !danger.contains(&hex);
        let targets = self
            .city
            .iter()
            .chain(&self.road)
            .copied()
            .filter(|&hex| safe(hex))
            .collect::<Vec<_>>();
        let steps = movement::find_safe_destination(state, context, unit, &targets, safe)?;
        let estimated_turns =
            movement::stored_route_step_turns(unit, context.ruleset(), &steps)?.last()?;
        Some(ArmySupplyRecovery {
            path: steps
                .iter()
                .copied()
                .map(MovementStep::coordinate)
                .collect(),
            estimated_turns,
            total_cost_units: steps.last()?.cumulative_cost().get(),
            recovery_per_turn: SUPPLIED_RECOVERY,
        })
    }

    fn danger(&self, state: &GameState, context: EngineContext<'_>) -> BTreeSet<HexCoord> {
        let actor = context.actor_player_id();
        let mut danger: BTreeSet<_> = self
            .blockades
            .iter()
            .chain(&self.threatened)
            .copied()
            .collect();
        for other in state.units() {
            if state.fog_of_war().visibility(actor, other.position()) != FogVisibility::Visible {
                continue;
            }
            // Even when city stacking is permitted, prefer an unoccupied stop.
            danger.insert(other.position());
            if other.owner_player_id() != actor
                && DiplomacyPolicyQuery::between(state, actor, other.owner_player_id())
                    .is_ok_and(DiplomacyPolicy::is_hostile)
            {
                danger.extend(unit_threatened_hexes(
                    state,
                    context.map(),
                    context.ruleset(),
                    other,
                    actor,
                ));
            }
        }
        danger
    }
}

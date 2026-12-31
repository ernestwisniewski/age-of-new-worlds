//! Advice for an unsupplied unit, based exclusively on its owner's current view.

use std::collections::BTreeSet;

use aonw_domain::{FogVisibility, GameState, HexCoord, MovementStep, Unit, UnitPosture};

use super::{ArmySupplyMap, ArmySupplyResolver, SUPPLIED_RECOVERY};
use crate::{
    DiplomacyPolicy, DiplomacyPolicyQuery, EngineContext, TerrainMovementPlan, movement,
    unit_threatened_hexes,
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
    fn for_return(state: &GameState, context: EngineContext<'_>, unit: &Unit) -> Option<Self> {
        let mut resolver = ArmySupplyResolver::new(state, context.map(), context.ruleset());
        let supply = resolver.for_unit(unit)?;
        if supply.source.is_some() {
            return None;
        }
        Some(resolver.map_for_unit(unit, supply))
    }

    /// The client sends a target, never a trusted route. An occupied target's
    /// approach tile must not be accepted as the requested supply destination.
    pub(crate) fn matches_recovery_order(
        state: &GameState,
        context: EngineContext<'_>,
        unit: &Unit,
        plan: &TerrainMovementPlan,
    ) -> bool {
        plan.target() == plan.destination()
            && Self::for_return(state, context, unit)
                .and_then(|map| map.find_recovery(state, context.with_world(state), unit))
                .is_some_and(|proposal| {
                    proposal.path.iter().copied().eq(plan
                        .steps()
                        .iter()
                        .copied()
                        .map(MovementStep::coordinate))
                })
    }

    /// Check both the approved itinerary and the actual route for the new
    /// movement allowance. Stop if either path crosses a newly threatened tile.
    pub(crate) fn can_continue_return(
        state: &GameState,
        context: EngineContext<'_>,
        unit: &Unit,
        plan: &TerrainMovementPlan,
    ) -> bool {
        let Some(saved) = unit.queued_path() else {
            return false;
        };
        let Some(map) = Self::for_return(state, context, unit) else {
            return false;
        };
        let target = saved.target();
        if plan.destination() != target
            || !(map.city.contains(&target) || map.road.contains(&target))
        {
            return false;
        }
        let danger = map.danger(state, context);
        let visible = |hex| {
            state.fog_of_war().visibility(unit.owner_player_id(), hex) == FogVisibility::Visible
        };
        visible(unit.position())
            && saved
                .steps()
                .iter()
                .skip(1)
                .chain(plan.steps().iter().skip(1))
                .all(|step| visible(step.coordinate()) && !danger.contains(&step.coordinate()))
    }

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

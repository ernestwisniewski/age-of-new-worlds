//! Advice for an unsupplied unit, based exclusively on its owner's current view.

use std::collections::BTreeMap;

use aonw_domain::{
    FogVisibility, GameState, HexCoord, MovementStep, QueuedMovePath, SupplyReturnStop, Unit,
    UnitPosture,
};

use super::{ArmySupplyMap, ArmySupplyResolver, ArmySupplyStatus, SUPPLIED_RECOVERY};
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

pub(crate) enum ReturnCheck {
    Continue,
    Complete,
    Stop(SupplyReturnStop),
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

    /// Recheck the approved itinerary even when the new pathfinder result
    /// is an error. For example, a visible unit may now occupy the target.
    pub(crate) fn check_return(
        state: &GameState,
        context: EngineContext<'_>,
        unit: &Unit,
        saved: &QueuedMovePath,
        plan: Option<&TerrainMovementPlan>,
    ) -> ReturnCheck {
        let mut resolver = ArmySupplyResolver::new(state, context.map(), context.ruleset());
        let Some(supply) = resolver.for_unit(unit).filter(|s| s.source.is_none()) else {
            return ReturnCheck::Complete;
        };
        let owner = unit.owner_player_id();
        let steps = saved
            .steps()
            .iter()
            .skip(1)
            .chain(
                plan.into_iter()
                    .flat_map(|route| route.steps().iter().skip(1)),
            )
            .copied()
            .map(MovementStep::coordinate);
        // Never diagnose an obstacle on a hex the owner can no longer see.
        if std::iter::once(unit.position())
            .chain(steps.clone())
            .any(|hex| state.fog_of_war().visibility(owner, hex) != FogVisibility::Visible)
        {
            return ReturnCheck::Stop(SupplyReturnStop::LostSight);
        }
        let target = saved.target();
        let map = resolver.map_for_unit(unit, supply);
        if !(map.city.contains(&target) || map.road.contains(&target)) {
            return ReturnCheck::Stop(
                if resolver.at_position(owner, target).status == ArmySupplyStatus::Cut {
                    SupplyReturnStop::Blockade
                } else {
                    SupplyReturnStop::SupplyLost
                },
            );
        }
        let danger = map.danger(state, context);
        for hex in steps {
            if let Some(&reason) = danger.get(&hex) {
                return ReturnCheck::Stop(reason);
            }
        }
        if plan.is_none_or(|route| route.destination() != target) {
            return ReturnCheck::Stop(SupplyReturnStop::RouteUnavailable);
        }
        ReturnCheck::Continue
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
        let safe = |hex| visible(hex) && !danger.contains_key(&hex);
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

    fn danger(
        &self,
        state: &GameState,
        context: EngineContext<'_>,
    ) -> BTreeMap<HexCoord, SupplyReturnStop> {
        let actor = context.actor_player_id();
        let mut danger = BTreeMap::new();
        for &hex in &self.threatened {
            danger.insert(hex, SupplyReturnStop::ThreatenedRoad);
        }
        // Prefer a concrete visible blocker over a threat on the same tile,
        // regardless of the order in which the units were projected.
        for other in state.units() {
            if state.fog_of_war().visibility(actor, other.position()) != FogVisibility::Visible {
                continue;
            }
            danger.insert(other.position(), SupplyReturnStop::Occupied);
            if other.owner_player_id() != actor
                && DiplomacyPolicyQuery::between(state, actor, other.owner_player_id())
                    .is_ok_and(DiplomacyPolicy::is_hostile)
            {
                for hex in
                    unit_threatened_hexes(state, context.map(), context.ruleset(), other, actor)
                {
                    danger.entry(hex).or_insert(SupplyReturnStop::EnemyRange);
                }
            }
        }
        for &hex in &self.blockades {
            danger.insert(hex, SupplyReturnStop::Blockade);
        }
        danger
    }
}

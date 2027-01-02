use aonw_domain::{GameState, HexCoord, MovementUnits, TransportCondition, Unit, UnitId};

use crate::{CommandRejectionCode, EngineContext, GameEngine, worker::WorkerCancellationKind};

mod improvement;
mod orders;
pub use improvement::ImprovementImpact;
pub use orders::QueuedUnitMove;

/// Revision-bound inspection of one recipient-owned unit's routine actions.
#[derive(Clone, Copy, Debug)]
pub struct UnitActionOptionsQuery<'query> {
    expected_revision: u64,
    unit_id: &'query UnitId,
    include_supply_map: bool,
}

impl<'query> UnitActionOptionsQuery<'query> {
    /// Creates a selected-unit routine action query.
    #[must_use]
    pub const fn new(expected_revision: u64, unit_id: &'query UnitId) -> Self {
        Self {
            expected_revision,
            unit_id,
            include_supply_map: true,
        }
    }

    /// Retains the supply report but skips terrain coverage for non-map consumers.
    #[must_use]
    pub const fn without_supply_map(mut self) -> Self {
        self.include_supply_map = false;
        self
    }
}

/// One disclosed legal target, selected using canonical combat defender order.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct UnitAttackTarget {
    /// Target hex accepted by combat preview and the attack command.
    pub coordinate: HexCoord,
    /// Exact defender identity used by both operations.
    pub target: crate::CombatTarget,
}

/// Attack eligibility and disclosed targets for one controlled unit.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct UnitAttackOptions {
    /// Current offensive capability, independent of turn or movement availability.
    pub supports_attack: bool,
    /// Canonical attacker or lifecycle blocker, when unavailable.
    pub rejection_code: Option<CommandRejectionCode>,
    /// Unique disclosed legal target hexes in canonical coordinate order.
    pub targets: Vec<UnitAttackTarget>,
}

/// Current command affordances and facts for one controlled unit.
#[derive(Clone, Debug, Eq, PartialEq)]
#[allow(
    clippy::struct_excessive_bools,
    reason = "independent action affordances and facts"
)]
pub struct UnitActionOptions {
    /// Queried unit identity.
    pub unit_id: UnitId,
    /// Canonical attack affordance and disclosed targets.
    pub attack: UnitAttackOptions,
    /// Current fortification command passes canonical preconditions.
    pub can_fortify: bool,
    /// A land combat unit can damage the road under it this turn.
    pub can_pillage_road: bool,
    /// A worker can restore the road under it this turn.
    pub can_repair_road: bool,
    /// Connection bonuses and army deliveries affected by the available road action.
    pub road_impact: Option<crate::RoadImpact>,
    /// The actor can pillage the farm or extraction site under this unit.
    pub can_pillage_improvement: bool,
    /// The worker can restore the damaged site it occupies.
    pub can_repair_improvement: bool,
    /// Nominal field bonuses and confirmed owner extraction at the current revision.
    pub improvement_impact: Option<ImprovementImpact>,
    /// Current skip command passes canonical preconditions.
    pub can_skip: bool,
    /// Current cancellation command passes canonical preconditions.
    pub can_cancel: bool,
    /// Current explicit health is below its authoritative persistent maximum.
    pub can_heal: bool,
    /// Current supply and potential fortified recovery for a land combat unit.
    pub supply: Option<crate::ArmySupply>,
    /// Recipient-safe delivery coverage and route when requested for an eligible unit.
    pub supply_map: Option<crate::ArmySupplyMap>,
    /// Effective health, including full health when no wound is stored.
    pub hit_points: Option<u32>,
    /// Persistent maximum for this unit, including its army and research.
    pub maximum_hit_points: Option<u32>,
    /// Independent saved movement order, including native future-turn timing.
    pub queued_move: Option<QueuedUnitMove>,
    /// Canonical fortification blocker, when unavailable.
    pub fortify_rejection_code: Option<CommandRejectionCode>,
    /// Canonical skip blocker, when unavailable.
    pub skip_rejection_code: Option<CommandRejectionCode>,
    /// Canonical cancellation blocker, when unavailable.
    pub cancel_rejection_code: Option<CommandRejectionCode>,
    /// Canonical blocker for cancelling a worker job, including an absent job.
    pub worker_job_cancel_rejection_code: Option<CommandRejectionCode>,
    /// Canonical blocker for cancelling a worker assignment, including an absent assignment.
    pub worker_assignment_cancel_rejection_code: Option<CommandRejectionCode>,
    /// Unit owns the current reversible turn skip.
    pub is_turn_skipped: bool,
    /// A standing order or interaction can be cleared by cancellation.
    pub has_cancelable_order: bool,
    /// Current fixed-point movement balance.
    pub movement_units: u32,
    /// Ruleset-defined maximum balance; absent if the definition is unavailable.
    pub maximum_movement_units: Option<u32>,
    /// Engine-defined number of fixed-point units in one displayed point.
    pub movement_units_per_point: u32,
}

impl GameEngine {
    /// Inspects routine actions without disclosing foreign unit details.
    ///
    /// # Errors
    ///
    /// Rejects a stale revision, missing unit or foreign unit.
    pub fn unit_action_options(
        state: &GameState,
        context: EngineContext<'_>,
        query: UnitActionOptionsQuery<'_>,
    ) -> Result<UnitActionOptions, CommandRejectionCode> {
        if query.expected_revision != state.revision().get() {
            return Err(CommandRejectionCode::StaleRevision);
        }
        let unit = state
            .unit(query.unit_id)
            .ok_or(CommandRejectionCode::UnitNotFound)?;
        if unit.owner_player_id() != context.actor_player_id() {
            return Err(CommandRejectionCode::UnitNotControlled);
        }
        Ok(options(state, context, unit, query.include_supply_map))
    }
}

fn options(
    state: &GameState,
    context: EngineContext<'_>,
    unit: &Unit,
    include_supply_map: bool,
) -> UnitActionOptions {
    let blocked = if state.outcome().is_terminal() {
        Some(CommandRejectionCode::MatchFinished)
    } else {
        crate::application::player_action_lifecycle_rejection(
            state,
            context.actor_player_id(),
            context.can_act(),
        )
    };
    let rejection = |kind| {
        blocked.or_else(|| {
            crate::unit_action::validate_unit_action(state, context, unit, kind)
                .err()
                .map(crate::UnitActionError::code)
        })
    };
    let fortify_rejection_code = rejection(crate::unit_action::UnitActionKind::Fortify);
    let skip_rejection_code = rejection(crate::unit_action::UnitActionKind::Skip);
    let cancel_rejection_code = rejection(crate::unit_action::UnitActionKind::Cancel);
    let can_change_road =
        |condition| rejection(crate::unit_action::UnitActionKind::Road(condition)).is_none();
    let can_pillage_road = can_change_road(TransportCondition::Pillaged);
    let can_repair_road = can_change_road(TransportCondition::Operational);
    let can_pillage_improvement =
        rejection(crate::unit_action::UnitActionKind::PillageImprovement).is_none();
    let can_repair_improvement =
        rejection(crate::unit_action::UnitActionKind::RepairImprovement).is_none();
    let worker_rejection = |kind| {
        blocked.or_else(|| crate::worker::validate_cancellation(state, context, unit, kind).err())
    };
    let maximum_hit_points = crate::unit_max_hit_points(state, context.ruleset(), unit);
    // Combat treats an absent wound as full health and caps imported values.
    // Keep this derived pair out of canonical state and recipient patches.
    let hit_points = maximum_hit_points.map(|max| unit.hit_points().unwrap_or(max).min(max));
    let mut resolver = crate::ArmySupplyResolver::new(state, context.map(), context.ruleset());
    let supply = resolver.for_unit(unit);
    let supply_map = supply.filter(|_| include_supply_map).map(|report| {
        let mut overlay = resolver.map_for_unit(unit, report);
        if blocked.is_none() && report.source.is_none() {
            overlay.recovery = overlay.find_recovery(state, context.with_world(state), unit);
        }
        resolver.add_disruptions(unit, report, &mut overlay);
        overlay
    });
    UnitActionOptions {
        unit_id: unit.id().clone(),
        attack: crate::combat::unit_attack_options(state, context, unit, blocked),
        can_fortify: fortify_rejection_code.is_none(),
        can_pillage_road,
        can_repair_road,
        road_impact: if can_pillage_road {
            Some(crate::RoadImpact::pillage(state, context, unit))
        } else if can_repair_road {
            Some(crate::RoadImpact::repair(state, context, unit.position()))
        } else {
            None
        },
        can_pillage_improvement,
        can_repair_improvement,
        improvement_impact: if can_pillage_improvement || can_repair_improvement {
            ImprovementImpact::at(state, context, unit.position())
        } else {
            None
        },
        can_skip: skip_rejection_code.is_none(),
        can_cancel: cancel_rejection_code.is_none(),
        can_heal: crate::unit_can_heal(state, context.ruleset(), unit),
        supply,
        supply_map,
        hit_points,
        maximum_hit_points,
        queued_move: orders::queued_move(unit, context),
        fortify_rejection_code,
        skip_rejection_code,
        cancel_rejection_code,
        worker_job_cancel_rejection_code: worker_rejection(WorkerCancellationKind::Job),
        worker_assignment_cancel_rejection_code: worker_rejection(
            WorkerCancellationKind::Assignment,
        ),
        is_turn_skipped: state.interaction().turn_skip_restore(unit.id()).is_some(),
        has_cancelable_order: crate::unit_action::has_cancelable_order(state, unit),
        movement_units: unit.movement_units().get(),
        maximum_movement_units: crate::movement::unit_turn_allowance(context.ruleset(), unit)
            .map(MovementUnits::get),
        movement_units_per_point: MovementUnits::PER_POINT,
    }
}

#[cfg(test)]
mod tests;

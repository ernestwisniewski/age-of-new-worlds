use aonw_domain::{CityId, FieldImprovementKind, HexCoord, Unit, UnitId};

use super::{BypassReview, RoadPlan};

use crate::{CommandRejectionCode, UnitMovementExecution, YieldValue};

macro_rules! unit_command {
    ($name:ident) => {
        #[doc = "One revision-bound worker command."]
        #[derive(Clone, Copy, Debug)]
        pub struct $name<'command> {
            expected_revision: u64,
            unit_id: &'command UnitId,
        }
        impl<'command> $name<'command> {
            /// Creates the command.
            #[must_use]
            pub const fn new(expected_revision: u64, unit_id: &'command UnitId) -> Self {
                Self {
                    expected_revision,
                    unit_id,
                }
            }
            pub(crate) const fn expected_revision(self) -> u64 {
                self.expected_revision
            }
            pub(crate) const fn unit_id(self) -> &'command UnitId {
                self.unit_id
            }
        }
    };
}

unit_command!(CancelWorkerJobCommand);
unit_command!(AssignWorkerToHexCommand);
unit_command!(CancelWorkerAssignmentCommand);
/// Build one segment here, or follow the approved corridor to a city.
#[derive(Clone, Copy, Debug)]
pub struct BuildRoadCommand<'command> {
    expected_revision: u64,
    unit_id: &'command UnitId,
    destination: Option<&'command CityId>,
    bypass: Option<HexCoord>,
}

impl<'command> BuildRoadCommand<'command> {
    /// Build only at the worker's current position.
    #[must_use]
    pub const fn new(expected_revision: u64, unit_id: &'command UnitId) -> Self {
        Self {
            expected_revision,
            unit_id,
            destination: None,
            bypass: None,
        }
    }

    /// Build along the worker option for this city at the given revision.
    #[must_use]
    pub const fn to_city(
        expected_revision: u64,
        unit_id: &'command UnitId,
        destination: &'command CityId,
    ) -> Self {
        Self {
            expected_revision,
            unit_id,
            destination: Some(destination),
            bypass: None,
        }
    }

    /// Confirm a proposed supply bypass by dispatch city and last build site.
    #[must_use]
    pub const fn bypass(
        expected_revision: u64,
        unit_id: &'command UnitId,
        destination: &'command CityId,
        bypass: HexCoord,
    ) -> Self {
        Self {
            expected_revision,
            unit_id,
            destination: Some(destination),
            bypass: Some(bypass),
        }
    }

    /// The terminal build site for an explicit bypass only.
    #[must_use]
    pub const fn bypass_target(self) -> Option<HexCoord> {
        self.bypass
    }

    /// Return the target city, if planning multiple segments.
    #[must_use]
    pub const fn destination(self) -> Option<&'command CityId> {
        self.destination
    }

    pub(crate) const fn expected_revision(self) -> u64 {
        self.expected_revision
    }
    pub(crate) const fn unit_id(self) -> &'command UnitId {
        self.unit_id
    }
}

unit_command!(AutomateWorkerCommand);

/// Selects and immediately starts one legal improvement.
#[derive(Clone, Copy, Debug)]
pub struct SelectWorkerImprovementCommand<'command> {
    expected_revision: u64,
    unit_id: &'command UnitId,
    improvement: FieldImprovementKind,
}

impl<'command> SelectWorkerImprovementCommand<'command> {
    /// Creates the command.
    #[must_use]
    pub const fn new(
        expected_revision: u64,
        unit_id: &'command UnitId,
        improvement: FieldImprovementKind,
    ) -> Self {
        Self {
            expected_revision,
            unit_id,
            improvement,
        }
    }
    pub(crate) const fn expected_revision(self) -> u64 {
        self.expected_revision
    }
    pub(crate) const fn unit_id(self) -> &'command UnitId {
        self.unit_id
    }
    pub(crate) const fn improvement(self) -> FieldImprovementKind {
        self.improvement
    }
}

/// Confirms an explicit or matching pending improvement selection.
#[derive(Clone, Copy, Debug)]
pub struct ConfirmWorkerImprovementCommand<'command> {
    expected_revision: u64,
    unit_id: &'command UnitId,
    improvement: Option<FieldImprovementKind>,
}

impl<'command> ConfirmWorkerImprovementCommand<'command> {
    /// Creates the command.
    #[must_use]
    pub const fn new(
        expected_revision: u64,
        unit_id: &'command UnitId,
        improvement: Option<FieldImprovementKind>,
    ) -> Self {
        Self {
            expected_revision,
            unit_id,
            improvement,
        }
    }
    pub(crate) const fn expected_revision(self) -> u64 {
        self.expected_revision
    }
    pub(crate) const fn unit_id(self) -> &'command UnitId {
        self.unit_id
    }
    pub(crate) const fn improvement(self) -> Option<FieldImprovementKind> {
        self.improvement
    }
}

/// Revision-bound engine-owned worker options query.
#[derive(Clone, Copy, Debug)]
pub struct WorkerOptionsQuery<'query> {
    expected_revision: u64,
    unit_id: &'query UnitId,
}

impl<'query> WorkerOptionsQuery<'query> {
    /// Creates the query.
    #[must_use]
    pub const fn new(expected_revision: u64, unit_id: &'query UnitId) -> Self {
        Self {
            expected_revision,
            unit_id,
        }
    }
    pub(crate) const fn expected_revision(self) -> u64 {
        self.expected_revision
    }
    pub(crate) const fn unit_id(self) -> &'query UnitId {
        self.unit_id
    }
}

/// One improvement accepted by the same rule path used for commands.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct WorkerImprovementOption {
    kind: FieldImprovementKind,
    build_turns: u32,
    yield_delta: YieldValue,
    pub(super) recommended: bool,
}

impl WorkerImprovementOption {
    pub(super) const fn new(
        kind: FieldImprovementKind,
        build_turns: u32,
        yield_delta: YieldValue,
    ) -> Self {
        Self {
            kind,
            build_turns,
            yield_delta,
            recommended: false,
        }
    }
    /// Returns improvement identity.
    #[must_use]
    pub const fn kind(self) -> FieldImprovementKind {
        self.kind
    }
    /// Returns paced duration.
    #[must_use]
    pub const fn build_turns(self) -> u32 {
        self.build_turns
    }
    /// Full bonus to the improved tile, before city labor and passive scaling.
    #[must_use]
    pub const fn yield_delta(self) -> YieldValue {
        self.yield_delta
    }
    /// Whether this is the planner's preferred improvement for this tile.
    #[must_use]
    pub const fn recommended(self) -> bool {
        self.recommended
    }
}

/// One recipient-safe reason an improvement is unavailable.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum WorkerImprovementBlocker {
    Unavailable,
    NotControlled,
    CityCenter,
    AlreadyImproved,
    RequiresResearch,
    RequiresTerrain,
    RequiresRiver,
    RequiresResource,
}

/// Explanation only. Blocked improvements never authorize a command.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct BlockedWorkerImprovement {
    /// Improvement identity.
    pub kind: FieldImprovementKind,
    /// First unsatisfied requirement that can be shown to this player.
    pub reason: WorkerImprovementBlocker,
}

/// Deterministic work counters produced by worker automation planning.
#[derive(Clone, Copy, Debug, Default, Eq, PartialEq)]
pub struct WorkerAutomationMetrics {
    tiles_examined: u32,
    legality_evaluations: u32,
    routes_planned: u32,
}

#[allow(missing_docs)]
impl WorkerAutomationMetrics {
    pub(crate) fn tile(&mut self) {
        self.tiles_examined = self.tiles_examined.saturating_add(1);
    }
    pub(crate) fn legality(&mut self) {
        self.legality_evaluations = self.legality_evaluations.saturating_add(1);
    }
    pub(crate) fn route(&mut self) {
        self.routes_planned = self.routes_planned.saturating_add(1);
    }
    #[must_use]
    pub const fn tiles_examined(self) -> u32 {
        self.tiles_examined
    }
    #[must_use]
    pub const fn legality_evaluations(self) -> u32 {
        self.legality_evaluations
    }
    #[must_use]
    pub const fn routes_planned(self) -> u32 {
        self.routes_planned
    }
}

/// Worker action selected by the deterministic planner.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum WorkerAutomationAction {
    /// Construct an improvement at the target.
    Improve(FieldImprovementKind),
    /// Work an already improved target.
    Assign,
}

/// Engine-selected automation target and bounded work evidence.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct WorkerAutomationOption {
    target: HexCoord,
    action: WorkerAutomationAction,
    movement_cost_units: u32,
    metrics: WorkerAutomationMetrics,
}

/// Exact bounded worker-automation execution evidence.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct WorkerAutomationExecution {
    unit_id: UnitId,
    option: WorkerAutomationOption,
    movement: Option<UnitMovementExecution>,
}

#[allow(missing_docs)]
impl WorkerAutomationExecution {
    pub(crate) const fn new(
        unit_id: UnitId,
        option: WorkerAutomationOption,
        movement: Option<UnitMovementExecution>,
    ) -> Self {
        Self {
            unit_id,
            option,
            movement,
        }
    }
    #[must_use]
    pub const fn unit_id(&self) -> &UnitId {
        &self.unit_id
    }
    #[must_use]
    pub const fn option(&self) -> WorkerAutomationOption {
        self.option
    }
    #[must_use]
    pub const fn movement(&self) -> Option<&UnitMovementExecution> {
        self.movement.as_ref()
    }
}

#[allow(missing_docs)]
impl WorkerAutomationOption {
    pub(crate) const fn new(
        target: HexCoord,
        action: WorkerAutomationAction,
        movement_cost_units: u32,
        metrics: WorkerAutomationMetrics,
    ) -> Self {
        Self {
            target,
            action,
            movement_cost_units,
            metrics,
        }
    }
    #[must_use]
    pub const fn target(self) -> HexCoord {
        self.target
    }
    #[must_use]
    pub const fn action(self) -> WorkerAutomationAction {
        self.action
    }
    #[must_use]
    pub const fn movement_cost_units(self) -> u32 {
        self.movement_cost_units
    }
    #[must_use]
    pub const fn metrics(self) -> WorkerAutomationMetrics {
        self.metrics
    }
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub(super) enum RoadOption {
    Available(u32),
    Blocked(CommandRejectionCode),
    Undisclosed,
}

/// Complete engine-owned options required by a new client.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct WorkerOptions {
    revision: u64,
    unit_id: UnitId,
    coordinate: HexCoord,
    improvements: Box<[WorkerImprovementOption]>,
    blocked_improvements: Box<[BlockedWorkerImprovement]>,
    can_assign: bool,
    road: RoadOption,
    road_plans: Box<[RoadPlan]>,
    bypass_review: Option<BypassReview>,
    automation: Option<WorkerAutomationOption>,
}

#[allow(missing_docs)]
impl WorkerOptions {
    pub(super) fn new(
        revision: u64,
        unit: &Unit,
        improvements: Vec<WorkerImprovementOption>,
        blocked_improvements: Vec<BlockedWorkerImprovement>,
        can_assign: bool,
        road: RoadOption,
        automation: Option<WorkerAutomationOption>,
    ) -> Self {
        Self {
            revision,
            unit_id: unit.id().clone(),
            coordinate: unit.position(),
            improvements: improvements.into_boxed_slice(),
            blocked_improvements: blocked_improvements.into_boxed_slice(),
            can_assign,
            road,
            road_plans: Box::new([]),
            bypass_review: None,
            automation,
        }
    }
    #[must_use]
    pub const fn revision(&self) -> u64 {
        self.revision
    }
    #[must_use]
    pub const fn unit_id(&self) -> &UnitId {
        &self.unit_id
    }
    #[must_use]
    pub const fn coordinate(&self) -> HexCoord {
        self.coordinate
    }
    #[must_use]
    pub const fn improvements(&self) -> &[WorkerImprovementOption] {
        &self.improvements
    }
    #[must_use]
    pub const fn blocked_improvements(&self) -> &[BlockedWorkerImprovement] {
        &self.blocked_improvements
    }
    #[must_use]
    pub const fn can_assign(&self) -> bool {
        self.can_assign
    }
    #[must_use]
    pub const fn bypass_review(&self) -> Option<&BypassReview> {
        self.bypass_review.as_ref()
    }
    pub(super) fn with_road_plans(mut self, options: super::road_planning::RoadOptions) -> Self {
        self.bypass_review = options.review;
        self.road_plans = options.plans.into_boxed_slice();
        self
    }
    #[must_use]
    pub const fn road_plans(&self) -> &[RoadPlan] {
        &self.road_plans
    }
    #[must_use]
    pub const fn can_build_road(&self) -> bool {
        self.road_build_turns().is_some()
    }
    #[must_use]
    pub const fn road_build_turns(&self) -> Option<u32> {
        match self.road {
            RoadOption::Available(turns) => Some(turns),
            _ => None,
        }
    }
    #[must_use]
    pub const fn road_rejection_code(&self) -> Option<CommandRejectionCode> {
        match self.road {
            RoadOption::Blocked(code) => Some(code),
            _ => None,
        }
    }
    #[must_use]
    pub const fn automation(&self) -> Option<WorkerAutomationOption> {
        self.automation
    }
}

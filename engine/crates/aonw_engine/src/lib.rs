//! Pure entry point for deterministic game rules and queries.
//!
//! Authoritative transitions are added only with reviewed canonical fixtures so
//! an incomplete rule cannot become authoritative by accident.

#![forbid(unsafe_code)]

/// Durable behavior identity shared by local archives and server replay.
///
/// Behavior 12 uses city and road supply for fortified land combat recovery.
pub const ENGINE_BEHAVIOR_FINGERPRINT: &str =
    concat!("aonw-engine/", env!("CARGO_PKG_VERSION"), "/behavior-12");

mod application;
mod army_supply;
mod artifact;
mod city;
mod city_planning;
mod combat;
mod context;
mod diplomacy;
mod diplomacy_policy;
mod economy;
mod empire;
mod hex_inspection;
mod match_start;
mod movement;
mod outcome;
mod pending_turn_actions;
mod production;
mod research;
pub mod road_network;
pub use road_network::RoadImpact;
mod state_digest;
mod technology_unlock;
mod turn_kernel;
pub use turn_kernel::TimedOutTurnScope;
mod unit_action;
mod unit_action_options;
pub use unit_action_options::{
    ImprovementImpact, QueuedUnitMove, UnitActionOptions, UnitActionOptionsQuery,
    UnitAttackOptions, UnitAttackTarget,
};
mod unit_recovery;
mod unit_work;
pub use unit_recovery::unit_can_heal;
mod worker;

use aonw_domain::GameState;

pub use application::{
    AllPlayersSubmittedEvent, ArtifactCarriedEvent, ArtifactExcavationStartedEvent,
    ArtifactStoredEvent, AutoExplorePlannedEvent, CanonicalEngineError, CanonicalQueryError,
    CityBuiltBuildingEvent, CityBuiltWonderEvent, CityClaimedHexEvent, CityFoundedEvent,
    CityProducedUnitEvent, CombatEvent, CommandRejectionCode, DiplomaticMessageRespondedEvent,
    DiplomaticMessageSentEvent, DiplomaticPromiseBrokenEvent, DiplomaticProposalExpiredEvent,
    DiplomaticProposalRespondedEvent, DiplomaticProposalSentEvent, DiplomaticRelationChangedEvent,
    DiplomaticScoreChangedEvent, DomainEvent, DomainRejection, DomainTransition,
    DomainTransitionParts, DominationThresholdReachedEvent, EventBudget, ExecutionEvidence,
    FinalizeTimedOutTurnCommand, GameQuery, KickParticipantCommand, LogisticsExecution,
    MapObjectiveSecuredEvent, MatchEndedEvent, MerchantRouteAssignedEvent,
    MerchantTravelQueuedEvent, PlayerCommand, PlayerKickedEvent, PlayerResignedEvent,
    PlayerTimedOutEvent, ProcessorRequirement, QueryResult, ResearchPointsGainedEvent,
    ResignParticipantCommand, StabilityBand, StabilityBandChangedEvent, SystemCommand,
    TechnologyResearchedEvent, TroopDetachedEvent, TurnCommand, TurnEndedEvent,
    TurnKernelCapabilities, TurnKernelExecution, TurnProcessor, WonderProductionRefundedEvent,
    WorkerCompletedJobEvent, WorkerJobCompletion,
};
pub use army_supply::{
    ArmySupply, ArmySupplyMap, ArmySupplyRecovery, ArmySupplyResolver, ArmySupplyStatus,
};
pub use artifact::{
    ArtifactError, StartArtifactExcavationCommand, StoreArtifactInCityCommand, TradeArtifactCommand,
};
pub use city::{
    CityExpansionCandidate, CityExpansionOptions, CityExpansionOptionsQuery, CityFoundingOptions,
    CityFoundingOptionsQuery, CityWorkedHexOptions, CityWorkedHexOptionsQuery, FoundCityCommand,
    SelectCityExpansionHexCommand, ToggleWorkedHexCommand,
};
pub use city_planning::{CityPlanning, CityPlanningError, CityPlanningQuery};
pub use combat::{
    AttackHexCommand, CombatExecution, CombatModifier, CombatModifierKind, CombatOutcome,
    CombatPreview, CombatPreviewQuery, CombatRng, CombatRoll, CombatStatTarget, CombatTarget,
    EffectiveCombatStats, unit_max_hit_points, unit_threatened_hexes,
};
pub use context::{EngineContext, SystemContext};
pub use diplomacy::{
    DIPLOMACY_HISTORY_PAGE_SIZE, DeclareWarCommand, DiplomacyError, DiplomacyHistory,
    DiplomacyHistoryError, DiplomacyHistoryPoint, DiplomacyHistoryQuery,
    OpenResourceExchangeCommand, OpenResourceTradeCommand, ResourceExchangeOffer,
    ResourceTradeOffers, ResourceTradeOffersError, ResourceTradeOffersQuery,
    RespondDiplomaticMessageCommand, RespondDiplomaticProposalCommand,
    SendDiplomaticMessageCommand, SendDiplomaticProposalCommand, SendGoldGiftCommand,
};
pub use diplomacy_policy::{
    DiplomacyDisclosure, DiplomacyPolicy, DiplomacyPolicyError, DiplomacyPolicyPlayerRole,
    DiplomacyPolicyQuery,
};
pub use economy::{
    CityCohesionDetails, CityEconomyDetails, CityEconomyProject, CityEconomySource,
    CityEconomySourceKind, CityGoldIncomeSource, CityGrowthDetails, CityScienceDetails,
    CityYieldBreakdown, CityYieldContribution, CityYieldContributionKind, CityYieldQuery,
    EconomyForecast, EconomyForecastQuery, EconomyQueryError, ROAD_GOLD_PER_CITY,
    ROAD_SUPPLY_PER_CITY, StabilityBreakdown, StrategicResourceAllocation,
    StrategicResourceBalance, StrategicResourceDeposit, StrategicResourceInventory,
    StrategicResourceProjection, StrategicResourceProjectionQuery, StrategicResourceSource,
    StrategicResourceUpkeep, UnitUpkeepBreakdown, UnitUpkeepSource, WealthProjectGoldIncomeSource,
    YieldValue, strategic_resource_inventory, strategic_resource_shortages,
};
pub use empire::{
    EmpireCitySummary, EmpireOverview, EmpireOverviewQuery, EmpireQueryError, EmpireStatistics,
    EmpireUnitSummary,
};
pub use hex_inspection::{
    HexAssessmentKind, HexAssessmentScore, HexAssessmentTag, HexImprovementAccess,
    HexImprovementOption, HexInspection, HexInspectionError, HexInspectionQuery, HexRecommendation,
};
pub use match_start::{MatchStartError, start_match};
pub use movement::{
    AssignMerchantTradeRouteCommand, AutoExploreOption, AutoExploreUnitCommand,
    CompiledMovementMap, CompiledMovementMapError, DetachTroopCommand, DetachmentOption,
    MerchantActionAvailability, MerchantDestinationOption, MoveMerchantToCityCommand,
    MoveUnitCommand, MoveUnitError, MovementCost, MovementLogisticsError, MovementSearchMetrics,
    MovementSearchWorkspace, MovementVisibility, ReachableMovement, ReachableMovementQuery,
    ReachableMovementTile, TerrainMovementPlan, TerrainMovementQuery, TerrainMovementQueryError,
    UnitLogisticsOptions, UnitLogisticsOptionsQuery, UnitMovedEvent, UnitMovementExecution,
    maximum_movement_units, route_road_step_indices, stored_route_step_turns, terrain_entry_cost,
};
pub use outcome::{
    CulturalVictoryProgress, DominationVictoryProgress, MapObjectiveProgress, MapObjectiveStatus,
    OutcomeResolutionError, VictoryProgress, calculate_empire_scores, calculate_victory_progress,
    resolve_game_outcome,
};
pub use pending_turn_actions::{
    PendingTurnAction, PendingTurnActions, PendingTurnActionsError, PendingTurnActionsQuery,
};
pub use production::{
    BuildingProductionDetails, CitySpecializationOption, ProductionAvailability,
    ProductionBuildingRank, ProductionBuildingRanks, ProductionCityOutput, ProductionDetails,
    ProductionDetailsQuery, ProductionError, ProductionForecast, ProductionOption,
    ProductionOptions, ProductionOptionsQuery, ProductionRequirementStatus, ProductionRushQuote,
    ProductionTargetEffects, RushProductionCommand, SetCitySpecializationCommand,
    StartBuildingCommand, StartCityProjectCommand, StartUnitProductionCommand, StartWonderCommand,
    UnitProductionDetails, UnitProductionOption, WonderProductionDetails,
};
pub use research::{
    CancelResearchSelectionCommand, ResearchError, ResearchOption, ResearchOptions,
    ResearchOptionsQuery, ResearchRecommendation, ResearchRecommendationReason, ResearchSummary,
    ScienceYieldBreakdown, ScienceYieldSource, ScienceYieldSourceKind, SelectTechnologyCommand,
};
pub use state_digest::StateDigest;
pub use technology_unlock::{
    TechnologyAvailability, TechnologyCombatModifier, TechnologyCombatStat,
    TechnologyEffectSummary, TechnologyQueryError, TechnologyUnlockQuery,
};
pub use unit_action::{UnitActionCommand, UnitActionError};
pub use unit_work::{UnitWorkState, unit_work_state};
pub use worker::{
    AssignWorkerToHexCommand, AutomateWorkerCommand, BlockedWorkerImprovement, BuildRoadCommand,
    BypassReview, BypassReviewReason, CancelWorkerAssignmentCommand, CancelWorkerJobCommand,
    ConfirmWorkerImprovementCommand, ImprovementRepairPlan, PlanImprovementRepairCommand, RoadPlan,
    RoadRepairPlan, SelectWorkerImprovementCommand, WorkerAutomationAction,
    WorkerAutomationExecution, WorkerAutomationMetrics, WorkerAutomationOption,
    WorkerImprovementBlocker, WorkerImprovementOption, WorkerOptions, WorkerOptionsQuery,
};

/// Stateless deterministic engine facade.
#[derive(Clone, Copy, Debug, Default)]
pub struct GameEngine;

impl GameEngine {
    pub(crate) fn plan_terrain_route(
        state: &GameState,
        context: EngineContext<'_>,
        query: TerrainMovementQuery<'_>,
    ) -> Result<TerrainMovementPlan, TerrainMovementQueryError> {
        movement::plan_terrain_route(state, context, query)
    }

    pub(crate) fn reachable_movement_with_workspace(
        state: &GameState,
        context: EngineContext<'_>,
        query: ReachableMovementQuery<'_>,
        workspace: &mut MovementSearchWorkspace,
    ) -> Result<ReachableMovement, TerrainMovementQueryError> {
        movement::find_reachable_tiles_with_workspace(state, context, query, workspace)
    }

    pub(crate) fn apply_move_unit(
        state: &GameState,
        context: EngineContext<'_>,
        command: MoveUnitCommand<'_>,
    ) -> Result<movement::MovementTransition, MoveUnitError> {
        movement::apply_move_unit(state, context, command)
    }
}

#[cfg(test)]
mod tests;

mod turn_availability;
pub use turn_availability::end_turn_eligible;

mod unit_availability;
pub use unit_availability::{UnitActionAvailability, unit_action_availability};

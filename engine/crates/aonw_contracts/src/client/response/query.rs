use serde::{Deserialize, Serialize};

use crate::{
    CityProductionTargetDto, CombatExecutionDto, CombatPreviewDto, CoordinateDto, TechnologyIdDto,
};

use super::{
    AutoExploreOptionDto, CityExpansionCandidateDto, CitySpecializationOptionDto,
    CityYieldContributionDto, ClientLogisticsEvidenceDto, ClientSessionStampDto,
    DetachmentOptionDto, MerchantActionAvailabilityDto, MerchantDestinationOptionDto,
    MovementStepViewDto, ProductionOptionDto, ProductionRushQuoteDto, StrategicResourceAmountDto,
    StrategicResourceSourceDto, UnitMovementExecutionDto, UnitProductionOptionDto,
    WorkerAutomationOptionDto, WorkerImprovementOptionDto, YieldValueDto,
};
use super::{ResearchOptionDto, ScienceYieldBreakdownDto};

/// Exact client-visible execution evidence.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(
    tag = "type",
    rename_all = "camelCase",
    rename_all_fields = "camelCase",
    deny_unknown_fields
)]
pub enum ClientEvidenceDto {
    /// Exact combat seed, rolls, modifiers and result.
    Combat {
        /// Exact combat execution.
        execution: CombatExecutionDto,
    },
    /// Exact executed movement prefix.
    UnitMovement {
        /// Moved unit.
        unit_id: String,
        /// Position before execution.
        from: CoordinateDto,
        /// Executed steps excluding the origin.
        steps: Vec<MovementStepViewDto>,
    },
    /// Exact auto-exploration, merchant, or detachment execution.
    Logistics {
        /// Typed logistics execution.
        execution: ClientLogisticsEvidenceDto,
    },
    /// Exact worker automation target, counters, and movement.
    WorkerAutomation {
        /// Worker receiving the automation command.
        unit_id: String,
        /// Engine-selected action.
        option: WorkerAutomationOptionDto,
        /// Executed movement prefix when the target was remote.
        movement: Option<UnitMovementExecutionDto>,
    },
    /// Exact capability-gated turn processors executed.
    TurnKernel {
        /// Processors executed in canonical order.
        processors: Vec<String>,
        /// Cities founded during the pipeline and visible to the recipient.
        founded_city_ids: Vec<String>,
        /// Exact intended-attack resolutions in execution order.
        combat_executions: Vec<CombatExecutionDto>,
        /// Units whose movement allowance was reset.
        reset_unit_ids: Vec<String>,
        /// Exact movements performed by queued, merchant, and auto processors.
        movement_executions: Vec<UnitMovementExecutionDto>,
        /// Units whose stored movement order became invalid.
        invalidated_order_unit_ids: Vec<String>,
        /// Scouts whose auto-exploration ended without another target.
        finished_auto_explore_unit_ids: Vec<String>,
    },
}

/// Recipient-safe query result.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(
    tag = "type",
    rename_all = "camelCase",
    rename_all_fields = "camelCase",
    deny_unknown_fields
)]
pub enum ClientQueryResultDto {
    /// Engine-filtered durable milestones, bounded by the shared page size.
    #[allow(missing_docs)]
    ActivityHistory {
        stamp: ClientSessionStampDto,
        recipient_player_id: String,
        current_turn: u32,
        started_at_revision: u64,
        truncated: bool,
        #[serde(deserialize_with = "Option::deserialize")]
        category: Option<crate::activity::ActivityCategoryDto>,
        #[serde(deserialize_with = "Option::deserialize")]
        next_before_sequence: Option<u64>,
        entries: Vec<crate::activity::ActivityRecordDto>,
    },
    /// Disjoint category counts over retained recipient history.
    #[allow(missing_docs)]
    ActivityTimeline {
        stamp: ClientSessionStampDto,
        recipient_player_id: String,
        current_turn: u32,
        started_at_revision: u64,
        truncated: bool,
        points: Vec<super::ActivityTimelinePointDto>,
    },
    /// Bounded purchases and exchanges without foreign inventory details.
    ResourceTradeOffers {
        /// Exact query identity.
        stamp: ClientSessionStampDto,
        /// Known counterpart.
        counterpart_player_id: String,
        /// Authoritative bilateral trade restriction.
        blocked_by_war: bool,
        /// Current recipient payment cap, absent when blocked.
        #[serde(deserialize_with = "Option::deserialize")]
        maximum_gold_per_turn: Option<i64>,
        /// Ordered strategic resource kinds, at most seven.
        purchases: Vec<crate::ResourceTypeDto>,
        /// Ordered distinct reciprocal pairs, at most 42.
        exchanges: Vec<super::ResourceExchangeOfferDto>,
    },
    /// Bounded bilateral score history, with a cursor scoped to this pair.
    DiplomacyHistory {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Known counterpart of the authenticated recipient.
        counterpart_player_id: String,
        /// Canonical current turn.
        current_turn: u32,
        /// Current effective relation score.
        current_score: i64,
        /// Exclusive ordinal for the preceding page, if one exists.
        #[serde(deserialize_with = "Option::deserialize")]
        earlier_cursor: Option<u64>,
        /// Canonical chronological points, bounded by the engine page size.
        points: Vec<super::DiplomacyHistoryPointDto>,
    },
    /// Recipient-owned empire census and city comparison.
    EmpireOverview {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Raw movement units per displayed movement point.
        movement_units_per_point: u32,
        /// Checked empire totals.
        statistics: super::EmpireStatisticsDto,
        /// Actor-owned unit work summaries in canonical order.
        units: Vec<super::EmpireUnitSummaryDto>,
        /// Actor-owned city summaries in canonical state order.
        cities: Vec<super::EmpireCitySummaryDto>,
    },
    /// Discovered city-site and growth markings.
    CityPlanning {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Potential city centers based on disclosed territory and distance.
        city_sites: Vec<CoordinateDto>,
        /// Discovered tiles outside known city territory.
        growth_tiles: Vec<CoordinateDto>,
    },
    /// Manual turn work and recipient-visible unit facts.
    PendingTurnActions {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Whether the actor may activate work or the normal turn action.
        can_activate: bool,
        /// Pending tasks in canonical order. Turn commands are validated separately.
        actions: Vec<super::PendingTurnActionDto>,
    },
    /// Actor-filtered profile of one map hex.
    HexInspection {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Terrain, resources, assessment and improvement context.
        inspection: super::HexInspectionDto,
    },
    /// Complete engine-owned research selection choices.
    ResearchOptions {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Authenticated owner of this private view.
        player_id: String,
        /// Current research target.
        active_technology_id: Option<TechnologyIdDto>,
        /// Stored science available to the next selection.
        science_overflow: i64,
        /// Engine-owned current per-turn science preview.
        science_yield: ScienceYieldBreakdownDto,
        /// Complete technology catalog in canonical order.
        options: Vec<ResearchOptionDto>,
        /// Scores for every available choice, independent of display order.
        recommendations: Vec<super::ResearchRecommendationDto>,
    },
    /// Legal initial territory choices for one founder.
    CityFoundingOptions {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Queried founder.
        founder_unit_id: String,
        /// Immutable prospective center.
        center: CoordinateDto,
        /// Canonically ordered current draft selection.
        selected_controlled_hexes: Vec<CoordinateDto>,
        /// Legal next selections owned by the engine.
        available_controlled_hexes: Vec<CoordinateDto>,
        /// The same legal selections ranked by engine-owned city value.
        ranked_available_controlled_hexes: Vec<CoordinateDto>,
        /// Required exact non-center territory count.
        required_controlled_hexes: u32,
        /// Maximum founding radius.
        maximum_radius: u32,
        /// Whether the returned territory satisfies the founding rules.
        can_confirm: bool,
    },
    /// Controlled, manual, and effective worked-city coordinates.
    CityWorkedHexOptions {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Queried city.
        city_id: String,
        /// City center.
        center: CoordinateDto,
        /// Canonically ordered non-center territory.
        controlled_hexes: Vec<CoordinateDto>,
        /// Coordinates accepted by the toggle command.
        available_hexes: Vec<CoordinateDto>,
        /// Canonically ordered manual selection.
        selected_hexes: Vec<CoordinateDto>,
        /// Manual selection plus deterministic automatic fill.
        effective_hexes: Vec<CoordinateDto>,
        /// Population-based worked-hex limit.
        limit: u32,
    },
    /// Engine-ranked preferred-expansion choices.
    CityExpansionOptions {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Queried city.
        city_id: String,
        /// Canonically ordered non-center territory.
        controlled_hexes: Vec<CoordinateDto>,
        /// Persisted preferred coordinate.
        preferred_hex: Option<CoordinateDto>,
        /// Current deterministic candidate ranking.
        candidates: Vec<CityExpansionCandidateDto>,
    },
    /// Display-ready checked city yield.
    CityYield {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Queried city.
        city_id: String,
        /// Ordered exact contributions.
        contributions: Vec<CityYieldContributionDto>,
        /// Checked aggregate.
        total: YieldValueDto,
    },
    /// Current settlement evidence for one controlled city.
    CityEconomyDetails {
        /// Complete recipient and state identity.
        stamp: ClientSessionStampDto,
        /// Controlled city identity.
        city_id: String,
        /// Checked city settlement sources, totals and progression.
        details: Box<super::CityEconomyDetailsDto>,
    },
    /// Technology-gated strategic resource output owned by the recipient.
    StrategicResourceProjection {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Recipient account.
        player_id: String,
        /// Positive output in canonical resource order.
        output: Vec<StrategicResourceAmountDto>,
        /// Exact controlled extraction sources.
        sources: Vec<StrategicResourceSourceDto>,
    },
    /// Complete engine-owned city-production choices.
    ProductionOptions {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Queried city.
        city_id: String,
        /// Active target, when present.
        current_target: Option<CityProductionTargetDto>,
        /// Production already invested in the active target.
        invested_production: i64,
        /// Stored overflow available to the next target.
        production_overflow: i64,
        /// Exact price and availability of the next rush command.
        rush_quote: ProductionRushQuoteDto,
        /// Complete building catalog in canonical order.
        buildings: Vec<ProductionOptionDto>,
        /// Complete unit catalog in canonical order.
        units: Vec<UnitProductionOptionDto>,
        /// Repeatable city projects.
        projects: Vec<ProductionOptionDto>,
        /// Complete wonder catalog in canonical order.
        wonders: Vec<ProductionOptionDto>,
        /// City specializations and blockers.
        specializations: Vec<CitySpecializationOptionDto>,
    },
    /// Effects for the selected production target.
    ProductionDetails {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Controlled city.
        city_id: String,
        /// Current target availability and forecast.
        option: ProductionOptionDto,
        /// Authoritative effects and requirements.
        effects: super::ProductionTargetEffectsDto,
    },
    /// Building priorities for the controlled city.
    ProductionBuildingRanks {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Controlled city.
        city_id: String,
        /// Complete canonical building catalog.
        buildings: Vec<super::ProductionBuildingRankDto>,
    },
    /// Recipient-safe combat preview.
    CombatPreview {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Engine-owned preview.
        preview: CombatPreviewDto,
    },
    /// Current-turn reachable overlay.
    Reachable {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Queried unit.
        unit_id: String,
        /// Movement available at query time.
        available_movement_units: u32,
        /// Whether the queried unit has a queued movement path.
        has_queued_path: bool,
        /// Stable row-major reachable tiles.
        tiles: Vec<super::ReachableTileViewDto>,
    },
    /// Deterministic route preview.
    RoutePlan {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Queried unit.
        unit_id: String,
        /// Requested target.
        target: CoordinateDto,
        /// Planned destination.
        destination: CoordinateDto,
        /// Fixed-point total route cost.
        total_cost_units: u32,
        /// Movement available at query time.
        available_movement_units: u32,
        /// Movement remaining after the executable prefix.
        remaining_movement_units: u32,
        /// Calendar turns needed by the complete route.
        estimated_turns: u32,
        /// Calendar turn of each step; the origin and current turn are one.
        step_turns: Vec<u32>,
        /// Destination-step indices of recipient-known operational road edges.
        road_step_indices: Vec<u32>,
        /// Ordered route including the origin.
        steps: Vec<MovementStepViewDto>,
    },
    /// Complete engine-owned logistics options.
    UnitLogisticsOptions {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Queried unit.
        unit_id: String,
        /// Fixed-point units per movement point.
        movement_units_per_point: u32,
        /// Engine-owned cyclic-route availability.
        merchant_route_availability: MerchantActionAvailabilityDto,
        /// Engine-owned one-time travel availability.
        merchant_travel_availability: MerchantActionAvailabilityDto,
        /// Selected auto-exploration action, when legal.
        auto_explore: Option<AutoExploreOptionDto>,
        /// Valid cyclic merchant-route destinations.
        merchant_route_destinations: Vec<MerchantDestinationOptionDto>,
        /// Valid explicit merchant-travel destinations.
        merchant_travel_destinations: Vec<MerchantDestinationOptionDto>,
        /// Exact legal troop-detachment actions.
        detachments: Vec<DetachmentOptionDto>,
    },
    /// Routine actions for one recipient-owned selected unit.
    UnitActionOptions {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Queried controlled unit.
        unit_id: String,
        /// Authoritative attack targeting affordance and disclosed targets.
        attack: super::UnitAttackOptionsDto,
        /// Fortification passes current command preconditions.
        can_fortify: bool,
        /// Pillaging the road at this unit's current position is legal.
        can_pillage_road: bool,
        /// Repairing the road at this unit's current position is legal.
        can_repair_road: bool,
        /// Skip passes current command preconditions.
        can_skip: bool,
        /// Cancellation passes current command preconditions.
        can_cancel: bool,
        /// Explicit injury fact, independent of fortification legality.
        can_heal: bool,
        /// Present only for land combat units, at this same query revision.
        #[serde(
            default,
            skip_serializing_if = "Option::is_none",
            deserialize_with = "super::ArmySupplyDto::when_present"
        )]
        supply: Option<super::ArmySupplyDto>,
        /// Private coverage and delivery path for the same selected unit.
        #[serde(
            default,
            skip_serializing_if = "Option::is_none",
            deserialize_with = "super::ArmySupplyMapDto::when_present"
        )]
        supply_map: Option<Box<super::ArmySupplyMapDto>>,
        /// Effective health for this controlled unit, null without a resolved maximum.
        #[serde(deserialize_with = "Option::deserialize")]
        hit_points: Option<u32>,
        /// Persistent maximum health including army and technology modifiers.
        #[serde(deserialize_with = "Option::deserialize")]
        maximum_hit_points: Option<u32>,
        /// Required nullable independent saved movement timing.
        #[serde(deserialize_with = "Option::deserialize")]
        queued_move: Option<super::QueuedUnitMoveDto>,
        /// Explicit nullable canonical fortification blocker.
        #[serde(deserialize_with = "Option::deserialize")]
        fortify_rejection_code: Option<super::ClientCommandRejectionCodeDto>,
        /// Explicit nullable canonical skip blocker.
        #[serde(deserialize_with = "Option::deserialize")]
        skip_rejection_code: Option<super::ClientCommandRejectionCodeDto>,
        /// Explicit nullable canonical cancellation blocker.
        #[serde(deserialize_with = "Option::deserialize")]
        cancel_rejection_code: Option<super::ClientCommandRejectionCodeDto>,
        /// Null when cancelling a worker job passes its own preconditions.
        #[serde(deserialize_with = "Option::deserialize")]
        worker_job_cancel_rejection_code: Option<super::ClientCommandRejectionCodeDto>,
        /// Null when cancelling a worker assignment passes its own preconditions.
        #[serde(deserialize_with = "Option::deserialize")]
        worker_assignment_cancel_rejection_code: Option<super::ClientCommandRejectionCodeDto>,
        /// Whether a reversible skip currently belongs to this unit.
        is_turn_skipped: bool,
        /// Whether a standing order or interaction can be cleared.
        has_cancelable_order: bool,
        /// Current fixed-point movement balance.
        movement_units: u32,
        /// Explicit nullable ruleset-defined maximum balance.
        #[serde(deserialize_with = "Option::deserialize")]
        maximum_movement_units: Option<u32>,
        /// Engine-defined units in one displayed movement point.
        movement_units_per_point: u32,
    },
    /// Complete legal worker options.
    WorkerOptions {
        /// Identity of the queried state.
        stamp: ClientSessionStampDto,
        /// Queried worker.
        unit_id: String,
        /// Current coordinate.
        coordinate: CoordinateDto,
        /// Currently legal improvements.
        improvements: Vec<WorkerImprovementOptionDto>,
        /// Disclosed blockers for the worker's current tile.
        blocked_improvements: Vec<super::BlockedWorkerImprovementDto>,
        /// Whether the current improvement can be assigned.
        can_assign: bool,
        /// Private forecast for the active supply bypass, when applicable.
        #[serde(
            default,
            skip_serializing_if = "Option::is_none",
            deserialize_with = "super::BypassReviewDto::when_present"
        )]
        bypass_review: Option<super::BypassReviewDto>,
        /// Safe plans, restricted to useful replacements during a bypass.
        #[serde(
            default,
            skip_serializing_if = "Vec::is_empty",
            deserialize_with = "super::worker::road_plans"
        )]
        road_plans: Vec<super::RoadPlanDto>,
        /// Whether road construction can start here.
        can_build_road: bool,
        /// Pace-adjusted duration when road construction can start.
        #[serde(deserialize_with = "Option::deserialize")]
        road_build_turns: Option<u32>,
        /// Disclosed reason when road construction cannot start.
        #[serde(deserialize_with = "Option::deserialize")]
        road_rejection_code: Option<super::ClientCommandRejectionCodeDto>,
        /// Deterministic automation action, when one exists.
        automation: Option<WorkerAutomationOptionDto>,
    },
}

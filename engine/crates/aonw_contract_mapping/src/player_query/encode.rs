use super::encode_production_options;
use crate::encode_merchant_availability;
use aonw_contracts::CoordinateDto;
use aonw_contracts::client::{
    AutoExploreOptionDto, BlockedWorkerImprovementDto, BypassReviewDto, BypassReviewReasonDto,
    CityExpansionCandidateDto, CityYieldContributionDto, CityYieldContributionKindDto,
    ClientQueryResultDto, DetachmentOptionDto, MerchantDestinationOptionDto,
    MovementSearchMetricsDto, MovementStepViewDto, ReachableTileViewDto,
    StrategicResourceAmountDto, StrategicResourceSourceDto, WorkerImprovementBlockerDto,
    WorkerImprovementOptionDto, YieldValueDto,
};
use aonw_domain::HexCoord;
use aonw_engine::{
    CityExpansionOptions, CityFoundingOptions, CityWorkedHexOptions, CityYieldBreakdown,
    CityYieldContributionKind, MovementSearchMetrics, QueryResult, StrategicResourceProjection,
    UnitLogisticsOptions, WorkerOptions, YieldValue,
};
use aonw_projection::SessionStamp;

use crate::{
    encode_client_stamp, encode_combat_preview, encode_improvement, encode_resource, encode_troop,
    encode_worker_automation_option,
};

use super::research::encode_research_options;

pub(super) fn query_result(stamp: SessionStamp, value: &QueryResult) -> ClientQueryResultDto {
    match value {
        QueryResult::ResourceTradeOffers(offers) => {
            super::encode_resource_trade_offers(stamp, offers)
        }
        QueryResult::DiplomacyHistory(history) => super::encode_diplomacy_history(stamp, history),
        QueryResult::EmpireOverview(overview) => super::encode_empire_overview(stamp, overview),
        QueryResult::CityPlanning(planning) => super::encode_city_planning(stamp, planning),
        QueryResult::PendingTurnActions(actions) => {
            super::encode_pending_turn_actions(stamp, actions)
        }
        QueryResult::HexInspection(inspection) => super::encode_hex_inspection(stamp, inspection),
        QueryResult::ResearchOptions(options) => encode_research_options(stamp, options),
        QueryResult::CityFoundingOptions(options) => encode_city_founding_options(stamp, options),
        QueryResult::CityWorkedHexOptions(options) => city_worked_hex_options(stamp, options),
        QueryResult::CityExpansionOptions(options) => city_expansion_options(stamp, options),
        QueryResult::CityYield(breakdown) => city_yield(stamp, breakdown),
        QueryResult::CityEconomyDetails(value) => super::encode_city_economy_details(stamp, value),
        QueryResult::StrategicResourceProjection(projection) => {
            strategic_resource_projection(stamp, projection)
        }
        QueryResult::ProductionOptions(options) => encode_production_options(stamp, options),
        QueryResult::ProductionDetails(value) => super::encode_production_details(stamp, value),
        QueryResult::ProductionBuildingRanks(value) => {
            super::encode_production_building_ranks(stamp, value)
        }
        QueryResult::CombatPreview(preview) => ClientQueryResultDto::CombatPreview {
            stamp: encode_client_stamp(stamp),
            preview: encode_combat_preview(preview),
        },
        QueryResult::Reachable(result) => ClientQueryResultDto::Reachable {
            stamp: encode_client_stamp(stamp),
            unit_id: result.unit_id().as_str().to_owned(),
            available_movement_units: result.available_movement().get(),
            has_queued_path: result.has_queued_path(),
            tiles: result
                .tiles()
                .iter()
                .map(|tile| ReachableTileViewDto {
                    coordinate: coordinate(tile.coordinate()),
                    cost_units: tile.cost().get(),
                    exhausts_movement: tile.exhausts_movement(),
                })
                .collect(),
        },
        QueryResult::Route(result) => ClientQueryResultDto::RoutePlan {
            stamp: encode_client_stamp(stamp),
            unit_id: result.unit_id().as_str().to_owned(),
            target: coordinate(result.target()),
            destination: coordinate(result.destination()),
            total_cost_units: result.total_cost().get(),
            available_movement_units: result.available_movement().get(),
            remaining_movement_units: result.remaining_movement().get(),
            estimated_turns: result.estimated_turns(),
            step_turns: result.step_turns().collect(),
            road_step_indices: result.road_step_indices().collect(),
            steps: result
                .steps()
                .iter()
                .map(|step| MovementStepViewDto {
                    coordinate: coordinate(step.coordinate()),
                    enter_cost_units: step.enter_cost().get(),
                    cumulative_cost_units: step.cumulative_cost().get(),
                })
                .collect(),
        },
        QueryResult::UnitLogisticsOptions(options) => logistics_options(stamp, options),
        QueryResult::UnitActionOptions(options) => {
            super::encode_unit_action_options(stamp, options)
        }
        QueryResult::WorkerOptions(options) => encode_worker_options(stamp, options),
        QueryResult::EconomyForecast(_) => {
            unreachable!("economy forecast has no public client query variant")
        }
    }
}

fn logistics_options(stamp: SessionStamp, value: &UnitLogisticsOptions) -> ClientQueryResultDto {
    ClientQueryResultDto::UnitLogisticsOptions {
        stamp: encode_client_stamp(stamp),
        unit_id: value.unit_id().as_str().to_owned(),
        movement_units_per_point: value.movement_units_per_point(),
        merchant_route_availability: encode_merchant_availability(
            value.merchant_route_availability(),
        ),
        merchant_travel_availability: encode_merchant_availability(
            value.merchant_travel_availability(),
        ),
        auto_explore: value.auto_explore().map(|option| AutoExploreOptionDto {
            target: coordinate(option.target()),
            total_cost_units: option.total_cost_units(),
            search_metrics: movement_metrics(option.search_metrics()),
        }),
        merchant_route_destinations: value
            .merchant_route_destinations()
            .iter()
            .map(merchant_destination)
            .collect(),
        merchant_travel_destinations: value
            .merchant_travel_destinations()
            .iter()
            .map(merchant_destination)
            .collect(),
        detachments: value
            .detachments()
            .iter()
            .map(|option| DetachmentOptionDto {
                troop_kind: encode_troop(option.troop_kind()),
                destination: coordinate(option.destination()),
            })
            .collect(),
    }
}

fn city_yield(stamp: SessionStamp, value: &CityYieldBreakdown) -> ClientQueryResultDto {
    ClientQueryResultDto::CityYield {
        stamp: encode_client_stamp(stamp),
        city_id: value.city_id().as_str().to_owned(),
        contributions: value
            .contributions()
            .iter()
            .map(|contribution| CityYieldContributionDto {
                kind: yield_kind(contribution.kind()),
                coordinate: coordinate(contribution.coordinate()),
                value: yield_value(contribution.value()),
            })
            .collect(),
        total: yield_value(value.total()),
    }
}

fn strategic_resource_projection(
    stamp: SessionStamp,
    value: &StrategicResourceProjection,
) -> ClientQueryResultDto {
    ClientQueryResultDto::StrategicResourceProjection {
        stamp: encode_client_stamp(stamp),
        player_id: value.player_id().as_str().to_owned(),
        output: value
            .output()
            .iter()
            .map(|(resource, amount)| StrategicResourceAmountDto {
                resource: encode_resource(*resource),
                amount: *amount,
            })
            .collect(),
        sources: value
            .sources()
            .iter()
            .map(|source| StrategicResourceSourceDto {
                city_id: source.city_id().as_str().to_owned(),
                coordinate: coordinate(source.coordinate()),
                resource: encode_resource(source.resource()),
                improvement: encode_improvement(source.improvement()),
                amount_per_turn: source.amount_per_turn(),
            })
            .collect(),
    }
}

pub(super) const fn yield_kind(value: CityYieldContributionKind) -> CityYieldContributionKindDto {
    match value {
        CityYieldContributionKind::Center => CityYieldContributionKindDto::Center,
        CityYieldContributionKind::Population => CityYieldContributionKindDto::Population,
        CityYieldContributionKind::Worker => CityYieldContributionKindDto::Worker,
        CityYieldContributionKind::PassiveImprovement => {
            CityYieldContributionKindDto::PassiveImprovement
        }
        CityYieldContributionKind::Artifact => CityYieldContributionKindDto::Artifact,
    }
}

pub(super) const fn yield_value(value: YieldValue) -> YieldValueDto {
    YieldValueDto {
        food: value.food,
        production: value.production,
        gold: value.gold,
        defense: value.defense,
    }
}

/// Encodes the same worker choices for local and server sessions.
#[must_use]
pub fn encode_worker_options(stamp: SessionStamp, options: &WorkerOptions) -> ClientQueryResultDto {
    // Keep the first occurrence of each reason and ruleset order within each group.
    let mut blocked_improvements: Vec<BlockedWorkerImprovementDto> = Vec::new();
    let blocked = options.blocked_improvements();
    for (index, option) in blocked.iter().enumerate() {
        let reason = worker_blocker(option.reason);
        let kind = encode_improvement(option.kind);
        if let Some(group) = blocked_improvements
            .iter_mut()
            .find(|group| group.reason == reason)
        {
            group.improvements.push(kind);
        } else {
            // A single blocker often covers every remaining improvement.
            let mut improvements = Vec::with_capacity(blocked.len() - index);
            improvements.push(kind);
            blocked_improvements.push(BlockedWorkerImprovementDto {
                reason,
                improvements,
            });
        }
    }
    ClientQueryResultDto::WorkerOptions {
        stamp: encode_client_stamp(stamp),
        unit_id: options.unit_id().as_str().to_owned(),
        coordinate: coordinate(options.coordinate()),
        improvements: options
            .improvements()
            .iter()
            .map(|option| WorkerImprovementOptionDto {
                improvement: encode_improvement(option.kind()),
                build_turns: option.build_turns(),
                yield_delta: yield_value(option.yield_delta()),
                recommended: option.recommended(),
            })
            .collect(),
        blocked_improvements,
        can_assign: options.can_assign(),
        can_build_road: options.can_build_road(),
        bypass_review: options.bypass_review().map(bypass_review),
        improvement_repair_plans: options
            .improvement_repair_plans()
            .iter()
            .map(|plan| aonw_contracts::client::ImprovementRepairPlanDto {
                path: plan.path.iter().copied().map(coordinate).collect(),
                turns: plan.turns,
                impact: super::unit_actions::encode_impact(
                    plan.impact,
                    aonw_contracts::client::ImprovementActionDto::Repair,
                ),
                shortage: plan.shortage,
            })
            .collect(),
        repair_plans: options
            .repair_plans()
            .iter()
            .map(|plan| aonw_contracts::client::RoadRepairPlanDto {
                path: plan.path.iter().copied().map(coordinate).collect(),
                turns: plan.turns,
                cities: plan.cities,
                units: plan.units,
            })
            .collect(),
        road_plans: options
            .road_plans()
            .iter()
            .map(|plan| aonw_contracts::client::RoadPlanDto {
                destination: plan.destination.as_str().to_owned(),
                bypass: plan.bypass.map(coordinate),
                restored_units: plan.bypass.map(|_| plan.restored_units),
                path: plan.path.iter().copied().map(coordinate).collect(),
                build_hexes: plan.build_hexes.iter().copied().map(coordinate).collect(),
                turns: plan.turns,
                gold: plan.gold,
                supply: plan.supply,
            })
            .collect(),
        road_build_turns: options.road_build_turns(),
        road_rejection_code: options
            .road_rejection_code()
            .map(crate::encode_command_rejection),
        automation: options.automation().map(encode_worker_automation_option),
    }
}

const fn bypass_review(review: &aonw_engine::BypassReview) -> BypassReviewDto {
    use aonw_engine::BypassReviewReason as Reason;
    BypassReviewDto {
        reason: match review.reason {
            Reason::OnTrack => BypassReviewReasonDto::OnTrack,
            Reason::Unsafe => BypassReviewReasonDto::Unsafe,
            Reason::Unneeded => BypassReviewReasonDto::Unneeded,
            Reason::BetterRoute => BypassReviewReasonDto::BetterRoute,
        },
        turns: review.turns,
        restored_units: review.restored_units,
        segments: review.segments,
    }
}

const fn worker_blocker(
    reason: aonw_engine::WorkerImprovementBlocker,
) -> WorkerImprovementBlockerDto {
    use aonw_engine::WorkerImprovementBlocker as Blocker;
    match reason {
        Blocker::Unavailable => WorkerImprovementBlockerDto::Unavailable,
        Blocker::NotControlled => WorkerImprovementBlockerDto::NotControlled,
        Blocker::CityCenter => WorkerImprovementBlockerDto::CityCenter,
        Blocker::AlreadyImproved => WorkerImprovementBlockerDto::AlreadyImproved,
        Blocker::RequiresResearch => WorkerImprovementBlockerDto::RequiresResearch,
        Blocker::RequiresTerrain => WorkerImprovementBlockerDto::RequiresTerrain,
        Blocker::RequiresRiver => WorkerImprovementBlockerDto::RequiresRiver,
        Blocker::RequiresResource => WorkerImprovementBlockerDto::RequiresResource,
    }
}

/// Encodes the same validated founding preview for local and online clients.
#[must_use]
pub fn encode_city_founding_options(
    stamp: SessionStamp,
    options: &CityFoundingOptions,
) -> ClientQueryResultDto {
    ClientQueryResultDto::CityFoundingOptions {
        stamp: encode_client_stamp(stamp),
        founder_unit_id: options.founder_unit_id().as_str().to_owned(),
        center: coordinate(options.center()),
        selected_controlled_hexes: options
            .selected_controlled_hexes()
            .iter()
            .copied()
            .map(coordinate)
            .collect(),
        available_controlled_hexes: options
            .available_controlled_hexes()
            .iter()
            .copied()
            .map(coordinate)
            .collect(),
        ranked_available_controlled_hexes: options
            .ranked_available_controlled_hexes()
            .iter()
            .copied()
            .map(coordinate)
            .collect(),
        required_controlled_hexes: options.required_controlled_hexes(),
        maximum_radius: options.maximum_radius(),
        can_confirm: options.can_confirm(),
    }
}

fn city_worked_hex_options(
    stamp: SessionStamp,
    options: &CityWorkedHexOptions,
) -> ClientQueryResultDto {
    ClientQueryResultDto::CityWorkedHexOptions {
        stamp: encode_client_stamp(stamp),
        city_id: options.city_id().as_str().to_owned(),
        center: coordinate(options.center()),
        controlled_hexes: options
            .controlled_hexes()
            .iter()
            .copied()
            .map(coordinate)
            .collect(),
        available_hexes: options
            .available_hexes()
            .iter()
            .copied()
            .map(coordinate)
            .collect(),
        selected_hexes: options
            .selected_hexes()
            .iter()
            .copied()
            .map(coordinate)
            .collect(),
        effective_hexes: options
            .effective_hexes()
            .iter()
            .copied()
            .map(coordinate)
            .collect(),
        limit: options.limit(),
    }
}

fn city_expansion_options(
    stamp: SessionStamp,
    options: &CityExpansionOptions,
) -> ClientQueryResultDto {
    ClientQueryResultDto::CityExpansionOptions {
        stamp: encode_client_stamp(stamp),
        city_id: options.city_id().as_str().to_owned(),
        controlled_hexes: options
            .controlled_hexes()
            .iter()
            .copied()
            .map(coordinate)
            .collect(),
        preferred_hex: options.preferred_hex().map(coordinate),
        candidates: options
            .candidates()
            .iter()
            .map(|candidate| CityExpansionCandidateDto {
                coordinate: coordinate(candidate.coordinate()),
                score: candidate.score(),
                distance: candidate.distance(),
                tile_yield: yield_value(candidate.tile_yield()),
            })
            .collect(),
    }
}

fn movement_metrics(value: MovementSearchMetrics) -> MovementSearchMetricsDto {
    MovementSearchMetricsDto {
        frontier_pops: value.frontier_pops(),
        expanded_tiles: value.expanded_tiles(),
        examined_edges: value.examined_edges(),
        heap_pushes: value.heap_pushes(),
        route_records: value.route_records(),
    }
}

fn merchant_destination(
    value: &aonw_engine::MerchantDestinationOption,
) -> MerchantDestinationOptionDto {
    MerchantDestinationOptionDto {
        estimated_turns: value.estimated_turns(),
        city_id: value.city_id().as_str().to_owned(),
        total_cost_units: value.total_cost_units(),
    }
}

const fn coordinate(value: HexCoord) -> CoordinateDto {
    CoordinateDto {
        col: value.col(),
        row: value.row(),
    }
}

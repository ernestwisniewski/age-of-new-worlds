use aonw_contracts::{
    CombatTargetDto, CoordinateDto,
    client::{
        ArmySupplyDto, ArmySupplyMapDto, ArmySupplyRecoveryDto, ArmySupplyStatusDto,
        ClientQueryResultDto, ImprovementActionDto, ImprovementImpactDto, QueuedUnitMoveDto,
        RoadImpactDto, UnitAttackOptionsDto, UnitAttackTargetDto, YieldValueDto,
    },
};
use aonw_engine::{ArmySupplyStatus, UnitActionOptions};
use aonw_projection::SessionStamp;

use crate::{encode_client_stamp, encode_command_rejection};

/// Encodes selected-unit routine capabilities for local and online clients.
#[must_use]
pub fn encode_unit_action_options(
    stamp: SessionStamp,
    value: &UnitActionOptions,
) -> ClientQueryResultDto {
    ClientQueryResultDto::UnitActionOptions {
        stamp: encode_client_stamp(stamp),
        unit_id: value.unit_id.as_str().to_owned(),
        attack: UnitAttackOptionsDto {
            supports_attack: value.attack.supports_attack,
            rejection_code: value.attack.rejection_code.map(encode_command_rejection),
            targets: value
                .attack
                .targets
                .iter()
                .map(|target| UnitAttackTargetDto {
                    coordinate: CoordinateDto {
                        col: target.coordinate.col(),
                        row: target.coordinate.row(),
                    },
                    target: match &target.target {
                        aonw_engine::CombatTarget::Unit(id) => CombatTargetDto::Unit {
                            unit_id: id.as_str().to_owned(),
                        },
                        aonw_engine::CombatTarget::City(id) => CombatTargetDto::City {
                            city_id: id.as_str().to_owned(),
                        },
                    },
                })
                .collect(),
        },
        can_fortify: value.can_fortify,
        can_pillage_road: value.can_pillage_road,
        can_repair_road: value.can_repair_road,
        road_impact: value.road_impact.map(|impact| RoadImpactDto {
            cities: impact.cities,
            units: impact.units,
        }),
        improvement_impact: improvement_impact(value),
        can_skip: value.can_skip,
        can_cancel: value.can_cancel,
        can_heal: value.can_heal,
        supply: value.supply.map(|supply| ArmySupplyDto {
            status: match supply.status {
                ArmySupplyStatus::City => ArmySupplyStatusDto::City,
                ArmySupplyStatus::Road => ArmySupplyStatusDto::Road,
                ArmySupplyStatus::Cut => ArmySupplyStatusDto::Cut,
                ArmySupplyStatus::NoRoad => ArmySupplyStatusDto::NoRoad,
                ArmySupplyStatus::OutOfRange => ArmySupplyStatusDto::OutOfRange,
            },
            source: supply.source.map(|hex| CoordinateDto {
                col: hex.col(),
                row: hex.row(),
            }),
            distance: supply.distance,
            range: supply.range,
            recovery_per_turn: supply.recovery_per_turn,
        }),
        supply_map: value.supply_map.as_ref().map(|overlay| {
            Box::new(ArmySupplyMapDto {
                city: coordinates(&overlay.city),
                road: coordinates(&overlay.road),
                path: coordinates(&overlay.path),
                blockades: coordinates(&overlay.blockades),
                threatened: coordinates(&overlay.threatened),
                cut_unit_ids: overlay
                    .cut_unit_ids
                    .iter()
                    .map(|id| id.as_str().to_owned())
                    .collect(),
                disconnected_roads: coordinates(&overlay.disconnected_roads),
                path_blockades: coordinates(&overlay.path_blockades),
                recovery: overlay.recovery.as_ref().map(|plan| ArmySupplyRecoveryDto {
                    path: coordinates(&plan.path),
                    estimated_turns: plan.estimated_turns,
                    total_cost_units: plan.total_cost_units,
                    recovery_per_turn: plan.recovery_per_turn,
                }),
            })
        }),
        hit_points: value.hit_points,
        maximum_hit_points: value.maximum_hit_points,
        queued_move: value
            .queued_move
            .as_ref()
            .map(|movement| QueuedUnitMoveDto {
                future_turns: movement.future_turns,
            }),
        fortify_rejection_code: value.fortify_rejection_code.map(encode_command_rejection),
        skip_rejection_code: value.skip_rejection_code.map(encode_command_rejection),
        cancel_rejection_code: value.cancel_rejection_code.map(encode_command_rejection),
        worker_job_cancel_rejection_code: value
            .worker_job_cancel_rejection_code
            .map(encode_command_rejection),
        worker_assignment_cancel_rejection_code: value
            .worker_assignment_cancel_rejection_code
            .map(encode_command_rejection),
        is_turn_skipped: value.is_turn_skipped,
        has_cancelable_order: value.has_cancelable_order,
        movement_units: value.movement_units,
        maximum_movement_units: value.maximum_movement_units,
        movement_units_per_point: value.movement_units_per_point,
    }
}

fn improvement_impact(value: &UnitActionOptions) -> Option<ImprovementImpactDto> {
    let impact = value.improvement_impact?;
    let action = match (value.can_pillage_improvement, value.can_repair_improvement) {
        (true, false) => ImprovementActionDto::Pillage,
        (false, true) => ImprovementActionDto::Repair,
        _ => return None,
    };
    Some(encode_impact(impact, action))
}

pub(super) fn encode_impact(
    impact: aonw_engine::ImprovementImpact,
    action: ImprovementActionDto,
) -> ImprovementImpactDto {
    ImprovementImpactDto {
        action,
        improvement: crate::encode_improvement(impact.kind),
        yields: YieldValueDto {
            food: i64::from(impact.food),
            production: i64::from(impact.production),
            gold: i64::from(impact.gold),
            defense: i64::from(impact.defense),
        },
        resource: impact.resource.map(crate::encode_resource),
        amount_per_turn: impact.amount_per_turn,
    }
}

fn coordinates(tiles: &[aonw_domain::HexCoord]) -> Vec<CoordinateDto> {
    tiles
        .iter()
        .map(|hex| CoordinateDto {
            col: hex.col(),
            row: hex.row(),
        })
        .collect()
}

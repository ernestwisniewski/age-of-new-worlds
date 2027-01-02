use aonw_contracts::CityConquestActionDto;
use aonw_contracts::client::ClientCommandDto;
use aonw_domain::{CityConquestAction, HexCoord};
use aonw_engine::{
    AssignMerchantTradeRouteCommand, AttackHexCommand, AutoExploreUnitCommand, DetachTroopCommand,
    MoveMerchantToCityCommand, MoveUnitCommand, PlayerCommand, UnitActionCommand,
};

use super::{PlayerCommandMappingError, value};

pub(super) fn decode<R>(
    command: ClientCommandDto,
    apply: impl for<'command> FnOnce(PlayerCommand<'command>) -> R,
) -> Result<R, PlayerCommandMappingError> {
    match command {
        ClientCommandDto::AttackHex {
            expected_revision,
            attacker_unit_id,
            defender,
            city_conquest_action,
        } => {
            let attacker = value::unit_id(attacker_unit_id)?;
            let conquest = match city_conquest_action {
                CityConquestActionDto::Capture => CityConquestAction::Capture,
                CityConquestActionDto::Destroy => CityConquestAction::Destroy,
            };
            Ok(apply(PlayerCommand::AttackHex(
                AttackHexCommand::new(
                    expected_revision,
                    &attacker,
                    HexCoord::new(defender.col, defender.row),
                )
                .with_city_conquest_action(conquest),
            )))
        }
        ClientCommandDto::MoveUnit {
            expected_revision,
            unit_id,
            target,
        } => unit(unit_id, |unit| {
            apply(PlayerCommand::MoveUnit(MoveUnitCommand::new(
                expected_revision,
                unit,
                HexCoord::new(target.col, target.row),
            )))
        }),
        ClientCommandDto::ReturnToSupply {
            expected_revision,
            unit_id,
            target,
            report_stop,
        } => unit(unit_id, |unit| {
            apply(PlayerCommand::MoveUnit(
                MoveUnitCommand::new(
                    expected_revision,
                    unit,
                    HexCoord::new(target.col, target.row),
                )
                .with_supply_recovery_reporting(report_stop),
            ))
        }),
        ClientCommandDto::AutoExploreUnit {
            expected_revision,
            unit_id,
        } => unit(unit_id, |unit| {
            apply(PlayerCommand::AutoExploreUnit(AutoExploreUnitCommand::new(
                expected_revision,
                unit,
            )))
        }),
        ClientCommandDto::AssignMerchantTradeRoute {
            expected_revision,
            unit_id,
            destination_city_id,
        } => merchant(unit_id, destination_city_id, |unit, city| {
            apply(PlayerCommand::AssignMerchantTradeRoute(
                AssignMerchantTradeRouteCommand::new(expected_revision, unit, city),
            ))
        }),
        ClientCommandDto::MoveMerchantToCity {
            expected_revision,
            unit_id,
            destination_city_id,
        } => merchant(unit_id, destination_city_id, |unit, city| {
            apply(PlayerCommand::MoveMerchantToCity(
                MoveMerchantToCityCommand::new(expected_revision, unit, city),
            ))
        }),
        ClientCommandDto::DetachTroop {
            expected_revision,
            unit_id,
            troop_kind,
        } => unit(unit_id, |unit| {
            apply(PlayerCommand::DetachTroop(DetachTroopCommand::new(
                expected_revision,
                unit,
                crate::decode_troop(troop_kind),
            )))
        }),
        _ => unreachable!("movement decoder receives only movement commands"),
    }
}

fn unit<R>(
    unit_id: String,
    apply: impl for<'command> FnOnce(&'command aonw_domain::UnitId) -> R,
) -> Result<R, PlayerCommandMappingError> {
    let unit = value::unit_id(unit_id)?;
    Ok(apply(&unit))
}

fn merchant<R>(
    unit_id: String,
    city_id: String,
    apply: impl for<'command> FnOnce(&'command aonw_domain::UnitId, &'command aonw_domain::CityId) -> R,
) -> Result<R, PlayerCommandMappingError> {
    let unit = value::unit_id(unit_id)?;
    let city = value::city_id(city_id)?;
    Ok(apply(&unit, &city))
}

pub(super) fn decode_unit_action<R>(
    command: ClientCommandDto,
    apply: impl for<'command> FnOnce(PlayerCommand<'command>) -> R,
) -> Result<R, PlayerCommandMappingError> {
    let unit;
    let action = match command {
        ClientCommandDto::CancelUnitAction {
            expected_revision,
            unit_id,
        } => {
            unit = value::unit_id(unit_id)?;
            PlayerCommand::CancelUnitAction(UnitActionCommand::new(expected_revision, &unit))
        }
        ClientCommandDto::SkipUnitTurn {
            expected_revision,
            unit_id,
        } => {
            unit = value::unit_id(unit_id)?;
            PlayerCommand::SkipUnitTurn(UnitActionCommand::new(expected_revision, &unit))
        }
        ClientCommandDto::FortifyUnit {
            expected_revision,
            unit_id,
        } => {
            unit = value::unit_id(unit_id)?;
            PlayerCommand::FortifyUnit(UnitActionCommand::new(expected_revision, &unit))
        }
        ClientCommandDto::PillageRoad {
            expected_revision,
            unit_id,
        } => {
            unit = value::unit_id(unit_id)?;
            PlayerCommand::PillageRoad(UnitActionCommand::new(expected_revision, &unit))
        }
        ClientCommandDto::RepairRoad {
            expected_revision,
            unit_id,
        } => {
            unit = value::unit_id(unit_id)?;
            PlayerCommand::RepairRoad(UnitActionCommand::new(expected_revision, &unit))
        }
        ClientCommandDto::PillageImprovement {
            expected_revision,
            unit_id,
        } => {
            unit = value::unit_id(unit_id)?;
            PlayerCommand::PillageImprovement(UnitActionCommand::new(expected_revision, &unit))
        }
        ClientCommandDto::RepairImprovement {
            expected_revision,
            unit_id,
        } => {
            unit = value::unit_id(unit_id)?;
            PlayerCommand::RepairImprovement(UnitActionCommand::new(expected_revision, &unit))
        }
        _ => unreachable!("unit action decoder receives only routine unit commands"),
    };
    Ok(apply(action))
}

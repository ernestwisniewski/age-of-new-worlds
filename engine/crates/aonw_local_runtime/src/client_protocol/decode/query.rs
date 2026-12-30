use super::{ClientDecodeError, decode_city_id, decode_unit_id};
use crate::{
    CityExpansionOptionsRequest, CityFoundingOptionsRequest, CityWorkedHexOptionsRequest,
    CityYieldRequest, ReachableRequest, RoutePlanRequest, RuntimeQuery,
    StrategicResourceProjectionRequest, UnitLogisticsOptionsRequest, WorkerOptionsRequest,
};
use aonw_contracts::client::ClientQueryDto;
use aonw_domain::{HexCoord, Participant, PlayerId};

pub(crate) fn query(
    query: ClientQueryDto,
    participants: &[Participant],
) -> Result<RuntimeQuery, ClientDecodeError> {
    match query {
        ClientQueryDto::ActivityHistory { .. } | ClientQueryDto::ActivityTimeline { .. } => {
            Err(ClientDecodeError::new(
                "activity_history_unavailable",
                "auxiliary queries require a recipient journal",
            ))
        }
        query @ (ClientQueryDto::ResourceTradeOffers { .. }
        | ClientQueryDto::DiplomacyHistory { .. }) => diplomacy(query, participants),
        ClientQueryDto::EmpireOverview { expected_revision } => {
            Ok(RuntimeQuery::EmpireOverview(crate::EmpireOverviewRequest {
                expected_revision,
            }))
        }
        ClientQueryDto::CityPlanning { expected_revision } => {
            Ok(RuntimeQuery::CityPlanning(crate::CityPlanningRequest {
                expected_revision,
            }))
        }
        ClientQueryDto::PendingTurnActions { expected_revision } => {
            Ok(RuntimeQuery::PendingTurnActions(
                crate::PendingTurnActionsRequest { expected_revision },
            ))
        }
        ClientQueryDto::HexInspection {
            expected_revision,
            coordinate,
        } => Ok(RuntimeQuery::HexInspection(crate::HexInspectionRequest {
            expected_revision,
            coordinate: aonw_domain::HexCoord::new(coordinate.col, coordinate.row),
        })),
        ClientQueryDto::ResearchOptions { expected_revision } => Ok(RuntimeQuery::ResearchOptions(
            crate::ResearchOptionsRequest { expected_revision },
        )),
        query @ (ClientQueryDto::CityFoundingOptions { .. }
        | ClientQueryDto::CityWorkedHexOptions { .. }
        | ClientQueryDto::CityExpansionOptions { .. }
        | ClientQueryDto::CityYield { .. }
        | ClientQueryDto::CityEconomyDetails { .. }) => city_query(query),
        ClientQueryDto::StrategicResourceProjection { expected_revision } => {
            Ok(RuntimeQuery::StrategicResourceProjection(
                StrategicResourceProjectionRequest { expected_revision },
            ))
        }
        query @ (ClientQueryDto::ProductionOptions { .. }
        | ClientQueryDto::ProductionDetails { .. }
        | ClientQueryDto::ProductionBuildingRanks { .. }) => production(query),
        ClientQueryDto::UnitActionOptions {
            expected_revision,
            unit_id,
        } => Ok(RuntimeQuery::UnitActionOptions(
            crate::UnitActionOptionsRequest {
                include_supply_map: true,
                expected_revision,
                unit_id: decode_unit_id(unit_id)?,
            },
        )),
        ClientQueryDto::WorkerOptions {
            expected_revision,
            unit_id,
        } => Ok(RuntimeQuery::WorkerOptions(WorkerOptionsRequest {
            expected_revision,
            unit_id: decode_unit_id(unit_id)?,
        })),
        ClientQueryDto::CombatPreview {
            expected_revision,
            attacker_unit_id,
            defender,
        } => Ok(RuntimeQuery::CombatPreview(crate::CombatPreviewRequest {
            expected_revision,
            attacker_unit_id: decode_unit_id(attacker_unit_id)?,
            defender: HexCoord::new(defender.col, defender.row),
        })),
        ClientQueryDto::Reachable {
            expected_revision,
            unit_id,
        } => Ok(RuntimeQuery::Reachable(ReachableRequest {
            expected_revision,
            unit_id: decode_unit_id(unit_id)?,
        })),
        ClientQueryDto::RoutePlan {
            expected_revision,
            unit_id,
            target,
        } => Ok(RuntimeQuery::RoutePlan(RoutePlanRequest {
            expected_revision,
            unit_id: decode_unit_id(unit_id)?,
            target: HexCoord::new(target.col, target.row),
        })),
        ClientQueryDto::UnitLogisticsOptions {
            expected_revision,
            unit_id,
        } => Ok(RuntimeQuery::UnitLogisticsOptions(
            UnitLogisticsOptionsRequest {
                expected_revision,
                unit_id: decode_unit_id(unit_id)?,
            },
        )),
    }
}

fn city_query(query: ClientQueryDto) -> Result<RuntimeQuery, ClientDecodeError> {
    match query {
        ClientQueryDto::CityFoundingOptions {
            expected_revision,
            founder_unit_id,
            draft,
        } => Ok(RuntimeQuery::CityFoundingOptions(
            CityFoundingOptionsRequest {
                expected_revision,
                founder_unit_id: decode_unit_id(founder_unit_id)?,
                draft: draft.map(Into::into),
            },
        )),
        ClientQueryDto::CityWorkedHexOptions {
            expected_revision,
            city_id,
        } => Ok(RuntimeQuery::CityWorkedHexOptions(
            CityWorkedHexOptionsRequest {
                expected_revision,
                city_id: decode_city_id(city_id)?,
            },
        )),
        ClientQueryDto::CityExpansionOptions {
            expected_revision,
            city_id,
        } => Ok(RuntimeQuery::CityExpansionOptions(
            CityExpansionOptionsRequest {
                expected_revision,
                city_id: decode_city_id(city_id)?,
            },
        )),
        ClientQueryDto::CityYield {
            expected_revision,
            city_id,
        } => Ok(RuntimeQuery::CityYield(CityYieldRequest {
            expected_revision,
            city_id: decode_city_id(city_id)?,
        })),
        ClientQueryDto::CityEconomyDetails {
            expected_revision,
            city_id,
        } => Ok(RuntimeQuery::CityEconomyDetails(CityYieldRequest {
            expected_revision,
            city_id: decode_city_id(city_id)?,
        })),
        _ => unreachable!("city query dispatcher received another family"),
    }
}

fn production(query: ClientQueryDto) -> Result<RuntimeQuery, ClientDecodeError> {
    match query {
        ClientQueryDto::ProductionOptions {
            expected_revision,
            city_id,
        } => Ok(RuntimeQuery::ProductionOptions(
            crate::ProductionOptionsRequest {
                expected_revision,
                city_id: decode_city_id(city_id)?,
            },
        )),
        ClientQueryDto::ProductionDetails {
            expected_revision,
            city_id,
            target,
        } => Ok(RuntimeQuery::ProductionDetails(
            crate::ProductionDetailsRequest {
                expected_revision,
                city_id: decode_city_id(city_id)?,
                target: aonw_contract_mapping::decode_city_production_target(target),
            },
        )),
        ClientQueryDto::ProductionBuildingRanks {
            expected_revision,
            city_id,
        } => Ok(RuntimeQuery::ProductionBuildingRanks(
            crate::ProductionOptionsRequest {
                expected_revision,
                city_id: decode_city_id(city_id)?,
            },
        )),
        _ => unreachable!("production query dispatcher received another family"),
    }
}

fn diplomacy(
    query: ClientQueryDto,
    participants: &[Participant],
) -> Result<RuntimeQuery, ClientDecodeError> {
    // Reuse a validated ID on repeated queries. Unknown IDs still go through
    // normal decoding and the engine's membership checks.
    let counterpart = |value: String| {
        if let Some(player) = participants.iter().find(|p| p.id().as_str() == value) {
            return Ok(player.id().clone());
        }
        PlayerId::new(value)
            .map_err(|error| ClientDecodeError::new("invalid_target_player_id", error))
    };
    match query {
        ClientQueryDto::ResourceTradeOffers {
            expected_revision,
            counterpart_player_id,
        } => Ok(RuntimeQuery::ResourceTradeOffers(
            crate::ResourceTradeOffersRequest {
                expected_revision,
                counterpart_player_id: counterpart(counterpart_player_id)?,
            },
        )),
        ClientQueryDto::DiplomacyHistory {
            expected_revision,
            counterpart_player_id,
            before_ordinal,
        } => Ok(RuntimeQuery::DiplomacyHistory(
            crate::DiplomacyHistoryRequest {
                expected_revision,
                before_ordinal,
                counterpart_player_id: counterpart(counterpart_player_id)?,
            },
        )),
        _ => unreachable!("diplomacy query dispatcher received another family"),
    }
}

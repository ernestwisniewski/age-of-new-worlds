use std::{cmp::Reverse, collections::BTreeMap};

use aonw_domain::{CityConquestAction, HexCoord, UnitId, UnitKind, UnitPosture};
use aonw_engine::{CombatPreview, CombatTarget};
use aonw_local_runtime::{
    AttackHexRequest, AutoExploreUnitRequest, CombatPreviewRequest, LocalRuntime,
    MerchantCityRequest, MerchantDestinationView, PlayerUnitView, PlayerViewSnapshot, RuntimeError,
    RuntimeQuery, RuntimeQueryResult, UnitActionOptionsRequest, UnitActionRequest,
    UnitLogisticsOptionsRequest,
};

use super::{PolicyDecision, optional_query};
use crate::{
    AiProfile, MctsPlanner, MctsPlanningOutcome, PlannedCommand, RandomPlanner,
    RandomPlanningOutcome, StrategicAssessment, actions::best_move_command,
    policy_scoring::combat_is_acceptable, profile::AiTacticalStrategy,
};

#[derive(Clone, Copy, Eq, Ord, PartialEq, PartialOrd)]
enum Objective {
    Civilian,
    Combatant,
    City,
    DefendCity,
}

// Choose a safe opening strike, then reassess the board after it resolves.
// Stable unit IDs break ties independently of the order of the candidates.
#[derive(Clone, Copy, Eq, Ord, PartialEq, PartialOrd)]
struct Strike<'a> {
    finishes: bool,
    margin: i64,
    maximum_damage: u32,
    attacker: Reverse<&'a UnitId>,
}

struct Focus<'a> {
    objective: Objective,
    remaining: u32,
    first: Strike<'a>,
}

impl Focus<'_> {
    // A direct threat to an owned city comes first. Otherwise, prefer a
    // target the available force can finish, with captures ahead of raids.
    fn priority(&self) -> impl Ord + '_ {
        (
            self.objective == Objective::DefendCity,
            self.remaining == 0,
            self.objective,
            self.first.finishes,
            Reverse(self.remaining),
            self.first,
        )
    }
}

fn defender(snapshot: &PlayerViewSnapshot, preview: &CombatPreview) -> Option<(Objective, u32)> {
    let (objective, current) = match &preview.target {
        CombatTarget::City(id) => {
            let city = snapshot.cities().iter().find(|city| city.id() == id)?;
            (
                Objective::City,
                city.hit_points().and_then(|hp| u32::try_from(hp).ok()),
            )
        }
        CombatTarget::Unit(id) => {
            let unit = snapshot.units().iter().find(|unit| unit.id() == id)?;
            let objective = if snapshot.cities().iter().any(|city| {
                city.owner_player_id() == snapshot.recipient_player_id()
                    && unit.threatened_hexes().contains(&city.center())
            }) {
                Objective::DefendCity
            } else if preview.defender.attack > 0 {
                Objective::Combatant
            } else {
                Objective::Civilian
            };
            (objective, unit.hit_points())
        }
    };
    let maximum = preview.defender.hit_points;
    Some((objective, current.unwrap_or(maximum).min(maximum)))
}

fn strike<'a>(
    attacker: &'a PlayerUnitView,
    preview: &CombatPreview,
    health: u32,
    profile: AiProfile,
) -> Option<Strike<'a>> {
    let (minimum, maximum) = preview.outgoing_damage;
    let finishes = minimum >= health;
    // Resolution suppresses retaliation on defeat. A possible retreat or
    // a favorable roll alone is insufficient to risk losing the attacker.
    let retaliation = if finishes {
        0
    } else {
        preview.retaliation_damage.map_or(0, |(_, high)| high)
    };
    let full = preview.attacker.hit_points;
    if retaliation >= attacker.hit_points().unwrap_or(full).min(full)
        || !combat_is_acceptable(maximum, retaliation, profile)
    {
        return None;
    }
    Some(Strike {
        finishes,
        margin: i64::from(minimum.min(health)) - i64::from(retaliation),
        maximum_damage: maximum.min(health),
        attacker: Reverse(attacker.id()),
    })
}

pub(super) fn combat_command(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    profile: AiProfile,
    moved: &crate::actions::MovedUnits,
) -> Result<Option<PlannedCommand>, RuntimeError> {
    let actor = snapshot.recipient_player_id();
    if snapshot
        .units()
        .iter()
        .all(|u| u.owner_player_id() == actor)
        && snapshot
            .cities()
            .iter()
            .all(|c| c.owner_player_id() == actor)
    {
        return Ok(None);
    }
    let revision = snapshot.stamp().revision.get();
    let mut targets = BTreeMap::new();
    for unit in snapshot.units().iter().filter(|unit| {
        unit.owner_player_id() == actor
            && unit.carried_artifact_id().is_none()
            && unit.movement_units() > 0
            && unit.posture() == UnitPosture::Active
    }) {
        let query = RuntimeQuery::UnitActionOptions(UnitActionOptionsRequest {
            include_supply_map: false,
            expected_revision: revision,
            unit_id: unit.id().clone(),
        });
        let Some(RuntimeQueryResult::UnitActionOptions { options, .. }) =
            optional_query(runtime, &query)?
        else {
            continue;
        };
        for target in options.attack.targets {
            let query = RuntimeQuery::CombatPreview(CombatPreviewRequest {
                expected_revision: revision,
                attacker_unit_id: unit.id().clone(),
                defender: target.coordinate,
            });
            let Some(RuntimeQueryResult::CombatPreview { preview, .. }) =
                optional_query(runtime, &query)?
            else {
                continue;
            };
            let Some((objective, health)) = defender(snapshot, &preview) else {
                continue;
            };
            let Some(candidate) = strike(unit, &preview, health, profile) else {
                continue;
            };
            let focus = targets.entry(target.coordinate).or_insert(Focus {
                objective,
                remaining: health,
                first: candidate,
            });
            // Count support only from allies with a legal strike right now.
            focus.remaining = focus.remaining.saturating_sub(preview.outgoing_damage.0);
            focus.first = focus.first.max(candidate);
        }
    }
    let Some((hex, focus)) = targets
        .iter()
        .max_by_key(|(hex, focus)| (focus.priority(), Reverse(**hex)))
    else {
        return Ok(None);
    };
    // Only the chosen attacker can give up its raid. Keep strikes on
    // direct threats, other combatants and cities in their usual order.
    let attacker = focus.first.attacker.0;
    if focus.objective == Objective::Civilian
        && let Some(request) =
            crate::actions::garrison::cover_instead_of_raid(runtime, snapshot, attacker, moved)?
    {
        return Ok(Some(PlannedCommand::MoveUnit(request)));
    }
    Ok(Some(PlannedCommand::AttackHex(AttackHexRequest {
        expected_revision: revision,
        attacker_unit_id: attacker.clone(),
        defender: *hex,
        city_conquest_action: CityConquestAction::Capture,
    })))
}

pub(super) fn movement_command(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    assessment: &StrategicAssessment,
    profile: AiProfile,
    moved: &crate::actions::MovedUnits,
) -> Result<Option<PolicyDecision>, RuntimeError> {
    let tactical_pressure = assessment.empire().hostile_relation_count() > 0
        && assessment.empire().visible_enemy_military_count() > 0;
    if tactical_pressure {
        match profile.tactical_strategy() {
            AiTacticalStrategy::Direct => {}
            AiTacticalStrategy::Random => {
                return match RandomPlanner::new(profile.search_seed(snapshot.turn()))
                    .plan_for_turn(runtime, moved)?
                {
                    RandomPlanningOutcome::Planned(plan) => {
                        Ok(Some(PolicyDecision::direct(plan.command())))
                    }
                    RandomPlanningOutcome::NoLegalCommand { .. } => Ok(None),
                };
            }
            AiTacticalStrategy::Mcts => {
                if let Some(budget) = profile.tactical_budget() {
                    return match MctsPlanner::new(profile.search_seed(snapshot.turn()), budget)
                        .plan_for_turn(runtime, Some(moved))?
                    {
                        MctsPlanningOutcome::Planned(plan) => {
                            let evidence = crate::TacticalSearchEvidence::new(
                                plan.search_fingerprint(),
                                plan.budget(),
                                plan.stats(),
                            );
                            Ok(Some(PolicyDecision::searched(plan.command(), evidence)))
                        }
                        MctsPlanningOutcome::NoLegalCommand { .. } => Ok(None),
                    };
                }
            }
        }
    }
    Ok(best_move_command(runtime, snapshot, moved)?.map(PolicyDecision::direct))
}

pub(super) fn logistics_command(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    moved: &crate::actions::MovedUnits,
) -> Result<Option<PlannedCommand>, RuntimeError> {
    let revision = snapshot.stamp().revision.get();
    for unit in snapshot.units().iter().filter(|unit| {
        crate::actions::needs_destination(unit)
            && unit.carried_artifact_id().is_none()
            && !moved.contains(unit.id())
            && unit.posture() == UnitPosture::Active
            && matches!(unit.kind(), UnitKind::Scout | UnitKind::Merchant)
    }) {
        let result = runtime_result!(optional_query(
            runtime,
            &RuntimeQuery::UnitLogisticsOptions(UnitLogisticsOptionsRequest {
                expected_revision: revision,
                unit_id: unit.id().clone(),
            }),
        ));
        let result = some_or_continue!(result);
        let options = query_variant!(
            result,
            RuntimeQueryResult::UnitLogisticsOptions(options) => options,
            "logistics query returns logistics options"
        );
        if unit.kind() == UnitKind::Merchant {
            if let Some(destination) =
                trade_route(snapshot, unit.id(), &options.merchant_route_destinations)
            {
                return Ok(Some(PlannedCommand::AssignMerchantTradeRoute(
                    merchant_request(revision, unit.id(), &destination.city_id),
                )));
            }
            if let Some(destination) = options.merchant_travel_destinations.first() {
                return Ok(Some(PlannedCommand::MoveMerchantToCity(merchant_request(
                    revision,
                    unit.id(),
                    &destination.city_id,
                ))));
            }
        } else if options.auto_explore.is_some() {
            return Ok(Some(PlannedCommand::AutoExploreUnit(
                AutoExploreUnitRequest {
                    expected_revision: revision,
                    unit_id: unit.id().clone(),
                },
            )));
        }
    }
    Ok(None)
}

// Routes are cyclic. A merchant already returning from B to A also
// covers the outward A to B leg. Keep its orders and spread new traffic.
fn trade_route<'a>(
    snapshot: &PlayerViewSnapshot,
    unit_id: &UnitId,
    destinations: &'a [MerchantDestinationView],
) -> Option<&'a MerchantDestinationView> {
    if destinations.len() < 2 {
        return destinations.first();
    }
    let unit = snapshot.units().iter().find(|unit| unit.id() == unit_id)?;
    let position = HexCoord::new(unit.col(), unit.row());
    let origin = snapshot
        .cities()
        .iter()
        .find(|city| city.center() == position)?
        .id();
    let mut traffic = BTreeMap::new();
    for route in snapshot
        .units()
        .iter()
        .filter(|other| other.id() != unit_id)
        .filter_map(|other| Some(other.owned_details()?.merchant_trade_route()?.route()))
    {
        let other = if route.origin_city_id() == origin {
            route.destination_city_id()
        } else if route.destination_city_id() == origin {
            route.origin_city_id()
        } else {
            continue;
        };
        *traffic.entry(other).or_insert(0_u32) += 1;
    }
    destinations.iter().min_by_key(|city| {
        (
            traffic.get(&city.city_id).copied().unwrap_or_default(),
            city.estimated_turns,
            city.total_cost,
            &city.city_id,
        )
    })
}

pub(super) fn merchant_pending_command(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    unit_id: &aonw_domain::UnitId,
    route: bool,
) -> Result<Option<PlannedCommand>, RuntimeError> {
    let revision = snapshot.stamp().revision.get();
    let result = runtime_result!(runtime.query(&RuntimeQuery::UnitLogisticsOptions(
        UnitLogisticsOptionsRequest {
            expected_revision: revision,
            unit_id: unit_id.clone(),
        }
    ),));
    let options = query_variant!(
        result,
        RuntimeQueryResult::UnitLogisticsOptions(options) => options,
        "logistics query returns logistics options"
    );
    let destination = if route {
        trade_route(snapshot, unit_id, &options.merchant_route_destinations)
    } else {
        options.merchant_travel_destinations.first()
    };
    Ok(Some(destination.map_or_else(
        || {
            PlannedCommand::CancelUnitAction(UnitActionRequest {
                expected_revision: revision,
                unit_id: unit_id.clone(),
            })
        },
        |destination| {
            let request = merchant_request(revision, unit_id, &destination.city_id);
            if route {
                PlannedCommand::AssignMerchantTradeRoute(request)
            } else {
                PlannedCommand::MoveMerchantToCity(request)
            }
        },
    )))
}

fn merchant_request(
    expected_revision: u64,
    unit_id: &aonw_domain::UnitId,
    city_id: &aonw_domain::CityId,
) -> MerchantCityRequest {
    MerchantCityRequest {
        expected_revision,
        unit_id: unit_id.clone(),
        destination_city_id: city_id.clone(),
    }
}

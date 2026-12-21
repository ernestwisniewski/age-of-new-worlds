use aonw_domain::{CityId, CityProductionTarget, ResourceType, UnitKind};
use aonw_engine::{CommandRejectionCode, ProductionOptions};
use aonw_local_runtime::{
    DiplomacyRequest, LocalRuntime, PlayerViewSnapshot, ProductionCommandRequest,
    ResourceTradeOffersRequest, RuntimeError, RuntimeQuery, RuntimeQueryResult,
};

use crate::PlannedCommand;

const GOLD_PER_TURN: i64 = 2;
const DURATION: i64 = 8;

// Only presence imports can unlock a recruit on the very next plan. Oil
// and aluminium arrive at settlement and cannot fund an immediate order.
const REINFORCEMENTS: [(UnitKind, ResourceType); 2] = [
    (UnitKind::HeavyInfantry, ResourceType::Iron),
    (UnitKind::Cavalry, ResourceType::Horses),
];

pub(super) fn reinforcement(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    city: &CityId,
    options: &ProductionOptions,
) -> Result<Option<PlannedCommand>, RuntimeError> {
    let revision = snapshot.stamp().revision.get();
    let mut missing = Vec::new();
    for (unit, resource) in REINFORCEMENTS {
        let Some(option) = options
            .units()
            .iter()
            .map(aonw_engine::UnitProductionOption::option)
            .find(|option| option.target() == CityProductionTarget::Unit(unit))
        else {
            continue;
        };
        match option.rejection() {
            None => {
                return Ok(Some(PlannedCommand::Production(order(
                    city, revision, unit,
                ))));
            }
            Some(CommandRejectionCode::UnitProductionRequiresResource) => {
                missing.push((unit, resource));
            }
            Some(_) => {}
        }
    }
    if missing.is_empty() {
        return Ok(None);
    }

    trade_for_order(runtime, snapshot, city, &missing)
}

fn trade_for_order(
    runtime: &mut LocalRuntime,
    snapshot: &PlayerViewSnapshot,
    city: &CityId,
    missing: &[(UnitKind, ResourceType)],
) -> Result<Option<PlannedCommand>, RuntimeError> {
    let revision = snapshot.stamp().revision.get();
    let can_pay = can_fund_purchase(snapshot);
    let mut purchase = None;
    for relation in snapshot.diplomacy().relations() {
        let target = relation.counterpart_player_id();
        let query = RuntimeQuery::ResourceTradeOffers(ResourceTradeOffersRequest {
            expected_revision: revision,
            counterpart_player_id: target.clone(),
        });
        let RuntimeQueryResult::ResourceTradeOffers { offers, .. } = runtime.query(&query)? else {
            unreachable!("resource offers query returns offers");
        };
        if offers.blocked_by_war {
            continue;
        }
        for &(unit, resource) in missing {
            if !offers.purchases.contains(&resource) {
                continue;
            }
            if let Some(exchange) = offers.exchanges.iter().find(|exchange| {
                exchange.requested_resource == resource
                    && has_surplus(snapshot, exchange.offered_resource)
            }) {
                let request = DiplomacyRequest::OpenResourceExchange {
                    expected_revision: revision,
                    target_player_id: target.clone(),
                    offered_resource: exchange.offered_resource,
                    requested_resource: resource,
                    duration_turns: DURATION,
                    agreement_id: None,
                };
                if enables_order(runtime, &request, city, unit)? {
                    return Ok(Some(PlannedCommand::Diplomacy(request)));
                }
            } else if purchase.is_none()
                && can_pay
                && offers.maximum_gold_per_turn >= Some(GOLD_PER_TURN)
            {
                let request = DiplomacyRequest::OpenResourceTrade {
                    expected_revision: revision,
                    target_player_id: target.clone(),
                    resource,
                    gold_per_turn: GOLD_PER_TURN,
                    duration_turns: DURATION,
                    agreement_id: None,
                };
                if enables_order(runtime, &request, city, unit)? {
                    purchase = Some(PlannedCommand::Diplomacy(request));
                }
            }
        }
    }
    Ok(purchase)
}

fn order(city: &CityId, revision: u64, unit: UnitKind) -> ProductionCommandRequest {
    ProductionCommandRequest::StartUnitProduction {
        expected_revision: revision,
        city_id: city.clone(),
        unit,
        resource_option_index: None,
    }
}

// A missing deposit is the first blocker. Supply or another rule can still
// reject the unit. Check both commands in isolation before committing a deal.
fn enables_order(
    runtime: &LocalRuntime,
    request: &DiplomacyRequest,
    city: &CityId,
    unit: UnitKind,
) -> Result<bool, RuntimeError> {
    let mut branch = runtime.simulation_clone();
    let trade = branch.diplomacy(request)?;
    if !trade.is_accepted() {
        return Ok(false);
    }
    Ok(branch
        .production(&order(city, trade.stamp.revision.get(), unit))?
        .is_accepted())
}

fn has_surplus(snapshot: &PlayerViewSnapshot, resource: ResourceType) -> bool {
    snapshot
        .economy()
        .strategic_resource_inventory()
        .balances
        .iter()
        .any(|balance| {
            balance.resource == resource
                && !balance.stockpiled
                && balance.controlled_deposits.saturating_sub(balance.exports) > 1
        })
}

fn can_fund_purchase(snapshot: &PlayerViewSnapshot) -> bool {
    let actor = snapshot.recipient_player_id();
    let cities = snapshot
        .cities()
        .iter()
        .filter(|city| city.owner_player_id() == actor)
        .count();
    let reserve = 6 + 2 * i128::try_from(cities).expect("city count fits i128");
    let committed = snapshot
        .diplomacy()
        .resource_trade_agreements()
        .iter()
        .filter(|deal| deal.importer_player_id() == actor)
        .map(|deal| i128::from(deal.gold_per_turn()) * i128::from(deal.remaining_turns()))
        .sum::<i128>();
    // Wealth may end when the city switches to recruitment.
    let forecast = snapshot.economy().forecast();
    let deficit = (i128::from(forecast.upkeep.total()) - i128::from(forecast.city_income)).max(0);
    i128::from(snapshot.economy().gold())
        >= reserve + committed + i128::from(DURATION) * (i128::from(GOLD_PER_TURN) + deficit)
}

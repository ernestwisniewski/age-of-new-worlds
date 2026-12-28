use aonw_domain::{CityId, FieldImprovementKind, HexCoord, ResourceType};

use super::StrategicResourceProjection;

/// Expected unit demand at current production and agreed trade rates.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct StrategicResourceUpkeep {
    /// Total requirement of deployed units per settlement.
    pub per_turn: i64,
    /// Current movement penalty per tank in fixed-point units, independent of next turn.
    pub movement_penalty_units: u32,
    /// Demand at risk next settlement, bounded by the unit requirement.
    pub shortfall: i64,
    /// Full settlements covered by free stock, or no limit at a nonnegative net flow.
    pub turns_covered: Option<i64>,
}

impl StrategicResourceUpkeep {
    pub(super) fn forecast(per_turn: i64, available: i64, net: i64, limited: bool) -> Option<Self> {
        if per_turn == 0 {
            return None;
        }
        let (shortfall, turns_covered) = if net < 0 {
            // Free stock is nonnegative. Divide before negating so even
            // i64::MIN is a valid net flow. Any uncovered exports do not
            // increase the shortfall beyond the army's own requirement.
            let missing = (available + net).saturating_neg().clamp(0, per_turn);
            (missing, Some(-(available / net)))
        } else {
            (0, None)
        };
        Some(Self {
            per_turn,
            movement_penalty_units: if limited {
                aonw_domain::MovementUnits::PER_POINT
            } else {
                0
            },
            shortfall,
            turns_covered,
        })
    }
}

/// Recipient-owned strategic balances, including zero and unrevealed kinds.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct StrategicResourceBalance {
    pub resource: ResourceType,
    pub stockpiled: bool,
    pub controlled_deposits: i64,
    pub available: i64,
    pub allocated: i64,
    pub stored_total: i64,
    pub domestic_production: i64,
    pub imports: i64,
    pub exports: i64,
    pub net_per_turn: i64,
    pub unit_upkeep: Option<StrategicResourceUpkeep>,
    pub source_count: i64,
    pub shortage: bool,
    pub no_free_stock: bool,
}

impl StrategicResourceBalance {
    /// Creates a zero balance for an explicit resource kind.
    #[must_use]
    pub const fn empty(resource: ResourceType) -> Self {
        Self {
            resource,
            stockpiled: resource.is_stockpiled(),
            controlled_deposits: 0,
            available: 0,
            allocated: 0,
            stored_total: 0,
            domestic_production: 0,
            imports: 0,
            exports: 0,
            net_per_turn: 0,
            unit_upkeep: None,
            source_count: 0,
            shortage: false,
            no_free_stock: false,
        }
    }
}

/// One stockpiled resource already reserved by a recipient-owned city queue.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct StrategicResourceAllocation {
    pub city_id: CityId,
    pub resource: ResourceType,
    pub amount: i64,
}

/// One controlled, revealed deposit, including deposits without extraction.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct StrategicResourceDeposit {
    pub city_id: CityId,
    pub coordinate: HexCoord,
    pub resource: ResourceType,
    pub improvement: Option<FieldImprovementKind>,
    pub amount_per_turn: Option<i64>,
}

/// Complete actor-only inventory; construction does not settle or refund stock.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct StrategicResourceInventory {
    pub balances: [StrategicResourceBalance; 7],
    pub available_type_count: u8,
    pub shortage_type_count: u8,
    pub attention_count: u32,
    pub expiring_trade_ids: Box<[String]>,
    pub allocations: Box<[StrategicResourceAllocation]>,
    pub deposits: Box<[StrategicResourceDeposit]>,
    pub production: StrategicResourceProjection,
}

#[cfg(test)]
mod tests {
    use super::StrategicResourceUpkeep;

    #[test]
    fn coverage_handles_extreme_net_losses_without_overflow_or_excess_shortfall() {
        for (available, net, gap, turns) in [
            (i64::MAX, i64::MIN, 1, 0),
            (0, i64::MIN, 2, 0),
            (i64::MAX, -1, 0, i64::MAX),
        ] {
            let forecast = StrategicResourceUpkeep::forecast(2, available, net, false).unwrap();
            assert_eq!(forecast.shortfall, gap);
            assert_eq!(forecast.turns_covered, Some(turns));
        }
    }
}

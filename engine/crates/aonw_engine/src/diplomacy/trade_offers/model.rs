use aonw_domain::{PlayerId, ResourceType};

/// Inspect resource offers for one known bilateral contact at an exact revision.
#[derive(Clone, Copy, Debug)]
pub struct ResourceTradeOffersQuery<'query> {
    pub(super) expected_revision: u64,
    pub(super) counterpart: &'query PlayerId,
}

impl<'query> ResourceTradeOffersQuery<'query> {
    /// The recipient comes exclusively from the authoritative execution context.
    #[must_use]
    pub const fn new(expected_revision: u64, counterpart: &'query PlayerId) -> Self {
        Self {
            expected_revision,
            counterpart,
        }
    }
}

/// Recommended one-unit trades, without foreign balances, deposits or research.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ResourceTradeOffers {
    pub revision: u64,
    pub counterpart_player_id: PlayerId,
    pub blocked_by_war: bool,
    /// Largest current payment the actor can submit. None disables purchases.
    /// This does not predict future income or guarantee future settlement.
    pub maximum_gold_per_turn: Option<i64>,
    /// At most seven kinds in canonical strategic-resource order.
    pub purchases: Box<[ResourceType]>,
    /// At most 42 distinct ordered pairs in canonical resource order.
    pub exchanges: Box<[ResourceExchangeOffer]>,
}

/// A reciprocal one-unit exchange selected by shared export and duplicate policies.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct ResourceExchangeOffer {
    pub offered_resource: ResourceType,
    pub requested_resource: ResourceType,
}

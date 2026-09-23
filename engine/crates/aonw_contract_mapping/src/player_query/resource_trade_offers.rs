use aonw_contracts::client::{ClientQueryResultDto, ResourceExchangeOfferDto};
use aonw_engine::ResourceTradeOffers;
use aonw_projection::SessionStamp;

/// Copies bounded engine-owned offers through the shared resource mapping.
#[must_use]
pub fn encode_resource_trade_offers(
    stamp: SessionStamp,
    value: &ResourceTradeOffers,
) -> ClientQueryResultDto {
    ClientQueryResultDto::ResourceTradeOffers {
        stamp: crate::encode_client_stamp(stamp),
        counterpart_player_id: value.counterpart_player_id.as_str().to_owned(),
        blocked_by_war: value.blocked_by_war,
        maximum_gold_per_turn: value.maximum_gold_per_turn,
        purchases: value
            .purchases
            .iter()
            .copied()
            .map(crate::encode_resource)
            .collect(),
        exchanges: value
            .exchanges
            .iter()
            .map(|offer| ResourceExchangeOfferDto {
                offered_resource: crate::encode_resource(offer.offered_resource),
                requested_resource: crate::encode_resource(offer.requested_resource),
            })
            .collect(),
    }
}

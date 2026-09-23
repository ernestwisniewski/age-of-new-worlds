mod error;
mod history;
mod message;
mod model;
mod proposal;
mod resource_trade;
pub(crate) mod support;
mod trade_offers;
mod trade_policy;
mod war_gift;

pub use error::DiplomacyError;
pub use history::{
    DIPLOMACY_HISTORY_PAGE_SIZE, DiplomacyHistory, DiplomacyHistoryError, DiplomacyHistoryPoint,
    DiplomacyHistoryQuery,
};
pub use model::{
    DeclareWarCommand, OpenResourceExchangeCommand, OpenResourceTradeCommand,
    RespondDiplomaticMessageCommand, RespondDiplomaticProposalCommand,
    SendDiplomaticMessageCommand, SendDiplomaticProposalCommand, SendGoldGiftCommand,
};
pub use trade_offers::{
    ResourceExchangeOffer, ResourceTradeOffers, ResourceTradeOffersError, ResourceTradeOffersQuery,
};

pub(crate) use message::{apply_respond_message, apply_send_message};
pub(crate) use model::DiplomacyMutation;
pub(crate) use proposal::{apply_respond_proposal, apply_send_proposal};
pub(crate) use resource_trade::{apply_open_resource_exchange, apply_open_resource_trade};
pub(crate) use war_gift::{apply_declare_war, apply_send_gold_gift};

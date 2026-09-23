use serde::{Deserialize, Serialize};

/// One recipient-safe reciprocal resource exchange.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ResourceExchangeOfferDto {
    pub offered_resource: crate::ResourceTypeDto,
    pub requested_resource: crate::ResourceTypeDto,
}

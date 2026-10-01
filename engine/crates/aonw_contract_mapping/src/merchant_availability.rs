use aonw_contracts::client::MerchantActionAvailabilityDto;
use aonw_engine::MerchantActionAvailability;

/// Maps authoritative merchant availability into its language-neutral wire value.
#[must_use]
pub const fn encode_merchant_availability(
    value: MerchantActionAvailability,
) -> MerchantActionAvailabilityDto {
    match value {
        MerchantActionAvailability::Available => MerchantActionAvailabilityDto::Available,
        MerchantActionAvailability::NotMerchant => MerchantActionAvailabilityDto::NotMerchant,
        MerchantActionAvailability::MatchFinished => MerchantActionAvailabilityDto::MatchFinished,
        MerchantActionAvailability::TurnPlayerNotActive => {
            MerchantActionAvailabilityDto::TurnPlayerNotActive
        }
        MerchantActionAvailability::StateRevisionOverflow => {
            MerchantActionAvailabilityDto::StateRevisionOverflow
        }
        MerchantActionAvailability::Working => MerchantActionAvailabilityDto::Working,
        MerchantActionAvailability::Fortified => MerchantActionAvailabilityDto::Fortified,
        MerchantActionAvailability::RouteConflict => MerchantActionAvailabilityDto::RouteConflict,
        MerchantActionAvailability::MerchantNotInCity => {
            MerchantActionAvailabilityDto::MerchantNotInCity
        }
        MerchantActionAvailability::NoDestination => MerchantActionAvailabilityDto::NoDestination,
        MerchantActionAvailability::NoPath => MerchantActionAvailabilityDto::NoPath,
    }
}

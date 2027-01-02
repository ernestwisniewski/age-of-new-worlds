use serde::Deserialize;

use crate::CoordinateDto;

// Commands enter through client, server and replay documents. Reject an orphan
// bypass at their shared boundary before any adapter can treat it as a single road.
pub(super) type RoadOrder = (
    u64,
    String,
    Option<String>,
    Option<CoordinateDto>,
    bool,
    Option<CoordinateDto>,
);

pub(super) fn road_order<'de, D: serde::Deserializer<'de>>(
    input: D,
) -> Result<RoadOrder, D::Error> {
    #[derive(Deserialize)]
    #[serde(rename_all = "camelCase", deny_unknown_fields)]
    struct Order {
        expected_revision: u64,
        unit_id: String,
        #[serde(default, deserialize_with = "city_when_present")]
        destination: Option<String>,
        #[serde(default, deserialize_with = "CoordinateDto::road_site_when_present")]
        bypass: Option<CoordinateDto>,
        #[serde(default, deserialize_with = "crate::supplied")]
        report_stop: bool,
        #[serde(default, deserialize_with = "CoordinateDto::road_site_when_present")]
        repair: Option<CoordinateDto>,
    }
    fn city_when_present<'de, D: serde::Deserializer<'de>>(
        input: D,
    ) -> Result<Option<String>, D::Error> {
        String::deserialize(input).map(Some)
    }

    let order = Order::deserialize(input)?;
    if order.repair.is_some() && order.destination.is_some() {
        return Err(serde::de::Error::custom(
            "repair cannot build a road corridor",
        ));
    }
    if order.bypass.is_some() && order.destination.is_none() {
        return Err(serde::de::Error::custom(
            "road bypass requires a destination",
        ));
    }
    if order.report_stop && order.bypass.is_none() {
        return Err(serde::de::Error::custom("only a bypass can report a stop"));
    }
    Ok((
        order.expected_revision,
        order.unit_id,
        order.destination,
        order.bypass,
        order.report_stop,
        order.repair,
    ))
}

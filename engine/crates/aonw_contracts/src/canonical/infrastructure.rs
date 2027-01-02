use serde::{Deserialize, Serialize};

use super::{CoordinateDto, FieldImprovementKindDto};

/// One persisted economic field improvement.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(remote = "Self", rename_all = "camelCase", deny_unknown_fields)]
pub struct FieldImprovementDto {
    pub coordinate: CoordinateDto,
    pub kind: FieldImprovementKindDto,
    pub built_by_city_id: Option<String>,
    /// Present only on damaged improvements. Omitted on all historical states.
    #[serde(
        default,
        skip_serializing_if = "std::ops::Not::not",
        deserialize_with = "crate::supplied"
    )]
    pub pillaged: bool,
}

impl Serialize for FieldImprovementDto {
    fn serialize<S: serde::Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        Self::serialize(self, serializer)
    }
}

impl<'de> Deserialize<'de> for FieldImprovementDto {
    fn deserialize<D: serde::Deserializer<'de>>(input: D) -> Result<Self, D::Error> {
        let field = Self::deserialize(input)?;
        if field.pillaged && !field.kind.can_be_pillaged() {
            return Err(serde::de::Error::custom("unsupported pillaged improvement"));
        }
        Ok(field)
    }
}

impl FieldImprovementKindDto {
    pub(crate) const fn can_be_pillaged(self) -> bool {
        matches!(
            self,
            Self::Farm
                | Self::RiverFarm
                | Self::Mine
                | Self::CoalShaft
                | Self::BauxiteMine
                | Self::UraniumMine
                | Self::OilWell
        )
    }
}

/// One persisted transport segment.
#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct TransportSegmentDto {
    pub coordinate: CoordinateDto,
    pub kind: TransportSegmentKindDto,
    pub condition: TransportConditionDto,
    pub built_by_player_id: String,
    pub built_by_city_id: Option<String>,
}

/// Persisted transport segment identity.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum TransportSegmentKindDto {
    Road,
}

/// Current transport segment condition.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum TransportConditionDto {
    Operational,
    Pillaged,
}

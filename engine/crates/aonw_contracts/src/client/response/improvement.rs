use serde::{Deserialize, Deserializer, Serialize};

use super::YieldValueDto;
use crate::{FieldImprovementKindDto, ResourceTypeDto};

/// Action available at the selected unit's location.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum ImprovementActionDto {
    /// Disables the hostile field improvement.
    Pillage,
    /// Restores the owner's damaged field improvement.
    Repair,
}

/// Field bonus at stake. Only the owner learns about restored extraction.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ImprovementImpactDto {
    /// Legal action on this revision.
    pub action: ImprovementActionDto,
    /// Identity of the visible improvement.
    pub improvement: FieldImprovementKindDto,
    /// Unsigned improvement bonus before city modifiers.
    #[serde(deserialize_with = "yields")]
    pub yields: YieldValueDto,
    /// Known operational deposit after a repair.
    #[serde(
        default,
        skip_serializing_if = "Option::is_none",
        deserialize_with = "resource"
    )]
    pub resource: Option<ResourceTypeDto>,
    /// Extraction restored per turn, zero without a resource.
    pub amount_per_turn: u32,
}

impl ImprovementImpactDto {
    pub(super) fn when_present<'de, D: Deserializer<'de>>(
        input: D,
    ) -> Result<Option<Self>, D::Error> {
        crate::canonical::deserialize_object(input, "an improvement impact object").map(Some)
    }

    pub(super) fn consistent(self) -> bool {
        let yields = self.yields;
        self.improvement.can_be_pillaged()
            && [yields.food, yields.production, yields.gold, yields.defense]
                .into_iter()
                .all(|n| u32::try_from(n).is_ok())
            && match (self.resource, self.amount_per_turn) {
                (None, 0) => true,
                (Some(resource), 1) => {
                    self.action == ImprovementActionDto::Repair
                        && matches!(
                            (self.improvement, resource),
                            (FieldImprovementKindDto::OilWell, ResourceTypeDto::Oil)
                                | (
                                    FieldImprovementKindDto::BauxiteMine,
                                    ResourceTypeDto::Aluminium
                                )
                        )
                }
                _ => false,
            }
    }
}

fn yields<'de, D: Deserializer<'de>>(input: D) -> Result<YieldValueDto, D::Error> {
    crate::canonical::deserialize_object(input, "an improvement yield object")
}

fn resource<'de, D: Deserializer<'de>>(input: D) -> Result<Option<ResourceTypeDto>, D::Error> {
    ResourceTypeDto::deserialize(input).map(Some)
}

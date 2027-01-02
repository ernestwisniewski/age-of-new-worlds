use serde::{Deserialize, Deserializer, Serialize};

use super::YieldValueDto;
use crate::{CoordinateDto, FieldImprovementKindDto, ResourceTypeDto};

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

/// One revision-bound route to a damaged improvement belonging to this worker's owner.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ImprovementRepairPlanDto {
    /// Current position through the damaged site, inclusive.
    #[serde(deserialize_with = "crate::canonical::repair::repair_path")]
    pub path: Vec<CoordinateDto>,
    /// Expected turn advances until repair, zero for the current site.
    pub turns: u32,
    /// Expected field bonus and extraction restored on completion.
    #[serde(deserialize_with = "repair_impact")]
    pub impact: ImprovementImpactDto,
    /// Whether this repair restores extraction of a resource in shortage.
    pub shortage: bool,
}

fn repair_impact<'de, D: Deserializer<'de>>(input: D) -> Result<ImprovementImpactDto, D::Error> {
    crate::canonical::deserialize_object(input, "an improvement repair impact object")
}

pub(super) fn repair_plans<'de, D: Deserializer<'de>>(
    input: D,
) -> Result<Vec<ImprovementRepairPlanDto>, D::Error> {
    #[derive(Deserialize)]
    #[serde(transparent)]
    struct Plan(#[serde(deserialize_with = "read_plan")] ImprovementRepairPlanDto);

    fn read_plan<'de, D: Deserializer<'de>>(
        input: D,
    ) -> Result<ImprovementRepairPlanDto, D::Error> {
        crate::canonical::deserialize_object(input, "an improvement repair plan object")
    }

    let plans: Vec<_> = Vec::<Plan>::deserialize(input)?
        .into_iter()
        .map(|plan| plan.0)
        .collect();
    if plans.is_empty() || !consistent_plans(&plans) {
        return Err(serde::de::Error::custom("invalid improvement repair plans"));
    }
    Ok(plans)
}

pub(super) fn consistent_plans(plans: &[ImprovementRepairPlanDto]) -> bool {
    let mut endpoints = std::collections::BTreeSet::new();
    plans.len() <= 8
        && plans.iter().all(|plan| {
            plan.path
                .last()
                .is_some_and(|end| endpoints.insert((end.col, end.row)))
                && crate::canonical::repair::valid_path(&plan.path)
                && usize::try_from(plan.turns).ok() == plan.path.len().checked_sub(1)
                && plan.impact.action == ImprovementActionDto::Repair
                && plan.impact.consistent()
                && (!plan.shortage || plan.impact.resource.is_some())
        })
}

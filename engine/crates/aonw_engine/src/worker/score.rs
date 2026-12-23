use super::model::WorkerAutomationOption;
use crate::economy::rules::tile_base_yield;
use crate::{EconomyQueryError, YieldValue};
use aonw_content::{EconomyBalance, TileDefinition, WorkerImprovementDefinition};
use aonw_domain::{CityId, GameState};
use std::cmp::Ordering;

#[derive(Clone, Debug)]
pub(super) struct Candidate {
    pub(super) option: WorkerAutomationOption,
    pub(super) score: i128,
    pub(super) build_turns: u32,
    pub(super) city_id: CityId,
    pub(super) improvement_rank: usize,
}

impl Candidate {
    pub(super) fn compare_preference(&self, other: &Self) -> Ordering {
        other
            .option
            .movement_cost_units()
            .cmp(&self.option.movement_cost_units())
            .then_with(|| self.score.cmp(&other.score))
            .then_with(|| other.build_turns.cmp(&self.build_turns))
            .then_with(|| other.city_id.cmp(&self.city_id))
            .then_with(|| other.option.target().cmp(&self.option.target()))
            .then_with(|| other.improvement_rank.cmp(&self.improvement_rank))
    }
}

pub(super) fn improvement_score(
    state: &GameState,
    definition: WorkerImprovementDefinition,
    tile: &TileDefinition,
    balance: &EconomyBalance,
) -> Result<i128, EconomyQueryError> {
    let base = tile_base_yield(state, tile, balance)?;
    Ok(improvement_priority(definition)
        + i128::from(base.food) * 20
        + i128::from(base.production) * 5)
}

// Terrain and deposits add the same amount to every option on one tile.
pub(super) fn improvement_priority(definition: WorkerImprovementDefinition) -> i128 {
    weighted(definition.yield_delta().into()) + if definition.specialist() { 700 } else { 0 }
}

// Strategic preferences belong to the planner; economic output belongs to economy.
pub(super) fn weighted(value: YieldValue) -> i128 {
    i128::from(value.food) * 1_000
        + i128::from(value.production) * 300
        + i128::from(value.gold) * 180
        + i128::from(value.defense) * 80
}

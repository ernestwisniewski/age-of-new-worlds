use std::num::NonZeroU32;

use super::ResearchOption;
use super::rules::selection_overflow_cap;
use crate::TechnologyAvailability;

/// Current-rate forecast. Available choices include the overflow transferred by
/// selecting now; active research already contains that transfer in progress.
/// Completion requires a positive research tick, even if progress covers cost.
pub(super) fn turns_remaining(
    option: &ResearchOption,
    science_per_turn: i64,
    stored_science: i64,
) -> Option<NonZeroU32> {
    if science_per_turn <= 0 || option.effective_cost() == 0 {
        return None;
    }
    let transferred = match option.availability() {
        TechnologyAvailability::Available => {
            stored_science.clamp(0, selection_overflow_cap(option.effective_cost()))
        }
        TechnologyAvailability::Active => 0,
        _ => return None,
    };
    let cost = i64::from(option.effective_cost());
    let remaining = (cost - option.progress().clamp(0, cost) - transferred).max(0);
    let turns = remaining / science_per_turn + i64::from(remaining % science_per_turn != 0);
    u32::try_from(turns.max(1)).ok().and_then(NonZeroU32::new)
}

#[cfg(test)]
#[path = "forecast_tests.rs"]
mod tests;

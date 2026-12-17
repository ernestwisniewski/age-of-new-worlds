use crate::{EngineContext, TechnologyUnlockQuery};
use aonw_content::{EconomyBalance, TileDefinition};
use aonw_domain::{GameState, PlayerId, PlayerResearchState};

pub(super) fn worked_score(
    state: &GameState,
    tile: &TileDefinition,
    balance: &EconomyBalance,
) -> i32 {
    clamp_score(base_score(state, tile, balance))
}

pub(super) fn expansion_score(
    state: &GameState,
    context: EngineContext<'_>,
    player: &PlayerId,
    tile: &TileDefinition,
) -> i32 {
    // Preserve authored scores. A hidden initial deposit must not influence
    // the founding suggestions until its owner has researched it.
    let has_deposit = !tile.resources().is_empty()
        || crate::economy::deposits::placement(state, tile.coordinate()).is_some_and(|resource| {
            let empty = PlayerResearchState::default();
            let research = state.research().players().get(player).unwrap_or(&empty);
            TechnologyUnlockQuery::new(context.ruleset(), research).is_resource_revealed(resource)
        });
    let score = base_score(state, tile, &context.ruleset().economy())
        .saturating_add(
            if tile
                .terrain_tags()
                .contains(&aonw_content::TerrainType::River)
            {
                10
            } else {
                0
            },
        )
        .saturating_add(if has_deposit { 5 } else { 0 });
    clamp_score(score)
}

fn base_score(state: &GameState, tile: &TileDefinition, balance: &EconomyBalance) -> i64 {
    let Ok(value) = crate::economy::rules::tile_base_yield(state, tile, balance) else {
        return i64::MIN;
    };
    value
        .food
        .saturating_mul(100)
        .saturating_add(value.production.saturating_mul(30))
        .saturating_add(value.gold.saturating_mul(10))
        .saturating_add(value.defense)
}

fn clamp_score(score: i64) -> i32 {
    i32::try_from(score.clamp(i64::from(i32::MIN), i64::from(i32::MAX)))
        .expect("clamped city score fits i32")
}

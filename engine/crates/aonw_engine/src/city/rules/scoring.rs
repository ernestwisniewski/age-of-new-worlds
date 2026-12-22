use crate::economy::deposits::tile_resources;
use crate::economy::rules::domain_resource;
use crate::economy::tile_output::{tile_base_yield, tile_yield, yield_with_resources};
use crate::{EngineContext, TechnologyUnlockQuery, YieldValue};
use aonw_content::TileDefinition;
use aonw_domain::{GameState, HexCoord, PlayerId, PlayerResearchState};

pub(super) fn worked_score(
    state: &GameState,
    context: EngineContext<'_>,
    coordinate: HexCoord,
) -> i32 {
    // Residents work the full improved tile. Idle improvement bonuses only apply after selection.
    tile_yield(state, context, coordinate).map_or(i32::MIN, |value| clamp_score(yield_score(value)))
}

// Founding previews must disclose neither yields nor tie breakers from
// resources the acting player cannot see, regardless of their source.
pub(super) fn founding_score(
    state: &GameState,
    context: EngineContext<'_>,
    tile: &TileDefinition,
) -> i32 {
    let empty = PlayerResearchState::default();
    let research = state
        .research()
        .players()
        .get(context.actor_player_id())
        .unwrap_or(&empty);
    let technology = TechnologyUnlockQuery::new(context.ruleset(), research);
    let mut resources = tile_resources(state, tile)
        .filter(|&resource| technology.is_resource_revealed(domain_resource(resource)))
        .peekable();
    let has_deposit = resources.peek().is_some();
    let Ok(value) = yield_with_resources(tile, &context.ruleset().economy(), resources) else {
        return i32::MIN;
    };
    territory_score(tile, value, has_deposit)
}

pub(super) fn expansion_score(
    state: &GameState,
    context: EngineContext<'_>,
    player: &PlayerId,
    tile: &TileDefinition,
) -> i32 {
    // Automatic expansion is part of replay settlement. Preserve its authored scores.
    let has_deposit = !tile.resources().is_empty()
        || crate::economy::deposits::placement(state, tile.coordinate()).is_some_and(|resource| {
            let empty = PlayerResearchState::default();
            let research = state.research().players().get(player).unwrap_or(&empty);
            TechnologyUnlockQuery::new(context.ruleset(), research).is_resource_revealed(resource)
        });
    let Ok(value) = tile_base_yield(state, tile, &context.ruleset().economy()) else {
        return i32::MIN;
    };
    territory_score(tile, value, has_deposit)
}

fn territory_score(tile: &TileDefinition, value: YieldValue, has_deposit: bool) -> i32 {
    let score = yield_score(value)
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

fn yield_score(value: YieldValue) -> i64 {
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

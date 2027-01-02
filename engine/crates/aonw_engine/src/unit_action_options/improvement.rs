use aonw_domain::{FieldImprovementKind, GameState, HexCoord, ResourceType};

use crate::{
    EngineContext,
    economy::rules::{EXTRACTION_PER_TURN, extraction_after_repair},
};

/// Site bonuses changed by pillaging or repairing an improvement. Yields are
/// nominal per-tile values before city staffing, rounding or modifiers.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct ImprovementImpact {
    /// Farm or extraction site on the visible tile.
    pub kind: FieldImprovementKind,
    /// Food from the improvement alone.
    pub food: u32,
    /// Production from the improvement alone.
    pub production: u32,
    /// Gold from the improvement alone.
    pub gold: u32,
    /// Defense from the improvement alone.
    pub defense: u32,
    /// Known strategic deposit that a repair will bring back online.
    pub resource: Option<ResourceType>,
    /// Raw extraction restored before allocations, upkeep and trades.
    pub amount_per_turn: u32,
}

impl ImprovementImpact {
    pub(crate) fn at(state: &GameState, context: EngineContext<'_>, hex: HexCoord) -> Option<Self> {
        let field = state.infrastructure().field_improvement_at(hex)?;
        let kind = field.kind();
        let delta = context.ruleset().worker().improvement(kind)?.yield_delta();
        // Raiders see the site's nominal yield, never the owner's research or stockpile.
        let resource = if field.is_pillaged() {
            extraction_after_repair(state, context, field)
        } else {
            None
        };
        Some(Self {
            kind,
            food: u32::try_from(delta.food()).ok()?,
            production: u32::try_from(delta.production()).ok()?,
            gold: u32::try_from(delta.gold()).ok()?,
            defense: u32::try_from(delta.defense()).ok()?,
            resource,
            amount_per_turn: if resource.is_some() {
                EXTRACTION_PER_TURN
            } else {
                0
            },
        })
    }
}

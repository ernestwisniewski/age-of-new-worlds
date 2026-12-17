//! A generated deposit supplements the immutable map. Imported states may
//! repeat an authored resource on the same tile, which still counts only once.

use aonw_content::{ResourceType, TileDefinition};
use aonw_domain::{GameState, HexCoord};

pub(crate) fn placement(
    state: &GameState,
    coordinate: HexCoord,
) -> Option<aonw_domain::ResourceType> {
    let placements = state.economy().initial_resource_distribution().placements();
    let index = placements
        .binary_search_by_key(&coordinate, |value| value.coordinate())
        .ok()?;
    Some(placements[index].resource())
}

pub(crate) fn tile_resources<'a>(
    state: &GameState,
    tile: &'a TileDefinition,
) -> impl Iterator<Item = ResourceType> + use<'a> {
    let placed = placement(state, tile.coordinate())
        .map(content_resource)
        .filter(|value| !tile.resources().contains(value));
    tile.resources().iter().copied().chain(placed)
}

pub(crate) const fn content_resource(resource: aonw_domain::ResourceType) -> ResourceType {
    match resource {
        aonw_domain::ResourceType::Wheat => ResourceType::Wheat,
        aonw_domain::ResourceType::Fish => ResourceType::Fish,
        aonw_domain::ResourceType::Deer => ResourceType::Deer,
        aonw_domain::ResourceType::Sheep => ResourceType::Sheep,
        aonw_domain::ResourceType::Rice => ResourceType::Rice,
        aonw_domain::ResourceType::Cow => ResourceType::Cow,
        aonw_domain::ResourceType::Apple => ResourceType::Apple,
        aonw_domain::ResourceType::Banana => ResourceType::Banana,
        aonw_domain::ResourceType::Citrus => ResourceType::Citrus,
        aonw_domain::ResourceType::Gold => ResourceType::Gold,
        aonw_domain::ResourceType::Silver => ResourceType::Silver,
        aonw_domain::ResourceType::Gems => ResourceType::Gems,
        aonw_domain::ResourceType::Silk => ResourceType::Silk,
        aonw_domain::ResourceType::Spices => ResourceType::Spices,
        aonw_domain::ResourceType::Cotton => ResourceType::Cotton,
        aonw_domain::ResourceType::Grapes => ResourceType::Grapes,
        aonw_domain::ResourceType::Ivory => ResourceType::Ivory,
        aonw_domain::ResourceType::Pearls => ResourceType::Pearls,
        aonw_domain::ResourceType::Coffee => ResourceType::Coffee,
        aonw_domain::ResourceType::Cocoa => ResourceType::Cocoa,
        aonw_domain::ResourceType::Tobacco => ResourceType::Tobacco,
        aonw_domain::ResourceType::Sugar => ResourceType::Sugar,
        aonw_domain::ResourceType::Iron => ResourceType::Iron,
        aonw_domain::ResourceType::Coal => ResourceType::Coal,
        aonw_domain::ResourceType::Oil => ResourceType::Oil,
        aonw_domain::ResourceType::Aluminium => ResourceType::Aluminium,
        aonw_domain::ResourceType::Uranium => ResourceType::Uranium,
        aonw_domain::ResourceType::Horses => ResourceType::Horses,
        aonw_domain::ResourceType::Marble => ResourceType::Marble,
    }
}

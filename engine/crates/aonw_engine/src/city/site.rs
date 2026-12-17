use aonw_content::TerrainType;

pub(crate) const fn can_found_on_terrain(terrain: TerrainType) -> bool {
    terrain.permits_city_center()
}

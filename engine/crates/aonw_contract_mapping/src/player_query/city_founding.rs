use aonw_contracts::CoordinateDto;
use aonw_contracts::client::CityFoundingPreviewDto;
use aonw_domain::{HexCoord, UnitId};
use aonw_engine::CityFoundingOptionsQuery;

/// Owned inputs shared by local and authenticated founding queries.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct CityFoundingOptionsRequest {
    /// Expected canonical revision.
    pub expected_revision: u64,
    /// Controlled founder.
    pub founder_unit_id: UnitId,
    /// An explicit preview overrides any saved draft for this query only.
    pub draft: Option<CityFoundingPreview>,
}

impl CityFoundingOptionsRequest {
    /// Borrows the selection without changing canonical state.
    #[must_use]
    pub fn as_query(&self) -> CityFoundingOptionsQuery<'_> {
        let query = CityFoundingOptionsQuery::new(self.expected_revision, &self.founder_unit_id);
        match &self.draft {
            Some(draft) => query.with_draft(&draft.selected_controlled_hexes, draft.toggle),
            None => query,
        }
    }
}

/// Proposed territory and optional change, pending validation by the engine.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct CityFoundingPreview {
    /// Selected non-center territory, including an explicit empty selection.
    pub selected_controlled_hexes: Box<[HexCoord]>,
    /// Single coordinate to add or remove, if any.
    pub toggle: Option<HexCoord>,
}

impl From<CityFoundingPreviewDto> for CityFoundingPreview {
    fn from(value: CityFoundingPreviewDto) -> Self {
        let coordinate = |hex: CoordinateDto| HexCoord::new(hex.col, hex.row);
        Self {
            selected_controlled_hexes: value
                .selected_controlled_hexes
                .into_iter()
                .map(coordinate)
                .collect(),
            toggle: value.toggle.map(coordinate),
        }
    }
}

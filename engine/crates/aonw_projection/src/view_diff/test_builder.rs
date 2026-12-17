use super::{
    Arc, GameOutcome, HexCoord, PlayerArtifactView, PlayerCityView, PlayerDiplomacyView,
    PlayerEconomyView, PlayerFieldImprovementView, PlayerFogView, PlayerId, PlayerResearchView,
    PlayerRoadView, PlayerTurnLifecycleView, PlayerUnitView, PlayerVictoryView, ProjectedView,
    TurnMode,
};

impl ProjectedView {
    pub(crate) fn with_activity_test_turn(mut self, turn: u32) -> Self {
        self.turn_number = turn;
        self
    }

    pub(crate) fn with_activity_test_recipient(mut self, recipient: PlayerId) -> Self {
        self.recipient_player_id = Arc::new(recipient);
        self
    }

    pub(crate) fn without_activity_test_units(mut self) -> Self {
        self.units = Arc::from([]);
        self
    }

    pub(crate) fn new(
        turn: PlayerTurnLifecycleView,
        outcome: GameOutcome,
        diplomacy: PlayerDiplomacyView,
        units: Vec<PlayerUnitView>,
        cities: Vec<PlayerCityView>,
        artifacts: Vec<PlayerArtifactView>,
        infrastructure: (Vec<PlayerFieldImprovementView>, Vec<PlayerRoadView>),
    ) -> Self {
        let (field_improvements, roads) = infrastructure;
        Self {
            recipient_player_id: Arc::new(PlayerId::new("test-player").expect("player id")),
            turn_number: 0,
            turn_mode: TurnMode::Sequential,
            participants: Arc::new([]),
            fog: Arc::new(PlayerFogView {
                enabled: false,
                discovered_hexes: Arc::from([]),
                visible_hexes: Arc::from([]),
                discovered_resources: Box::default(),
            }),
            economy: Arc::new(PlayerEconomyView::empty()),
            research: Arc::new(PlayerResearchView::default()),
            victory: Arc::new(PlayerVictoryView::default()),
            turn,
            outcome: Arc::new(outcome),
            diplomacy: Arc::new(diplomacy),
            units: units.into(),
            cities: cities.into(),
            artifacts: artifacts.into(),
            field_improvements: field_improvements.into(),
            roads: roads.into(),
            pending_action: None,
            city_founding_draft: None,
        }
    }

    pub(super) fn with_turn_mode(mut self, turn_mode: TurnMode) -> Self {
        self.turn_mode = turn_mode;
        self
    }

    pub(crate) fn with_fog(
        mut self,
        discovered_hexes: &[HexCoord],
        visible_hexes: &[HexCoord],
    ) -> Self {
        self.fog = Arc::new(PlayerFogView {
            enabled: true,
            discovered_hexes: Arc::from(discovered_hexes),
            visible_hexes: Arc::from(visible_hexes),
            discovered_resources: Box::default(),
        });
        self
    }

    pub(super) fn with_gold(mut self, gold: i64) -> Self {
        self.economy = Arc::new(PlayerEconomyView::empty().with_gold(gold));
        self
    }

    pub(super) fn with_science_per_turn(mut self, amount: i64) -> Self {
        self.research = Arc::new(PlayerResearchView::default().with_science_per_turn(amount));
        self
    }

    pub(super) fn with_live_score(mut self, amount: i64) -> Self {
        self.victory = Arc::new(PlayerVictoryView::default().with_live_score(amount));
        self
    }
}

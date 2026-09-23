use crate::ProjectedView;
use aonw_content::{GridLayout, MapDefinition, RulesetDefinition, TerrainType, TileDefinition};
use aonw_domain::{
    City, CityId, DiplomacyState, GameMode, GameState, HexCoord, MatchIdentity, MatchLifecycle,
    MatchRules, MovementUnits, Participant, PlayerCountry, PlayerId, PlayerKind, PlayerPair,
    PlayerTurnState, StateRevision, TurnLifecycle, Unit, UnitId, UnitKind, UnitOccupancyPolicy,
    WorkerJob,
};
use aonw_engine::{DomainTransition, EngineContext, GameEngine, PlayerCommand, TurnCommand};
use std::collections::BTreeMap;
use std::sync::Arc;

pub(crate) struct Fixture {
    pub map: MapDefinition,
    pub state: GameState,
    actor: PlayerId,
}

impl Fixture {
    pub(crate) fn new() -> Self {
        let map = MapDefinition::try_new(
            "activity",
            GridLayout::OddQFlatTop,
            4,
            3,
            (0..3)
                .flat_map(|row| {
                    (0..4).map(move |col| {
                        TileDefinition::try_new_for_simulation(
                            HexCoord::new(col, row),
                            vec![TerrainType::Plains],
                            Vec::new(),
                            0,
                        )
                        .expect("tile")
                    })
                })
                .collect(),
            Vec::new(),
        )
        .expect("map");
        let actor = player("test-player");
        let players = [actor.clone(), player("player-2"), player("player-3")];
        let identity = MatchIdentity::try_new(
            MatchRules::default(),
            players.iter().map(|id| {
                Participant::try_new(
                    id.clone(),
                    id.as_str(),
                    0xff00_0000,
                    PlayerCountry::Poland,
                    PlayerKind::Human,
                    None,
                )
                .expect("participant")
            }),
            GameMode::HotSeat,
        )
        .expect("identity");
        let lifecycle = TurnLifecycle::try_new(
            &identity,
            players
                .iter()
                .cloned()
                .map(|id| (id, PlayerTurnState::Active))
                .collect(),
            players.iter().cloned(),
            [],
            BTreeMap::new(),
            [],
            [],
            None,
        )
        .expect("lifecycle");
        let diplomacy = DiplomacyState::try_new(
            &identity,
            [PlayerPair::new(actor.clone(), players[1].clone()).expect("contact")],
            [],
            [],
            [],
            [],
            [],
        )
        .expect("diplomacy");
        let city = City::builder(
            CityId::new("city").expect("city id"),
            actor.clone(),
            "Recorded city",
            HexCoord::new(0, 1),
        )
        .with_controlled_hexes([HexCoord::new(1, 1)])
        .build()
        .expect("city");
        let state = GameState::builder(
            StateRevision::new(9),
            4,
            map.bounds(),
            UnitOccupancyPolicy::Exclusive,
            [worker("Recorded worker", "test-player")],
        )
        .with_cities([city])
        .with_diplomacy(diplomacy)
        .with_match_lifecycle(MatchLifecycle::new(identity, lifecycle))
        .try_build()
        .expect("state");
        Self { map, state, actor }
    }
    pub(crate) fn replace_entities(&mut self, units: Vec<Unit>, cities: Vec<City>) {
        self.state = GameState::builder(
            self.state.revision(),
            self.state.turn(),
            self.map.bounds(),
            UnitOccupancyPolicy::Exclusive,
            units,
        )
        .with_cities(cities)
        .with_diplomacy(self.state.diplomacy().clone())
        .with_match_lifecycle(self.state.match_lifecycle().clone())
        .try_build()
        .expect("updated fixture");
    }
    pub(crate) fn project(&self, state: &GameState, actor: &str) -> ProjectedView {
        ProjectedView::try_for_recipient(
            state,
            Arc::new(player(actor)),
            &self.map,
            RulesetDefinition::standard(),
        )
        .expect("projection")
    }
    pub(crate) fn context(&self, actor: &str) -> EngineContext<'_> {
        assert_eq!(actor, self.actor.as_str());
        EngineContext::canonical(&self.actor, &self.map, RulesetDefinition::standard())
    }
    pub(crate) fn complete_work(&self) -> DomainTransition {
        // Sequential work advances when the worker owner receives control.
        let predecessor = player("player-3");
        let transition = GameEngine::apply_player_owned(
            self.state.clone(),
            EngineContext::canonical(&predecessor, &self.map, RulesetDefinition::standard()),
            PlayerCommand::EndTurn(TurnCommand::new(9, &predecessor)),
        )
        .expect("end turn");
        assert!(transition.is_accepted(), "{:?}", transition.rejection());
        transition
    }
}

pub(crate) fn player(id: &str) -> PlayerId {
    PlayerId::new(id).expect("player")
}

pub(crate) fn worker(name: &str, owner: &str) -> Unit {
    Unit::builder(
        UnitId::new("worker").expect("unit id"),
        player(owner),
        UnitKind::Worker,
        name,
        HexCoord::new(1, 1),
        MovementUnits::new(10),
    )
    .with_worker_build_charges(1)
    .build()
    .expect("worker")
    .with_worker_job(Some(WorkerJob::RoadConstruction {
        target: HexCoord::new(1, 1),
        remaining_turns: 1,
        total_turns: 2,
    }))
}

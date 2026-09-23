use super::*;
use aonw_content::{GridLayout, MapDefinition, ResourceType, TerrainType, TileDefinition};
use aonw_domain::{
    City, CityId, DiplomacyState, DiplomaticRelation, EconomyState, FogOfWarState, GameMode,
    GameState, HexCoord, InitialResourceDistribution, MatchIdentity, MatchLifecycle, MatchRules,
    Participant, PlayerCountry, PlayerFogState, PlayerKind, PlayerPair, PlayerTurnState,
    StateRevision, TurnLifecycle,
};
use aonw_server_runtime::PreparedServerWorld;
use std::collections::BTreeMap;

pub(super) fn opened(f: &support::Fixture, actor: &str) -> LocalRuntime {
    let mut local = LocalRuntime::default();
    local
        .open(OpenSession::from_state(
            trade_map(),
            RulesetDefinition::standard().clone(),
            f.state.clone(),
            player(actor),
        ))
        .unwrap();
    local
}

pub(super) fn trade_fixture(war: bool) -> support::Fixture {
    let map = trade_map();
    let rules = RulesetDefinition::standard().clone();
    let ids = [player("player-1"), player("player-2"), player("player-3")];
    let identity = MatchIdentity::try_new(
        MatchRules::default(),
        ids.iter().map(|id| {
            Participant::try_new(
                id.clone(),
                id.as_str(),
                0xff00_0000,
                PlayerCountry::Poland,
                PlayerKind::Human,
                None,
            )
            .unwrap()
        }),
        GameMode::HotSeat,
    )
    .unwrap();
    let turn = TurnLifecycle::try_new(
        &identity,
        ids.iter()
            .map(|id| (id.clone(), PlayerTurnState::Active))
            .collect(),
        ids.clone(),
        [],
        BTreeMap::new(),
        [],
        [],
        None,
    )
    .unwrap();
    let pair = PlayerPair::new(ids[0].clone(), ids[1].clone()).unwrap();
    let other = PlayerPair::new(ids[1].clone(), ids[2].clone()).unwrap();
    let relation = DiplomaticRelation::try_new(
        pair.clone(),
        if war {
            DiplomaticRelationStatus::War
        } else {
            DiplomaticRelationStatus::Neutral
        },
        0,
        None,
        None,
        None,
    )
    .unwrap();
    let diplomacy =
        DiplomacyState::try_new(&identity, [pair, other], [relation], [], [], [], []).unwrap();
    let economy = EconomyState::try_new(
        &identity,
        map.bounds(),
        BTreeMap::from([
            (ids[0].clone(), 19),
            (ids[1].clone(), 999),
            (ids[2].clone(), 5),
        ]),
        BTreeMap::new(),
        BTreeMap::new(),
        BTreeMap::new(),
        InitialResourceDistribution::default(),
    )
    .unwrap();
    let cities = ids.iter().zip(0..3).map(|(id, col)| {
        City::new(
            CityId::new(format!("private-city-{col}")).unwrap(),
            id.clone(),
            HexCoord::new(col, 0),
            [],
        )
    });
    let fog = FogOfWarState::try_new(ids.iter().map(|id| PlayerFogState::new(id.clone(), [], [])))
        .unwrap();
    let state = GameState::builder(
        StateRevision::new(7),
        7,
        map.bounds(),
        rules.occupancy_policy(),
        [],
    )
    .with_match_lifecycle(MatchLifecycle::new(identity, turn))
    .with_cities(cities)
    .with_diplomacy(diplomacy)
    .with_economy(economy)
    .with_fog_of_war(fog)
    .try_build()
    .unwrap();
    support::Fixture {
        state,
        world: PreparedServerWorld::try_new(map, rules).unwrap(),
    }
}

fn trade_map() -> MapDefinition {
    MapDefinition::try_new(
        "trade-offer-parity",
        GridLayout::OddQFlatTop,
        3,
        1,
        (0..3)
            .map(|col| {
                TileDefinition::try_new_for_simulation(
                    HexCoord::new(col, 0),
                    vec![TerrainType::Plains],
                    vec![if col == 0 {
                        ResourceType::Iron
                    } else {
                        ResourceType::Marble
                    }],
                    0,
                )
                .unwrap()
            })
            .collect(),
        vec![],
    )
    .unwrap()
}

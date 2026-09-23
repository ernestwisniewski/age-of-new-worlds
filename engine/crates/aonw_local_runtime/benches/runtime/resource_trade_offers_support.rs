use super::{COLS, ROWS, client_request, report_with_setup, signature_bytes};
use aonw_content::{
    GridLayout, MapDefinition, ResourceType as MapResource, RulesetDefinition, TerrainType,
    TileDefinition,
};
use aonw_contracts::client::{ClientQueryDto, ClientRequestBodyDto};
use aonw_domain::{
    City, CityId, DiplomacyState, EconomyState, GameMode, GameState, HexCoord,
    InitialResourceDistribution, MatchIdentity, MatchLifecycle, MatchRules, Participant,
    PlayerCountry, PlayerId, PlayerKind, PlayerPair, PlayerTurnState, StateRevision, TurnLifecycle,
    Unit, UnitId, UnitKind,
};
use aonw_local_runtime::{ClientProtocol, LocalRuntime, OpenSession};
use std::collections::BTreeMap;

pub(super) fn benchmark(unit_count: usize) {
    for cached in [false, true] {
        let mut base = opened(unit_count);
        let request = client_request(ClientRequestBodyDto::Query {
            query: ClientQueryDto::ResourceTradeOffers {
                expected_revision: 0,
                counterpart_player_id: "player-2".into(),
            },
        });
        let response = ClientProtocol::dispatch_json(&mut base, &request);
        let value: serde_json::Value = serde_json::from_str(&response).unwrap();
        let result = &value["outcome"]["response"]["result"];
        assert_eq!(result["type"], "resourceTradeOffers");
        assert_eq!(result["purchases"], serde_json::json!(["marble"]));
        assert_eq!(
            result["exchanges"],
            serde_json::json!([
                {"offeredResource":"iron", "requestedResource":"marble"}
            ])
        );
        if !cached {
            base = opened(unit_count);
        }
        let suffix = if cached { "_cached" } else { "" };
        report_with_setup(
            &format!("client_json_resource_trade_offers{suffix}"),
            unit_count,
            || base.clone(),
            |mut runtime| {
                let response = ClientProtocol::dispatch_json(&mut runtime, &request);
                (signature_bytes(&response), response.len())
            },
        );
    }
}

fn opened(unit_count: usize) -> LocalRuntime {
    let map = trade_map();
    let rules = RulesetDefinition::standard().clone();
    let ids = [
        PlayerId::new("player-1").unwrap(),
        PlayerId::new("player-2").unwrap(),
    ];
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
    let diplomacy = DiplomacyState::try_new(&identity, [pair], [], [], [], [], []).unwrap();
    let economy = EconomyState::try_new(
        &identity,
        map.bounds(),
        BTreeMap::from([(ids[0].clone(), 19)]),
        BTreeMap::new(),
        BTreeMap::new(),
        BTreeMap::new(),
        InitialResourceDistribution::default(),
    )
    .unwrap();
    let cities = [
        City::new(
            CityId::new("own").unwrap(),
            ids[0].clone(),
            HexCoord::new(0, 0),
            [],
        ),
        City::new(
            CityId::new("foreign").unwrap(),
            ids[1].clone(),
            HexCoord::new(2, 0),
            [],
        ),
    ];
    let definition = rules.unit(UnitKind::Commander).unwrap();
    let units = coordinates()
        .filter(|point| *point != HexCoord::new(2, 0))
        .take(unit_count)
        .enumerate()
        .map(|(index, point)| {
            Unit::builder(
                UnitId::new(format!("unit-{index}")).unwrap(),
                ids[0].clone(),
                UnitKind::Commander,
                "Commander",
                point,
                definition.maximum_movement(false),
            )
            .build()
            .unwrap()
        });
    let state = GameState::builder(
        StateRevision::INITIAL,
        1,
        map.bounds(),
        rules.occupancy_policy(),
        units,
    )
    .with_match_lifecycle(MatchLifecycle::new(identity, turn))
    .with_cities(cities)
    .with_diplomacy(diplomacy)
    .with_economy(economy)
    .try_build()
    .unwrap();
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(map, rules, state, ids[0].clone()))
        .unwrap();
    runtime
}

fn coordinates() -> impl Iterator<Item = HexCoord> {
    (0..i32::from(ROWS))
        .flat_map(|row| (0..i32::from(COLS)).map(move |col| HexCoord::new(col, row)))
}
fn trade_map() -> MapDefinition {
    MapDefinition::try_new(
        "trade-offer-performance",
        GridLayout::OddQFlatTop,
        COLS,
        ROWS,
        coordinates()
            .map(|point| {
                TileDefinition::try_new_for_simulation(
                    point,
                    vec![TerrainType::Plains],
                    match (point.col(), point.row()) {
                        (0, 0) => vec![MapResource::Iron],
                        (2, 0) => vec![MapResource::Marble],
                        _ => vec![],
                    },
                    0,
                )
                .unwrap()
            })
            .collect(),
        vec![],
    )
    .unwrap()
}

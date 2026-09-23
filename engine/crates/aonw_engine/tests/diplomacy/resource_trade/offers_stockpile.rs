use std::collections::BTreeMap;

use super::fixture::{Fixture, apply_exchange, apply_trade, fixture_on_map};
use super::offers::{inspect, resource_map};
use aonw_content::ResourceType as MapResource;
use aonw_domain::{
    CityId, EconomyState, FieldImprovement, FieldImprovementKind, FogOfWarState, GameState,
    HexCoord, InfrastructureState, KnowledgeState, PlayerFogState, PlayerResearchState,
    ResearchState, ResourceTradeAgreement, ResourceType, StrategicResourceStockpile, TechnologyId,
    TransportNetwork, UnitOccupancyPolicy,
};

#[test]
fn stockpiled_offers_require_revealed_extraction_not_a_private_stock_balance() {
    for (revealed, extraction, stock, expected) in [
        (false, true, 999, false),
        (true, false, 999, false),
        (true, true, 0, true),
        (true, true, 999, true),
    ] {
        let f = oil_fixture(revealed, extraction, stock, 0);
        let offers = inspect(&f, &f.state).unwrap();
        assert_eq!(!offers.purchases.is_empty(), expected);
        if expected {
            assert_eq!(&*offers.purchases, &[ResourceType::Oil]);
            assert_eq!(offers.exchanges.len(), 1);
            assert!(
                apply_trade(f.state.clone(), &f, 11, ResourceType::Oil, 3, 5, None).is_accepted()
            );
            assert!(
                apply_exchange(
                    f.state.clone(),
                    &f,
                    11,
                    ResourceType::Iron,
                    ResourceType::Oil,
                    5,
                    None
                )
                .is_accepted()
            );
        } else {
            assert!(offers.exchanges.is_empty());
        }
    }
    let empty = oil_fixture(true, true, 0, 0);
    let rich = oil_fixture(true, true, 999, 0);
    assert_eq!(inspect(&empty, &empty.state), inspect(&rich, &rich.state));
}

#[test]
fn committed_stockpiled_output_cannot_be_sold_twice() {
    let f = oil_fixture(true, true, 999, 1);
    let offers = inspect(&f, &f.state).unwrap();
    assert!(offers.purchases.is_empty());
    assert!(offers.exchanges.is_empty());
    assert!(!apply_trade(f.state.clone(), &f, 11, ResourceType::Oil, 3, 5, None).is_accepted());
}

fn oil_fixture(revealed: bool, extraction: bool, stock: i64, committed: u32) -> Fixture {
    let mut f = fixture_on_map(resource_map(MapResource::Oil), None, 20, true, []);
    let research = ResearchState::try_new([(
        f.p2.clone(),
        PlayerResearchState::try_new(revealed.then_some(TechnologyId::Combustion), None, [], 0)
            .unwrap(),
    )])
    .unwrap();
    let infrastructure = InfrastructureState::try_new(
        extraction.then(|| {
            FieldImprovement::new(
                HexCoord::new(4, 0),
                FieldImprovementKind::OilWell,
                Some(CityId::new("city-2").unwrap()),
            )
        }),
        TransportNetwork::default(),
    )
    .unwrap();
    let economy = EconomyState::try_new(
        f.state.match_lifecycle().identity(),
        f.map.bounds(),
        BTreeMap::from([(f.p1.clone(), 20), (f.p2.clone(), stock)]),
        BTreeMap::new(),
        BTreeMap::new(),
        BTreeMap::from([(
            f.p2.clone(),
            StrategicResourceStockpile::try_new(
                (stock > 0)
                    .then_some((ResourceType::Oil, stock))
                    .into_iter()
                    .collect(),
            )
            .unwrap(),
        )]),
        aonw_domain::InitialResourceDistribution::default(),
    )
    .unwrap();
    let agreement = (committed > 0).then(|| {
        ResourceTradeAgreement::try_new(
            "committed".into(),
            f.p2.clone(),
            f.p1.clone(),
            ResourceType::Oil,
            0,
            5,
            committed,
            None,
        )
        .unwrap()
    });
    let diplomacy = f
        .state
        .diplomacy()
        .try_with_resource_trades(f.state.match_lifecycle().identity(), agreement)
        .unwrap();
    f.state = GameState::builder(
        f.state.revision(),
        f.state.turn(),
        f.map.bounds(),
        UnitOccupancyPolicy::Exclusive,
        [],
    )
    .with_cities(f.state.cities().iter().cloned())
    .with_match_lifecycle(f.state.match_lifecycle().clone())
    .with_knowledge(KnowledgeState::default().with_research(research))
    .with_infrastructure(infrastructure)
    .with_economy(economy)
    .with_diplomacy(diplomacy)
    .with_fog_of_war(
        FogOfWarState::try_new([
            PlayerFogState::new(f.p1.clone(), [], []),
            PlayerFogState::new(f.p2.clone(), [], []),
        ])
        .unwrap(),
    )
    .try_build()
    .unwrap();
    f
}

use super::fixture::{Fixture, apply_exchange, apply_trade, context, fixture, fixture_on_map};
use aonw_content::{
    GridLayout, MapDefinition, ResourceType as MapResource, TerrainType, TileDefinition,
};
use aonw_domain::{
    DiplomaticRelationStatus, GameState, HexCoord, PlayerId, ResourceTradeAgreement, ResourceType,
};
use aonw_engine::{
    EngineContext, GameEngine, ResourceExchangeOffer, ResourceTradeOffers,
    ResourceTradeOffersError, ResourceTradeOffersQuery,
};

#[test]
fn offers_share_command_validation_and_never_change_canonical_state() {
    let f = distinct_fixture(19, []);
    let before = f.state.clone();
    let offers = inspect(&f, &f.state).unwrap();
    assert_eq!(offers.revision, 11);
    assert_eq!(offers.counterpart_player_id, f.p2);
    assert!(!offers.blocked_by_war);
    assert_eq!(offers.maximum_gold_per_turn, Some(19));
    assert_eq!(&*offers.purchases, &[ResourceType::Marble]);
    assert_eq!(
        &*offers.exchanges,
        &[ResourceExchangeOffer {
            offered_resource: ResourceType::Iron,
            requested_resource: ResourceType::Marble,
        }]
    );
    for resource in offers.purchases {
        for price in [0, offers.maximum_gold_per_turn.unwrap()] {
            assert!(apply_trade(f.state.clone(), &f, 11, resource, price, 5, None).is_accepted());
        }
    }
    for exchange in offers.exchanges {
        assert!(
            apply_exchange(
                f.state.clone(),
                &f,
                11,
                exchange.offered_resource,
                exchange.requested_resource,
                5,
                None
            )
            .is_accepted()
        );
    }
    assert_eq!(f.state, before);
}

#[test]
fn empty_treasury_allows_only_free_purchases_and_keeps_reciprocal_exchanges() {
    let f = distinct_fixture(0, []);
    let result = inspect(&f, &f.state).unwrap();
    assert_eq!(result.maximum_gold_per_turn, Some(0));
    assert_eq!(&*result.purchases, &[ResourceType::Marble]);
    assert_eq!(result.exchanges.len(), 1);
    assert!(apply_trade(f.state.clone(), &f, 11, ResourceType::Marble, 0, 5, None).is_accepted());
    assert!(!apply_trade(f.state.clone(), &f, 11, ResourceType::Marble, 1, 5, None).is_accepted());
}

#[test]
fn existing_imports_and_reciprocal_legs_remove_only_matching_choices() {
    let f = distinct_fixture(20, []);
    let purchased = apply_trade(f.state.clone(), &f, 11, ResourceType::Marble, 1, 5, None);
    let after = inspect(&f, purchased.state()).unwrap();
    assert!(after.purchases.is_empty());
    assert!(after.exchanges.is_empty());
    let trade = ResourceTradeAgreement::try_new(
        "outgoing".into(),
        f.p1.clone(),
        f.p2.clone(),
        ResourceType::Iron,
        1,
        5,
        1,
        None,
    )
    .unwrap();
    let committed = distinct_fixture(20, [trade]);
    let after = inspect(&committed, &committed.state).unwrap();
    assert_eq!(&*after.purchases, &[ResourceType::Marble]);
    assert!(after.exchanges.is_empty());
}

#[test]
fn own_presence_is_not_recommended_as_an_import_and_unknown_contacts_are_rejected() {
    let shared = fixture(None, 20, true, []);
    let result = inspect(&shared, &shared.state).unwrap();
    assert!(result.purchases.is_empty());
    assert!(result.exchanges.is_empty());
    let hidden = fixture(None, 20, false, []);
    assert_eq!(
        inspect(&hidden, &hidden.state),
        Err(ResourceTradeOffersError::ContactUnavailable)
    );
    for target in [&shared.p1, &PlayerId::new("unknown").unwrap()] {
        assert_eq!(
            GameEngine::resource_trade_offers(
                &shared.state,
                context(&shared),
                ResourceTradeOffersQuery::new(11, target)
            ),
            Err(ResourceTradeOffersError::ContactUnavailable)
        );
    }
    let outsider = PlayerId::new("outsider").unwrap();
    assert_eq!(
        GameEngine::resource_trade_offers(
            &shared.state,
            EngineContext::canonical(
                &outsider,
                &shared.map,
                aonw_content::RulesetDefinition::standard()
            ),
            ResourceTradeOffersQuery::new(11, &shared.p2)
        ),
        Err(ResourceTradeOffersError::PlayerNotInMatch)
    );
    assert_eq!(
        GameEngine::resource_trade_offers(
            &shared.state,
            context(&shared),
            ResourceTradeOffersQuery::new(10, &shared.p2)
        ),
        Err(ResourceTradeOffersError::StaleRevision)
    );
}

#[test]
fn war_returns_an_explicit_empty_offer_set_without_foreign_economic_inspection() {
    let f = fixture(Some(DiplomaticRelationStatus::War), 20, true, []);
    let result = inspect(&f, &f.state).unwrap();
    assert!(result.blocked_by_war);
    assert_eq!(result.maximum_gold_per_turn, None);
    assert!(result.purchases.is_empty());
    assert!(result.exchanges.is_empty());
}

pub(super) fn inspect(
    f: &Fixture,
    state: &GameState,
) -> Result<ResourceTradeOffers, ResourceTradeOffersError> {
    GameEngine::resource_trade_offers(
        state,
        context(f),
        ResourceTradeOffersQuery::new(state.revision().get(), &f.p2),
    )
}

fn distinct_fixture(
    gold: i64,
    agreements: impl IntoIterator<Item = ResourceTradeAgreement>,
) -> Fixture {
    fixture_on_map(
        resource_map(MapResource::Marble),
        None,
        gold,
        true,
        agreements,
    )
}

pub(super) fn resource_map(target_resource: MapResource) -> MapDefinition {
    MapDefinition::try_new(
        "offer-resources",
        GridLayout::OddQFlatTop,
        6,
        1,
        (0..6)
            .map(|col| {
                TileDefinition::try_new_for_simulation(
                    HexCoord::new(col, 0),
                    vec![TerrainType::Plains],
                    match col {
                        1 => vec![MapResource::Iron],
                        4 => vec![target_resource],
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

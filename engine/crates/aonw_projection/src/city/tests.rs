use aonw_domain::{
    City, CityId, FogOfWarState, GameOutcome, GameState, HexCoord, HexGridBounds, PlayerFogState,
    PlayerId, StateRevision, UnitOccupancyPolicy,
};

use super::visible_cities;
use crate::{PlayerDiplomacyView, PlayerTurnLifecycleView, ProjectedView, diff_view};

fn view(discover_older: bool, chronology: bool) -> ProjectedView {
    let actor = PlayerId::new("visitor").expect("actor");
    let rival = PlayerId::new("rival").expect("rival");
    let city = |id: &str, col, owner: PlayerId| {
        City::builder(
            CityId::new(id).expect("id"),
            owner,
            "City",
            HexCoord::new(col, 0),
        )
        .with_founding_owner(Some(rival.clone()))
        .build()
        .expect("city")
    };
    let cities = [
        city("z", 0, rival.clone()),
        city("hidden", 1, rival.clone()),
        city("a", 2, actor.clone()),
    ];
    let order = chronology.then(|| cities.iter().map(|city| city.id().clone()).collect());
    let fog = FogOfWarState::try_new([
        PlayerFogState::new(
            actor.clone(),
            discover_older.then_some(HexCoord::new(0, 0)),
            [],
        ),
        PlayerFogState::new(rival, [], []),
    ])
    .expect("fog");
    let state = GameState::builder(
        StateRevision::INITIAL,
        0,
        HexGridBounds::new(3, 1).expect("bounds"),
        UnitOccupancyPolicy::Exclusive,
        [],
    )
    .with_cities(cities)
    .with_city_founding_order(order)
    .with_fog_of_war(fog)
    .try_build()
    .expect("state");
    ProjectedView::new(
        PlayerTurnLifecycleView::default(),
        GameOutcome::ongoing(),
        PlayerDiplomacyView::default(),
        Vec::new(),
        visible_cities(
            &state,
            &actor,
            &aonw_engine::road_network::RoadNetwork::default(),
        ),
        Vec::new(),
        (Vec::new(), Vec::new()),
    )
}

#[test]
fn discovery_renumbers_known_cities_without_exposing_hidden_ones() {
    let before = view(false, true);
    let after = view(true, true);
    assert_eq!(before.cities().len(), 1);
    let captured = &before.cities()[0];
    assert_eq!(captured.owner_player_id().as_str(), "visitor");
    let (founder, index) = captured.origin().expect("origin");
    assert_eq!(founder.expect("founder").as_str(), "rival");
    assert_eq!(index, 0);
    let change = diff_view(1, 2, &before, &after);
    assert_eq!(change.upserted_cities.len(), 2);
    let [later, first] = &*change.upserted_cities else {
        unreachable!()
    };
    assert_eq!(
        (later.id().as_str(), later.origin().expect("origin").1),
        ("a", 1)
    );
    assert_eq!(
        (first.id().as_str(), first.origin().expect("origin").1),
        ("z", 0)
    );
    assert!(first.owned_details().is_none());
    let lost = diff_view(2, 3, &after, &before);
    assert_eq!(lost.removed_city_ids[0].as_str(), "z");
    assert_eq!(&*lost.upserted_cities, before.cities());
}

#[test]
fn historical_projections_do_not_invent_an_order_from_identifiers() {
    assert!(
        view(true, false)
            .cities()
            .iter()
            .all(|city| city.origin().is_none())
    );
}

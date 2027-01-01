//! Road network disclosure and incremental projection across a pillage.

use std::{collections::BTreeMap, sync::Arc};

use aonw_content::{GridLayout, MapDefinition, RulesetDefinition, TerrainType, TileDefinition};
use aonw_contract_mapping::{encode_player_view_patch, encode_player_view_snapshot};
use aonw_contracts::{
    TransportConditionDto,
    client::{RoadConnectionDto, RoadNetworkStatusDto, RoadViewDto},
};
use aonw_domain::{
    City, CityId, GameMode, GameState, HexCoord, MatchIdentity, MatchLifecycle, MatchRules,
    Participant, PlayerCountry, PlayerId, PlayerKind, PlayerTurnState, StateRevision,
    TransportCondition, TransportNetwork, TransportSegment, TurnLifecycle, UnitOccupancyPolicy,
};
use aonw_engine::GameEngine;
use aonw_projection::{ProjectedView, SessionStamp, diff_view};

fn road_map() -> MapDefinition {
    let tiles = (0..5)
        .map(|col| {
            TileDefinition::try_new_for_simulation(
                HexCoord::new(col, 0),
                vec![TerrainType::Plains],
                vec![],
                0,
            )
            .expect("tile")
        })
        .collect();
    MapDefinition::try_new("roads", GridLayout::OddQFlatTop, 5, 1, tiles, vec![]).expect("map")
}

fn world(
    map: &MapDefinition,
    owner: &PlayerId,
    visitor: &PlayerId,
    revision: u64,
    middle: TransportCondition,
) -> GameState {
    let players = [owner.clone(), visitor.clone()];
    let participants = players.iter().map(|id| {
        Participant::try_new(
            id.clone(),
            id.as_str(),
            0xff00_0000,
            PlayerCountry::Poland,
            PlayerKind::Human,
            None,
        )
        .expect("participant")
    });
    let identity =
        MatchIdentity::try_new(MatchRules::default(), participants, GameMode::Multiplayer)
            .expect("identity");
    let turn = TurnLifecycle::try_new(
        &identity,
        BTreeMap::from(players.clone().map(|p| (p, PlayerTurnState::Active))),
        players,
        [],
        BTreeMap::new(),
        [],
        [],
        None,
    )
    .expect("turn");
    let cities = [("west", 0), ("east", 4)].map(|(id, col)| {
        City::builder(
            CityId::new(id).expect("city id"),
            owner.clone(),
            id,
            HexCoord::new(col, 0),
        )
        .build()
        .expect("city")
    });
    let roads = (1..=3).map(|col| {
        let condition = if col == 2 {
            middle
        } else {
            TransportCondition::Operational
        };
        TransportSegment::road(HexCoord::new(col, 0), condition, owner.clone(), None)
    });
    GameState::builder(
        StateRevision::new(revision),
        1,
        map.bounds(),
        UnitOccupancyPolicy::Exclusive,
        [],
    )
    .with_match_lifecycle(MatchLifecycle::new(identity, turn))
    .with_cities(cities)
    .with_transport_network(TransportNetwork::try_new(roads).expect("roads"))
    .try_build()
    .expect("state")
}

#[test]
fn pillaging_middle_road_updates_untouched_segments_and_both_cities_for_owner_only() {
    let map = road_map();
    let ruleset = RulesetDefinition::standard();
    let owner = PlayerId::new("owner").expect("owner");
    let visitor = PlayerId::new("visitor").expect("visitor");
    let intact = world(&map, &owner, &visitor, 1, TransportCondition::Operational);
    let broken = world(&map, &owner, &visitor, 2, TransportCondition::Pillaged);
    let stamp = SessionStamp {
        revision: intact.revision(),
        state_digest: GameEngine::state_digest(&intact),
        map_hash: map.content_hash().expect("map hash"),
        ruleset_hash: ruleset.content_hash().expect("ruleset hash"),
    };
    let views = |actor: PlayerId| {
        let project = |state| {
            ProjectedView::try_for_recipient(state, Arc::new(actor.clone()), &map, ruleset)
                .expect("projection")
        };
        let before = project(&intact);
        let after = project(&broken);
        (
            encode_player_view_snapshot(&before.snapshot(stamp)),
            encode_player_view_patch(&diff_view(1, 2, &before, &after)),
        )
    };

    let (own, changes) = views(owner);
    assert_eq!(own.cities.len(), 2);
    for city in own.cities {
        assert_eq!(
            city.owned_details.expect("owned city").road_connection,
            Some(RoadConnectionDto { gold: 1, supply: 1 })
        );
    }
    assert_eq!(own.roads.len(), 3);
    assert!(
        own.roads
            .iter()
            .all(|road| road.network == Some(RoadNetworkStatusDto::Connected))
    );
    assert_eq!(changes.upserted_cities.len(), 2);
    for city in changes.upserted_cities {
        assert_eq!(
            city.owned_details.expect("owned city").road_connection,
            None
        );
    }
    assert_eq!(changes.upserted_roads.len(), 3);
    let [west, middle, east] = changes.upserted_roads.as_slice() else {
        unreachable!()
    };
    assert_eq!(
        [
            west.coordinate.col,
            middle.coordinate.col,
            east.coordinate.col
        ],
        [1, 2, 3]
    );
    for road in [west, east] {
        assert!(!road.owned_damage);
        assert_eq!(road.condition, TransportConditionDto::Operational);
        assert_eq!(road.network, Some(RoadNetworkStatusDto::Isolated));
    }
    assert_eq!(middle.condition, TransportConditionDto::Pillaged);
    assert_eq!(middle.network, None);
    assert!(middle.owned_damage);

    let (other, public_changes) = views(visitor);
    assert_eq!(other.cities.len(), 2);
    assert!(other.cities.iter().all(|city| city.owned_details.is_none()));
    assert_eq!(other.roads.len(), 3);
    assert!(other.roads.iter().all(|road| road.network.is_none()));
    assert!(public_changes.upserted_cities.is_empty());
    assert_eq!(
        public_changes.upserted_roads,
        [RoadViewDto {
            owned_damage: false,
            ..*middle
        }]
    );
}

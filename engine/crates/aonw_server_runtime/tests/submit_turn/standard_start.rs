use std::fs;
use std::path::Path;

use aonw_content::{MapDocument, RulesetDefinition};
use aonw_contract_mapping::{
    decode_game_state, decode_resource, encode_game_state, encode_player_view_patch,
};
use aonw_contracts::server::{
    CreateServerMatchRequestDto, SERVER_HOST_API_VERSION, ServerCreatedMatchDto,
};
use aonw_contracts::{
    CoordinateDto, GameModeDto, InitialResourcePlacementDto, ResourceTypeDto, TechnologyIdDto,
};
use aonw_domain::{PlayerResearchState, UnitKind};
use aonw_engine::TechnologyUnlockQuery;
use aonw_projection::{ProjectedView, diff_view};
use aonw_server_runtime::{PreparedServerWorld, create_server_match_dto};

use super::support::{fixture, map, match_identity, player};

#[test]
fn two_online_players_receive_only_their_own_orders_on_each_packaged_map() {
    let assets = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../../clients/aonw_flutter/assets");
    for (map_id, scenario) in [
        ("aonw2_starter", "aonw2_local_duel"),
        ("dravonia", "dravonia_local"),
        ("myranth", "myranth_local"),
        ("terenos", "terenos_local"),
        ("verdantia", "verdantia_local"),
    ] {
        let map = fs::read(assets.join(format!("maps/{map_id}/map.json"))).expect("map");
        let document = MapDocument::from_json(&map).expect("packaged map");
        let world = PreparedServerWorld::try_new(
            document.map().clone(),
            RulesetDefinition::standard().clone(),
        )
        .expect("server world");
        let request = CreateServerMatchRequestDto {
            api_version: SERVER_HOST_API_VERSION,
            map_hash: world.map_hash().to_string(),
            ruleset_hash: world.ruleset_hash().to_string(),
            scenario_document: fs::read_to_string(
                assets.join(format!("scenarios/{scenario}.json")),
            )
            .expect("packaged scenario"),
            match_identity: match_identity(GameModeDto::Multiplayer),
            fog_enabled: true,
        };
        let open = create_server_match_dto(
            &world,
            CreateServerMatchRequestDto {
                fog_enabled: false,
                ..request.clone()
            },
        )
        .expect("online start without fog");
        verify_resource_discovery(&open, false);
        let result = create_server_match_dto(&world, request).expect("online start");
        verify_resource_discovery(&result, true);
        let state = decode_game_state(result.state).expect("canonical state");
        assert_eq!(state.units().len(), 4);
        assert_eq!(state.artifacts().len(), 8);
        assert_eq!(
            state
                .economy()
                .initial_resource_distribution()
                .placements()
                .len(),
            6
        );
        assert_eq!(result.projection.recipients.len(), 2);
        for recipient in result.projection.recipients {
            let player = recipient.recipient_player_id;
            for kind in [UnitKind::Warrior, UnitKind::Settler] {
                assert!(state.units().iter().any(|unit| {
                    unit.owner_player_id().as_str() == player && unit.kind() == kind
                }));
            }
            let mut controlled = 0;
            for unit in &recipient.snapshot.units {
                if unit.owner_player_id == player {
                    assert!(unit.owned_details.is_some());
                    controlled += 1;
                } else {
                    assert!(unit.owned_details.is_none());
                }
            }
            assert_eq!(controlled, 2, "{map_id} {player}");
        }
    }
}

fn verify_resource_discovery(result: &ServerCreatedMatchDto, fog_enabled: bool) {
    let starting_research = PlayerResearchState::default();
    let technology = TechnologyUnlockQuery::new(RulesetDefinition::standard(), &starting_research);
    let placements = &result
        .state
        .economy
        .initial_resource_distribution
        .placements;
    assert_eq!(placements.len(), 6);
    assert_eq!(result.projection.recipients.len(), 2);
    for recipient in &result.projection.recipients {
        let fog = &recipient.snapshot.fog;
        assert_eq!(fog.enabled, fog_enabled);
        let expected = placements
            .iter()
            .copied()
            .filter(|deposit| technology.is_resource_revealed(decode_resource(deposit.resource)))
            .filter(|deposit| {
                !fog_enabled
                    || fog
                        .discovered_hexes
                        .iter()
                        .any(|hex| (hex.col, hex.row) == (deposit.col, deposit.row))
            })
            .collect::<Vec<_>>();
        assert_eq!(fog.discovered_resources, expected);
        assert!(
            expected
                .iter()
                .all(|deposit| deposit.resource != ResourceTypeDto::Oil)
        );
    }
}

#[test]
fn research_reveals_discovered_oil_only_to_the_player_who_unlocks_it() {
    let mut state = encode_game_state(&fixture([]).state);
    let oil = InitialResourcePlacementDto {
        col: 1,
        row: 0,
        resource: ResourceTypeDto::Oil,
    };
    state
        .economy
        .initial_resource_distribution
        .placements
        .push(oil);
    // Player one explored this tile earlier, while player two still sees it.
    state
        .fog_of_war
        .iter_mut()
        .find(|fog| fog.player_id == "player-1")
        .expect("player one")
        .discovered_hexes
        .push(CoordinateDto { col: 1, row: 0 });
    let before = decode_game_state(state.clone()).expect("before combustion");
    state.revision += 1;
    state
        .research
        .players
        .get_mut("player-1")
        .expect("player one")
        .unlocked_technology_ids
        .push(TechnologyIdDto::Combustion);
    let after = decode_game_state(state).expect("after combustion");
    let map = map(2);
    for id in ["player-1", "player-2"] {
        let project = |state| {
            ProjectedView::try_for_recipient(
                state,
                player(id).into(),
                &map,
                RulesetDefinition::standard(),
            )
            .expect("projection")
        };
        let previous = project(&before);
        let current = project(&after);
        assert!(previous.fog().discovered_resources().is_empty());
        let patch = encode_player_view_patch(&diff_view(7, 8, &previous, &current));
        if id == "player-1" {
            assert_eq!(
                patch.fog.expect("deposit changed").discovered_resources,
                [oil]
            );
        } else {
            assert!(patch.fog.is_none());
            assert!(current.fog().discovered_resources().is_empty());
        }
    }
}

//! Local/server parity and privacy contract for authenticated player queries.

#[path = "player_query/unit_action_options.rs"]
mod unit_action_options;

#[path = "player_query/active_unit_orders.rs"]
mod active_unit_orders;

#[path = "player_query/activity.rs"]
mod activity;
#[path = "player_query/city_economy.rs"]
mod city_economy;
#[path = "player_query/city_founding.rs"]
mod city_founding;
#[path = "player_query/diplomacy_history.rs"]
mod diplomacy_history;
#[path = "player_query/resource_trade_offers.rs"]
mod resource_trade_offers;

use aonw_content::RulesetDefinition;
use aonw_contract_mapping::encode_game_state;
use aonw_contracts::CoordinateDto;
use aonw_contracts::client::{
    CLIENT_API_VERSION, ClientOutcomeDto, ClientQueryDto, ClientRequestBodyDto, ClientRequestDto,
    ClientResponseBodyDto,
};
use aonw_contracts::server::{
    PlayerQueryServerRequestDto, SERVER_HOST_API_VERSION, ServerPlayerQueryOutcomeDto,
};
use aonw_local_runtime::{ClientProtocol, LocalRuntime, OpenSession};
use aonw_server_runtime::{ServerBoundaryError, ServerHostError, query_player_dto};

#[test]
fn strict_server_queries_match_the_local_client_protocol() {
    let fixture = fixture([]);
    let actor = player("player-1");
    let queries = [
        ClientQueryDto::CityPlanning {
            expected_revision: 7,
        },
        ClientQueryDto::CityPlanning {
            expected_revision: 6,
        },
        ClientQueryDto::PendingTurnActions {
            expected_revision: 7,
        },
        ClientQueryDto::PendingTurnActions {
            expected_revision: 6,
        },
        ClientQueryDto::HexInspection {
            expected_revision: 7,
            coordinate: CoordinateDto { col: 0, row: 0 },
        },
        ClientQueryDto::HexInspection {
            expected_revision: 7,
            coordinate: CoordinateDto { col: 1, row: 0 },
        },
        ClientQueryDto::HexInspection {
            expected_revision: 6,
            coordinate: CoordinateDto { col: 0, row: 0 },
        },
        ClientQueryDto::HexInspection {
            expected_revision: 7,
            coordinate: CoordinateDto { col: 99, row: 0 },
        },
        ClientQueryDto::ResearchOptions {
            expected_revision: 7,
        },
        ClientQueryDto::CityFoundingOptions {
            expected_revision: 7,
            founder_unit_id: "unit-1".to_owned(),
            draft: None,
        },
        ClientQueryDto::CityWorkedHexOptions {
            expected_revision: 7,
            city_id: "city-1".to_owned(),
        },
        ClientQueryDto::CityExpansionOptions {
            expected_revision: 7,
            city_id: "city-1".to_owned(),
        },
        ClientQueryDto::CityYield {
            expected_revision: 7,
            city_id: "city-1".to_owned(),
        },
        ClientQueryDto::StrategicResourceProjection {
            expected_revision: 7,
        },
        ClientQueryDto::ProductionOptions {
            expected_revision: 7,
            city_id: "city-1".to_owned(),
        },
        ClientQueryDto::WorkerOptions {
            expected_revision: 7,
            unit_id: "unit-1".to_owned(),
        },
        ClientQueryDto::CombatPreview {
            expected_revision: 7,
            attacker_unit_id: "unit-1".to_owned(),
            defender: CoordinateDto { col: 1, row: 0 },
        },
        ClientQueryDto::Reachable {
            expected_revision: 7,
            unit_id: "unit-1".to_owned(),
        },
        ClientQueryDto::RoutePlan {
            expected_revision: 7,
            unit_id: "unit-1".to_owned(),
            target: CoordinateDto { col: 1, row: 0 },
        },
        ClientQueryDto::UnitLogisticsOptions {
            expected_revision: 7,
            unit_id: "unit-1".to_owned(),
        },
    ];

    let mut local = LocalRuntime::default();
    local
        .open(OpenSession::from_state(
            map(2),
            RulesetDefinition::standard().clone(),
            fixture.state.clone(),
            actor,
        ))
        .expect("local runtime");

    for query in queries {
        let local_outcome = local_query(&mut local, query.clone());
        let server_outcome =
            query_player_dto(fixture.world.clone(), request(&fixture, "player-1", query))
                .expect("server boundary");
        let document = serde_json::to_string(&server_outcome).expect("server response JSON");
        let decoded: ServerPlayerQueryOutcomeDto =
            serde_json::from_str(&document).expect("strict server response");
        assert_eq!(decoded, local_outcome);
    }
}

#[test]
fn invalid_query_identity_is_a_client_failure_without_state_mutation() {
    let fixture = fixture([]);
    let outcome = query_player_dto(
        fixture.world.clone(),
        request(
            &fixture,
            "player-1",
            ClientQueryDto::Reachable {
                expected_revision: 7,
                unit_id: "   ".to_owned(),
            },
        ),
    )
    .expect("contained query failure");

    let ServerPlayerQueryOutcomeDto::Failure { error } = outcome else {
        panic!("invalid query must fail")
    };
    assert_eq!(error.code, "invalid_unit_id");
}

#[test]
fn unauthenticated_participant_fails_at_the_host_boundary() {
    let fixture = fixture([]);
    let result = query_player_dto(
        fixture.world.clone(),
        request(
            &fixture,
            "foreign-player",
            ClientQueryDto::ResearchOptions {
                expected_revision: 7,
            },
        ),
    );

    assert_eq!(
        result,
        Err(ServerBoundaryError::Host(
            ServerHostError::UnknownAuthenticatedActor(player("foreign-player"))
        ))
    );
}

#[path = "player_query/production.rs"]
mod production;

fn request(
    fixture: &support::Fixture,
    actor: &str,
    query: ClientQueryDto,
) -> PlayerQueryServerRequestDto {
    PlayerQueryServerRequestDto {
        activity_history: None,
        api_version: SERVER_HOST_API_VERSION,
        behavior_fingerprint: Some(aonw_engine::ENGINE_BEHAVIOR_FINGERPRINT.to_owned()),
        authenticated_actor_player_id: actor.to_owned(),
        query,
        map_hash: fixture.world.map_hash().to_string(),
        ruleset_hash: fixture.world.ruleset_hash().to_string(),
        state: encode_game_state(&fixture.state),
    }
}

fn local_query(runtime: &mut LocalRuntime, query: ClientQueryDto) -> ServerPlayerQueryOutcomeDto {
    match ClientProtocol::dispatch(
        runtime,
        ClientRequestDto {
            api_version: CLIENT_API_VERSION,
            request: ClientRequestBodyDto::Query { query },
        },
    )
    .outcome
    {
        ClientOutcomeDto::Success { response } => {
            let ClientResponseBodyDto::Query { result } = *response else {
                panic!("query response expected")
            };
            ServerPlayerQueryOutcomeDto::Success {
                result: Box::new(result),
            }
        }
        ClientOutcomeDto::Failure { error } => ServerPlayerQueryOutcomeDto::Failure { error },
    }
}

#[path = "submit_turn/support.rs"]
#[allow(dead_code)]
mod support;

use support::{fixture, map, player};

#[test]
fn empire_census_only_lists_the_authenticated_players_property() {
    let fixture = production::production_fixture();
    for actor in ["player-1", "player-2"] {
        let mut local = LocalRuntime::default();
        local
            .open(OpenSession::from_state(
                map(2),
                RulesetDefinition::standard().clone(),
                fixture.state.clone(),
                player(actor),
            ))
            .unwrap();
        let query = ClientQueryDto::EmpireOverview {
            expected_revision: 7,
        };
        let actual = query_player_dto(
            fixture.world.clone(),
            request(&fixture, actor, query.clone()),
        )
        .unwrap();
        assert_eq!(actual, local_query(&mut local, query));
        let ServerPlayerQueryOutcomeDto::Success { result } = actual else {
            panic!("empire census")
        };
        let aonw_contracts::client::ClientQueryResultDto::EmpireOverview {
            movement_units_per_point,
            cities,
            units,
            statistics,
            ..
        } = *result
        else {
            panic!("empire census")
        };
        assert_eq!(
            movement_units_per_point,
            aonw_domain::MovementUnits::PER_POINT
        );
        let owned_cities = fixture
            .state
            .cities()
            .iter()
            .filter(|city| city.owner_player_id().as_str() == actor)
            .count();
        let owned_units = fixture
            .state
            .units()
            .iter()
            .filter(|unit| unit.owner_player_id().as_str() == actor)
            .count();
        assert_eq!(cities.len(), owned_cities);
        assert_eq!(units.len(), owned_units);
        assert_eq!(statistics.cities, u64::try_from(owned_cities).unwrap());
        assert_eq!(statistics.units, u64::try_from(owned_units).unwrap());
        for city in cities {
            assert_eq!(
                fixture
                    .state
                    .city(&aonw_domain::CityId::new(city.city_id).unwrap())
                    .unwrap()
                    .owner_player_id()
                    .as_str(),
                actor
            );
        }
        for unit in units {
            assert_eq!(
                fixture
                    .state
                    .unit(&aonw_domain::UnitId::new(unit.unit_id).unwrap())
                    .unwrap()
                    .owner_player_id()
                    .as_str(),
                actor
            );
        }
    }
}

#[test]
fn empire_rejects_stale_revisions_identically_across_runtimes() {
    let fixture = fixture([]);
    let mut local = LocalRuntime::default();
    local
        .open(OpenSession::from_state(
            map(2),
            RulesetDefinition::standard().clone(),
            fixture.state.clone(),
            player("player-1"),
        ))
        .unwrap();
    let query = ClientQueryDto::EmpireOverview {
        expected_revision: 6,
    };
    let result = query_player_dto(
        fixture.world.clone(),
        request(&fixture, "player-1", query.clone()),
    )
    .unwrap();
    assert_eq!(result, local_query(&mut local, query));
    let ServerPlayerQueryOutcomeDto::Failure { error } = result else {
        panic!("stale revision")
    };
    assert_eq!(error.code, "stale_revision");
}

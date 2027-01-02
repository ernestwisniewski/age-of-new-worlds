use aonw_contracts::{
    SaveGameDto, WorkerJobDto,
    client::{
        ClientCommandDto, ClientCommandOutcomeDto, ClientQueryDto, ClientQueryResultDto,
        WorkerJobViewDto,
    },
};
use aonw_domain::{
    City, CityId, GameState, HexCoord, MovementUnits, StateRevision, Unit, UnitId, UnitKind,
};

use super::{
    CLIENT_API_VERSION, ClientOutcomeDto, ClientProtocol, ClientRequestBodyDto, ClientRequestDto,
    ClientResponseBodyDto, LocalRuntime, OpenSession, PreparedServerWorld, RulesetDefinition,
    dispatch_local, local_snapshot, player, support, verify_command_shape,
};

fn fixture() -> support::Fixture {
    let rules = RulesetDefinition::standard();
    let map = support::map(6);
    let owner = player("player-1");
    let worker = Unit::builder(
        UnitId::new("road-worker").expect("valid worker ID"),
        owner.clone(),
        UnitKind::Worker,
        "Crew",
        HexCoord::new(0, 0),
        MovementUnits::new(6),
    )
    .with_worker_build_charges(1)
    .build()
    .expect("valid worker");
    let cities = [("a", 0), ("b", 4)].map(|(name, col)| {
        City::builder(
            CityId::new(name).expect("valid city ID"),
            owner.clone(),
            name,
            HexCoord::new(col, 0),
        )
        .build()
        .expect("valid city")
    });
    let base = support::fixture(vec![]);
    let state = GameState::builder(
        StateRevision::new(7),
        7,
        map.bounds(),
        rules.occupancy_policy(),
        [worker],
    )
    .with_match_lifecycle(base.state.match_lifecycle().clone())
    .with_cities(cities)
    .try_build()
    .expect("consistent initial state");
    support::Fixture {
        state,
        world: PreparedServerWorld::try_new(map, rules.clone()).expect("valid world"),
    }
}

fn road_command() -> ClientCommandDto {
    ClientCommandDto::BuildRoad {
        repair: None,
        report_stop: false,
        bypass: None,
        expected_revision: 7,
        unit_id: "road-worker".to_owned(),
        destination: Some("b".to_owned()),
    }
}

#[test]
fn starting_a_corridor_has_identical_movement_and_private_orders_on_both_hosts() {
    let fixture = fixture();
    let map = support::map(6);
    verify_command_shape("buildRoad to b", &fixture, &map, road_command());
    let rules = RulesetDefinition::standard().clone();
    let mut local = LocalRuntime::default();
    local
        .open(OpenSession::from_state(
            map.clone(),
            rules.clone(),
            fixture.state,
            player("player-1"),
        ))
        .expect("open initial game");
    let before = local_snapshot(&mut local);
    let query = ClientProtocol::dispatch(
        &mut local,
        ClientRequestDto {
            api_version: CLIENT_API_VERSION,
            request: ClientRequestBodyDto::Query {
                query: ClientQueryDto::WorkerOptions {
                    expected_revision: 7,
                    unit_id: "road-worker".to_owned(),
                },
            },
        },
    );
    let ClientOutcomeDto::Success { response } = query.outcome else {
        panic!("query failed")
    };
    let ClientResponseBodyDto::Query {
        result: ClientQueryResultDto::WorkerOptions { road_plans, .. },
    } = *response
    else {
        panic!("wrong response")
    };
    assert_eq!(road_plans.len(), 1);
    let plan = &road_plans[0];
    assert_eq!(plan.destination, "b");
    assert_eq!(
        (
            plan.path.len(),
            plan.build_hexes.len(),
            plan.gold,
            plan.supply
        ),
        (4, 3, 2, 2)
    );
    assert_eq!(local_snapshot(&mut local), before);
    let result = dispatch_local(&mut local, road_command());
    assert_eq!(result.outcome, ClientCommandOutcomeDto::Accepted);
    assert!(result.evidence.is_some());
    let expected = local_snapshot(&mut local);
    let unit = &expected.units[0];
    let Some(WorkerJobViewDto::RoadConstruction {
        destination: Some(destination),
        path,
        ..
    }) = &unit
        .owned_details
        .as_ref()
        .expect("worker owned by player 1")
        .worker_job
    else {
        panic!("missing persistent order")
    };
    assert_eq!(destination, "b");
    assert_eq!(path, &plan.path[1..]);
    assert_eq!(unit.coordinate, path[0]);

    let saved = local.export_save_json().expect("export active order");
    let replay = local.export_replay_json().expect("export road replay");
    let verification = LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &replay)
        .expect("verify road replay");
    assert_eq!(verification.entry_count, 1);
    assert_eq!(
        &verification.final_stamp,
        local.snapshot().expect("read current state").stamp()
    );
    let mut reopened = LocalRuntime::default();
    reopened
        .open_save_json(map.clone(), rules.clone(), &saved)
        .expect("resume active road order");
    assert_eq!(local_snapshot(&mut reopened), expected);
    let mut foreign = SaveGameDto::from_json(&saved).expect("decode saved order");
    foreign.actor_player_id = "player-2".to_owned();
    reopened
        .open_save_json(
            map,
            rules,
            &foreign.to_json().expect("serialize for player 2"),
        )
        .expect("open for player 2");
    let visitor = local_snapshot(&mut reopened);
    assert!(
        visitor
            .units
            .iter()
            .all(|unit| unit.owned_details.is_none())
    );
}

#[test]
fn corrupt_corridor_cannot_replace_the_open_session() {
    let mut runtime = LocalRuntime::default();
    let map = support::map(6);
    let rules = RulesetDefinition::standard().clone();
    runtime
        .open(OpenSession::from_state(
            map.clone(),
            rules.clone(),
            fixture().state,
            player("player-1"),
        ))
        .expect("open initial game");
    let _ = dispatch_local(&mut runtime, road_command());
    let snapshot = local_snapshot(&mut runtime);
    let mut save =
        SaveGameDto::from_json(&runtime.export_save_json().expect("export active order"))
            .expect("decode active order");
    let Some(WorkerJobDto::RoadPlan { path, .. }) = &mut save.state.units[0].activity.worker_job
    else {
        panic!("missing road plan")
    };
    path[1].col = 200;
    assert!(
        runtime
            .open_save_json(
                map,
                rules,
                &save.to_json().expect("serialize invalid corridor")
            )
            .is_err()
    );
    assert_eq!(local_snapshot(&mut runtime), snapshot);
}

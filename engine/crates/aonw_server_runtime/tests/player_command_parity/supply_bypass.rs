use super::*;
use aonw_content::{GridLayout, MapDefinition, TerrainType, TileDefinition};
use aonw_contracts::{
    SaveGameDto, WorkerJobDto,
    client::{BypassReviewDto, RoadPlanDto, WorkerJobViewDto},
};
use aonw_domain::{
    DiplomacyState, DiplomaticRelation, DiplomaticRelationStatus, FogOfWarState, PlayerFogState,
    PlayerPair,
};

#[path = "bypass_review.rs"]
mod bypass_review;
#[path = "repair_orders.rs"]
mod repair_orders;

const SITE: CoordinateDto = CoordinateDto { col: 3, row: 1 };

fn battlefield(hexes: impl Iterator<Item = HexCoord>) -> MapDefinition {
    MapDefinition::try_new(
        "bypass",
        GridLayout::OddQFlatTop,
        7,
        3,
        hexes
            .map(|hex| {
                TileDefinition::try_new_for_simulation(hex, vec![TerrainType::Grassland], vec![], 0)
                    .unwrap()
            })
            .collect(),
        vec![],
    )
    .unwrap()
}

fn blocked_road() -> (support::Fixture, MapDefinition) {
    let rules = RulesetDefinition::standard();
    let hexes = (0..7).flat_map(|col| (0..3).map(move |row| HexCoord::new(col, row)));
    let map = battlefield(hexes.clone());
    let base = support::fixture([]);
    let owner = player("player-1");
    let rival = player("player-2");
    let gate = HexCoord::new(2, 0);
    let home = HexCoord::new(0, 1);
    let city = City::builder(CityId::new("home").unwrap(), owner.clone(), "Home", home)
        .build()
        .unwrap();
    // Keep the opponent in the match while the owner builds the bypass.
    let rival_city = City::builder(
        CityId::new("other").unwrap(),
        rival.clone(),
        "Other",
        HexCoord::new(6, 2),
    )
    .build()
    .unwrap();
    let worker = Unit::builder(
        UnitId::new("worker").unwrap(),
        owner.clone(),
        UnitKind::Worker,
        "Crew",
        home,
        MovementUnits::new(6),
    )
    .with_worker_build_charges(1)
    .build()
    .unwrap();
    let soldier = |id: &str, player, at| {
        Unit::builder(
            UnitId::new(id).unwrap(),
            player,
            UnitKind::Warrior,
            id,
            at,
            MovementUnits::ZERO,
        )
        .build()
        .unwrap()
    };
    let guard = soldier("guard", owner.clone(), HexCoord::new(4, 1));
    let blocker = soldier("blocker", rival.clone(), gate);
    let pair = PlayerPair::new(owner.clone(), rival.clone()).unwrap();
    let war = DiplomaticRelation::try_new(
        pair.clone(),
        DiplomaticRelationStatus::War,
        0,
        None,
        None,
        None,
    )
    .unwrap();
    let diplomacy = DiplomacyState::try_new(
        base.state.match_lifecycle().identity(),
        [pair],
        [war],
        [],
        [],
        [],
        [],
    )
    .unwrap();
    let roads = TransportNetwork::try_new((1..=3).map(|col| {
        TransportSegment::road(
            HexCoord::new(col, 0),
            TransportCondition::Operational,
            owner.clone(),
            None,
        )
    }))
    .unwrap();
    let fog = FogOfWarState::try_new([
        PlayerFogState::new(owner, [], hexes.clone()),
        PlayerFogState::new(rival, [], hexes),
    ])
    .unwrap();
    let state = GameState::builder(
        base.state.revision(),
        base.state.turn(),
        map.bounds(),
        rules.occupancy_policy(),
        [worker, guard, blocker],
    )
    .with_match_lifecycle(base.state.match_lifecycle().clone())
    .with_cities([city, rival_city])
    .with_transport_network(roads)
    .with_diplomacy(diplomacy)
    .with_fog_of_war(fog)
    .try_build()
    .unwrap();
    let world = PreparedServerWorld::try_new(map.clone(), rules.clone()).unwrap();
    (support::Fixture { state, world }, map)
}

fn open(fixture: &support::Fixture, map: &MapDefinition, actor: &str) -> LocalRuntime {
    let mut local = LocalRuntime::default();
    local
        .open(OpenSession::from_state(
            map.clone(),
            RulesetDefinition::standard().clone(),
            fixture.state.clone(),
            player(actor),
        ))
        .unwrap();
    local
}

fn review(
    fixture: &support::Fixture,
    local: &mut LocalRuntime,
) -> (Option<BypassReviewDto>, Vec<RoadPlanDto>) {
    let query = ClientQueryDto::WorkerOptions {
        expected_revision: fixture.state.revision().get(),
        unit_id: "worker".into(),
    };
    let ClientQueryResultDto::WorkerOptions {
        bypass_review,
        road_plans,
        ..
    } = query_private(fixture, local, query, "worker_not_controlled")
    else {
        panic!("missing private worker report")
    };
    (bypass_review, road_plans)
}

fn preview(fixture: &support::Fixture, local: &mut LocalRuntime) -> RoadPlanDto {
    let (report, road_plans) = review(fixture, local);
    assert!(report.is_none());
    assert_eq!(road_plans.len(), 1);
    road_plans.into_iter().next().unwrap()
}

fn build(bypass: CoordinateDto) -> ClientCommandDto {
    ClientCommandDto::BuildRoad {
        repair: None,
        report_stop: false,
        expected_revision: 7,
        unit_id: "worker".into(),
        destination: Some("home".into()),
        bypass: Some(bypass),
    }
}

#[test]
fn bypass_preview_is_private_and_order_matches_both_hosts_save_and_replay() {
    let (fixture, map) = blocked_road();
    let rules = RulesetDefinition::standard().clone();
    let mut local = open(&fixture, &map, "player-1");
    let initial = local_snapshot(&mut local);
    let plan = preview(&fixture, &mut local);
    assert_eq!(plan.destination, "home");
    assert_eq!(plan.bypass, Some(SITE));
    assert_eq!(plan.restored_units, Some(1));
    assert_eq!(plan.path.last(), Some(&SITE));
    assert_eq!(plan.build_hexes.last(), Some(&SITE));
    assert_eq!(local_snapshot(&mut local), initial);

    let recipients = verify_command_shape("road bypass", &fixture, &map, build(SITE));
    let foreign = recipients
        .iter()
        .find(|r| r.recipient_player_id == "player-2")
        .unwrap();
    assert!(
        foreign
            .snapshot
            .units
            .iter()
            .filter(|u| u.id == "worker")
            .all(|u| u.owned_details.is_none())
    );
    let result = dispatch_local(&mut local, build(SITE));
    assert_eq!(result.outcome, ClientCommandOutcomeDto::Accepted);
    let snapshot = local_snapshot(&mut local);
    let worker = snapshot.units.iter().find(|u| u.id == "worker").unwrap();
    let Some(WorkerJobViewDto::RoadConstruction {
        destination: Some(city),
        bypass: Some(site),
        path,
        ..
    }) = &worker.owned_details.as_ref().unwrap().worker_job
    else {
        panic!("missing owner bypass order")
    };
    assert_eq!(city, "home");
    assert_eq!(*site, SITE);
    assert_eq!(path, &plan.path[1..]);

    let replay = local.export_replay_json().unwrap();
    let verification =
        LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &replay).unwrap();
    assert_eq!(verification.entry_count, 1);
    assert_eq!(&verification.final_stamp, local.snapshot().unwrap().stamp());
    let saved = local.export_save_json().unwrap();
    let mut reopened = LocalRuntime::default();
    reopened
        .open_save_json(map.clone(), rules.clone(), &saved)
        .unwrap();
    assert_eq!(local_snapshot(&mut reopened), snapshot);

    let mut corrupt = SaveGameDto::from_json(&saved).unwrap();
    let worker = corrupt
        .state
        .units
        .iter_mut()
        .find(|u| u.id == "worker")
        .unwrap();
    let Some(WorkerJobDto::RoadPlan { bypass, .. }) = &mut worker.activity.worker_job else {
        panic!("missing saved bypass order")
    };
    assert_eq!(*bypass, Some(SITE));
    *bypass = Some(CoordinateDto { col: 2, row: 0 });
    assert!(
        reopened
            .open_save_json(map, rules, &corrupt.to_json().unwrap())
            .is_err()
    );
    assert_eq!(local_snapshot(&mut reopened), snapshot);
}

#[test]
fn unoffered_bypass_sites_never_fall_back_to_ordinary_construction() {
    let (fixture, map) = blocked_road();
    let mut local = open(&fixture, &map, "player-1");
    let initial = local_snapshot(&mut local);
    for site in [
        CoordinateDto { col: 2, row: 0 },
        CoordinateDto { col: 20, row: 0 },
    ] {
        verify_command_shape("invalid bypass", &fixture, &map, build(site));
        let result = dispatch_local(&mut local, build(site));
        assert!(matches!(
            result.outcome,
            ClientCommandOutcomeDto::Rejected { .. }
        ));
        assert_eq!(local_snapshot(&mut local), initial);
    }
}

fn request(
    fixture: &support::Fixture,
    actor: &str,
    command: ClientCommandDto,
    offset: u64,
) -> PlayerCommandServerRequestDto {
    PlayerCommandServerRequestDto {
        api_version: SERVER_HOST_API_VERSION,
        behavior_fingerprint: Some(aonw_engine::ENGINE_BEHAVIOR_FINGERPRINT.to_owned()),
        authenticated_actor_player_id: actor.to_owned(),
        command,
        initial_event_offset: offset,
        map_hash: fixture.world.map_hash().to_string(),
        ruleset_hash: fixture.world.ruleset_hash().to_string(),
        state: encode_game_state(&fixture.state),
        activity_histories: vec![],
    }
}

#[test]
fn malformed_typed_bypasses_never_enter_a_replay_or_server_transition() {
    let (fixture, map) = blocked_road();
    let mut local = open(&fixture, &map, "player-1");
    let before = local.export_replay_json().unwrap();
    for command in [
        ClientCommandDto::BuildRoad {
            repair: None,
            report_stop: false,
            expected_revision: 7,
            unit_id: "worker".into(),
            destination: None,
            bypass: Some(SITE),
        },
        ClientCommandDto::BuildRoad {
            repair: None,
            report_stop: true,
            expected_revision: 7,
            unit_id: "worker".into(),
            destination: Some("home".into()),
            bypass: None,
        },
        build(CoordinateDto { col: -1, row: 1 }),
    ] {
        let server = request(&fixture, "player-1", command.clone(), 0);
        assert!(matches!(
            apply_player_command_dto(fixture.world.clone(), server),
            Err(aonw_server_runtime::ServerBoundaryError::InvalidPlayerCommand(_)),
        ));
        let client = ClientRequestDto {
            api_version: CLIENT_API_VERSION,
            request: ClientRequestBodyDto::Dispatch { command },
        };
        let ClientOutcomeDto::Failure { error } =
            ClientProtocol::dispatch(&mut local, client).outcome
        else {
            panic!("invalid command reached dispatch")
        };
        assert_eq!(error.code, "invalid_road_bypass");
        assert_eq!(local.export_replay_json().unwrap(), before);
    }
}

fn advance(
    fixture: &mut support::Fixture,
    map: &MapDefinition,
    actor: &str,
    command: ClientCommandDto,
    offset: &mut u64,
) {
    let mut local = open(fixture, map, actor);
    let result = apply_player_command_dto(
        fixture.world.clone(),
        request(fixture, actor, command.clone(), *offset),
    )
    .unwrap();
    assert_eq!(result.rejection, None);
    assert_eq!(
        dispatch_local(&mut local, command).outcome,
        ClientCommandOutcomeDto::Accepted
    );
    let save = SaveGameDto::from_json(&local.export_save_json().unwrap()).unwrap();
    assert_eq!(save.state, result.state);
    fixture.state = decode_game_state(result.state).unwrap();
    *offset = result.final_event_offset;
}

fn guard_status(fixture: &support::Fixture, map: &MapDefinition) -> ArmySupplyStatusDto {
    let mut local = open(fixture, map, "player-1");
    let ClientQueryResultDto::UnitActionOptions {
        supply: Some(report),
        ..
    } = query_private_report(fixture, &mut local)
    else {
        panic!("missing guard supply")
    };
    report.status
}

#[test]
fn bypass_reconnects_guard_on_the_forecast_turn_on_both_hosts() {
    let (mut fixture, map) = blocked_road();
    let mut local = open(&fixture, &map, "player-1");
    let plan = preview(&fixture, &mut local);
    assert_eq!(plan.restored_units, Some(1));
    let first_turn = fixture.state.turn();
    let mut offset = 0;
    advance(
        &mut fixture,
        &map,
        "player-1",
        build(plan.bypass.unwrap()),
        &mut offset,
    );
    for elapsed in 0..plan.turns {
        assert_eq!(fixture.state.turn(), first_turn + elapsed);
        bypass_review::check_active(&fixture, &map, plan.turns - elapsed);
        assert_eq!(guard_status(&fixture, &map), ArmySupplyStatusDto::Cut);
        for actor in ["player-1", "player-2"] {
            let submit = ClientCommandDto::SubmitTurn {
                expected_revision: fixture.state.revision().get(),
            };
            advance(&mut fixture, &map, actor, submit, &mut offset);
        }
    }
    assert_eq!(fixture.state.turn(), first_turn + plan.turns);
    bypass_review::check_finished(&fixture, &map);
    assert_eq!(guard_status(&fixture, &map), ArmySupplyStatusDto::Road);
    let final_state = encode_game_state(&fixture.state);
    for site in &plan.build_hexes {
        assert!(
            final_state
                .transport_network
                .iter()
                .any(|road| { road.coordinate == *site && road.built_by_player_id == "player-1" })
        );
    }
    assert!(
        final_state
            .units
            .iter()
            .all(|u| u.activity.worker_job.is_none())
    );
}

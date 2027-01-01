use aonw_contracts::{
    CoordinateDto,
    client::{ArmySupplyStatusDto, ClientQueryDto, ClientQueryResultDto},
    server::{PlayerQueryServerRequestDto, ServerPlayerQueryOutcomeDto},
};
use aonw_domain::{
    City, CityId, GameState, HexCoord, MovementUnits, TransportCondition, TransportNetwork,
    TransportSegment, Unit, UnitId, UnitKind, UnitPosture,
};
use aonw_server_runtime::query_player_dto;

use super::*;

#[path = "road_actions.rs"]
mod road_actions;
#[path = "supply_bypass.rs"]
mod supply_bypass;
#[path = "supply_disruptions.rs"]
mod supply_disruptions;

fn garrison(
    first: TransportCondition,
    second: TransportCondition,
    guard_col: u16,
) -> support::Fixture {
    let rules = RulesetDefinition::standard();
    let map = support::map(guard_col + 1);
    let owner = player("player-1");
    let base = support::fixture([player("player-2")]);
    let soldier = Unit::builder(
        UnitId::new("guard").unwrap(),
        owner.clone(),
        UnitKind::Warrior,
        "Guard",
        HexCoord::new(i32::from(guard_col), 0),
        MovementUnits::ZERO,
    )
    .with_posture(UnitPosture::Fortified)
    .with_hit_points(Some(4))
    .build()
    .unwrap();
    let city = City::builder(
        CityId::new("home").unwrap(),
        owner.clone(),
        "Home",
        HexCoord::new(0, 0),
    )
    .build()
    .unwrap();
    let roads = TransportNetwork::try_new([(1, first), (2, second)].map(|(col, status)| {
        TransportSegment::road(HexCoord::new(col, 0), status, owner.clone(), None)
    }))
    .unwrap();
    let state = GameState::builder(
        base.state.revision(),
        base.state.turn(),
        map.bounds(),
        rules.occupancy_policy(),
        [soldier],
    )
    .with_match_lifecycle(base.state.match_lifecycle().clone())
    .with_cities([city])
    .with_transport_network(roads)
    .try_build()
    .unwrap();
    support::Fixture {
        state,
        world: PreparedServerWorld::try_new(map, rules.clone()).unwrap(),
    }
}

fn query_private_report(
    fixture: &support::Fixture,
    local: &mut LocalRuntime,
) -> ClientQueryResultDto {
    let query = ClientQueryDto::UnitActionOptions {
        expected_revision: fixture.state.revision().get(),
        unit_id: "guard".into(),
    };
    query_private(fixture, local, query, "unit_not_controlled")
}

fn query_private(
    fixture: &support::Fixture,
    local: &mut LocalRuntime,
    query: ClientQueryDto,
    foreign_error: &str,
) -> ClientQueryResultDto {
    let request = |actor: &str| PlayerQueryServerRequestDto {
        api_version: SERVER_HOST_API_VERSION,
        behavior_fingerprint: Some(aonw_engine::ENGINE_BEHAVIOR_FINGERPRINT.to_owned()),
        authenticated_actor_player_id: actor.to_owned(),
        activity_history: None,
        query: query.clone(),
        map_hash: fixture.world.map_hash().to_string(),
        ruleset_hash: fixture.world.ruleset_hash().to_string(),
        state: encode_game_state(&fixture.state),
    };
    let ServerPlayerQueryOutcomeDto::Failure { error } =
        query_player_dto(fixture.world.clone(), request("player-2")).unwrap()
    else {
        panic!("foreign supply was disclosed")
    };
    assert_eq!(error.code, foreign_error);
    let ServerPlayerQueryOutcomeDto::Success { result } =
        query_player_dto(fixture.world.clone(), request("player-1")).unwrap()
    else {
        panic!("expected owner query")
    };
    let ClientOutcomeDto::Success { response } = ClientProtocol::dispatch(
        local,
        ClientRequestDto {
            api_version: CLIENT_API_VERSION,
            request: ClientRequestBodyDto::Query { query },
        },
    )
    .outcome
    else {
        panic!("expected local result")
    };
    let ClientResponseBodyDto::Query {
        result: local_result,
    } = *response
    else {
        panic!("wrong response")
    };
    assert_eq!(*result, local_result);
    local_result
}

fn verify_private_report(
    fixture: &support::Fixture,
    local: &mut LocalRuntime,
    status: ArmySupplyStatusDto,
    recovery: u32,
    can_return: bool,
) {
    let ClientQueryResultDto::UnitActionOptions {
        supply: Some(report),
        supply_map: Some(layer),
        ..
    } = query_private_report(fixture, local)
    else {
        panic!("missing army supply")
    };
    let expected_path: Vec<_> = (0..4).map(|col| CoordinateDto { col, row: 0 }).collect();
    if recovery == 2 {
        assert_eq!(layer.path, expected_path);
        assert!(layer.road.contains(&CoordinateDto { col: 3, row: 0 }));
    } else {
        assert!(layer.path.is_empty());
        assert!(layer.road.is_empty());
    }
    assert_eq!(layer.recovery.is_some(), can_return);
    if let Some(plan) = layer.recovery {
        assert_eq!(
            plan.path,
            [
                CoordinateDto { col: 3, row: 0 },
                CoordinateDto { col: 2, row: 0 }
            ]
        );
        assert_eq!(plan.estimated_turns, 1);
        assert!(plan.total_cost_units > 0);
        assert_eq!(plan.recovery_per_turn, 2);
    }
    let snapshot = local_snapshot(local);
    assert_eq!(
        snapshot.units[0]
            .owned_details
            .as_ref()
            .unwrap()
            .needs_army_supply,
        recovery == 1
    );
    assert_eq!(
        snapshot.units[0]
            .owned_details
            .as_ref()
            .unwrap()
            .has_army_supply,
        recovery == 2
    );
    assert_eq!(
        (report.status, report.recovery_per_turn),
        (status, recovery)
    );
    assert_eq!(
        report.source,
        (recovery == 2).then_some(CoordinateDto { col: 2, row: 0 })
    );
}

#[test]
fn army_supply_matches_private_queries_settlement_saves_and_replay_on_both_hosts() {
    use TransportCondition::{Operational, Pillaged};
    for (first, second, status, recovery, can_return) in [
        (
            Operational,
            Operational,
            ArmySupplyStatusDto::Road,
            2,
            false,
        ),
        (
            Pillaged,
            Operational,
            ArmySupplyStatusDto::OutOfRange,
            1,
            false,
        ),
        (
            Operational,
            Pillaged,
            ArmySupplyStatusDto::OutOfRange,
            1,
            true,
        ),
    ] {
        let fixture = garrison(first, second, 3);
        let map = support::map(4);
        let rules = RulesetDefinition::standard().clone();
        let submit = ClientCommandDto::SubmitTurn {
            expected_revision: 7,
        };
        verify_command_shape("army supply", &fixture, &map, submit.clone());
        let mut local = LocalRuntime::default();
        local
            .open(OpenSession::from_state(
                map.clone(),
                rules.clone(),
                fixture.state.clone(),
                player("player-1"),
            ))
            .unwrap();

        verify_private_report(&fixture, &mut local, status, recovery, can_return);
        assert_eq!(
            dispatch_local(&mut local, submit).outcome,
            ClientCommandOutcomeDto::Accepted
        );
        let expected = local_snapshot(&mut local);
        assert_eq!(expected.units[0].hit_points, Some(4 + recovery));
        let replay = local.export_replay_json().unwrap();
        let verification =
            LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &replay).unwrap();
        assert_eq!(&verification.final_stamp, local.snapshot().unwrap().stamp());
        let mut restored = LocalRuntime::default();
        restored
            .open_save_json(map, rules, &local.export_save_json().unwrap())
            .unwrap();
        assert_eq!(local_snapshot(&mut restored), expected);
    }
}

#[test]
fn only_explicit_returns_persist_monitoring_on_both_hosts_and_in_replays() {
    use TransportCondition::{Operational, Pillaged};
    let fixture = garrison(Operational, Pillaged, 8);
    let map = support::map(9);
    let rules = RulesetDefinition::standard();
    let target = CoordinateDto { col: 2, row: 0 };
    let supply_order = |report_stop| ClientCommandDto::ReturnToSupply {
        expected_revision: 7,
        unit_id: "guard".into(),
        target,
        report_stop,
    };
    for (guarded, report_stop, command) in [
        (true, true, supply_order(true)),
        (true, false, supply_order(false)),
        (
            false,
            false,
            ClientCommandDto::MoveUnit {
                expected_revision: 7,
                unit_id: "guard".into(),
                target,
            },
        ),
    ] {
        verify_command_shape("supply return", &fixture, &map, command.clone());
        let mut local = LocalRuntime::default();
        local
            .open(OpenSession::from_state(
                map.clone(),
                rules.clone(),
                fixture.state.clone(),
                player("player-1"),
            ))
            .unwrap();
        let result = dispatch_local(&mut local, command);
        assert_eq!(result.outcome, ClientCommandOutcomeDto::Accepted);
        let snapshot = local_snapshot(&mut local);
        let unit = &snapshot.units[0];
        let path = unit
            .owned_details
            .as_ref()
            .unwrap()
            .queued_path
            .as_ref()
            .unwrap();
        assert_eq!(path.supply_recovery, guarded);
        assert_eq!(path.target_col, target.col);
        assert!(unit.coordinate.col > target.col && unit.coordinate.col < 8);
        let save = local.export_save_json().unwrap();
        assert_eq!(save.contains("\"supplyRecovery\":true"), guarded);
        let mut restored = LocalRuntime::default();
        restored
            .open_save_json(map.clone(), rules.clone(), &save)
            .unwrap();
        assert_eq!(local_snapshot(&mut restored), snapshot);
        let replay = local.export_replay_json().unwrap();
        assert_eq!(replay.contains("\"returnToSupply\""), guarded);
        let verified =
            LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &replay).unwrap();
        assert_eq!(&verified.final_stamp, local.snapshot().unwrap().stamp());
        assert_eq!(save.contains("\"reportStop\":true"), report_stop);
        assert_eq!(replay.contains("\"reportStop\":true"), report_stop);
        if guarded && !report_stop {
            // API 63 checkpoint created by 6d4c689 before stop reporting.
            assert_eq!(
                aonw_contracts::SaveGameDto::from_json(&save)
                    .unwrap()
                    .state_digest,
                "2bf917e7ed6d54dfac211f30ee694f754ebb3dbcc2212a13ce255300c2919629"
            );
        }
        verify_dispatch_road_cut(&save, &map, guarded, report_stop);
    }
}

fn verify_dispatch_road_cut(
    save: &str,
    map: &aonw_content::MapDefinition,
    guarded: bool,
    report_stop: bool,
) {
    use aonw_contracts::{SaveGameDto, TransportConditionDto, client::ClientEvidenceDto};
    let mut state = SaveGameDto::from_json(save).unwrap().state;
    let before = state.units[0].col;
    let submit = ClientCommandDto::SubmitTurn {
        expected_revision: state.revision,
    };
    for segment in &mut state.transport_network {
        segment.condition = TransportConditionDto::Pillaged;
    }
    if report_stop {
        // Keep the game open so a newly connected player can act on the stop.
        let mut rival = state.cities[0].clone();
        "rival".clone_into(&mut rival.id);
        "player-2".clone_into(&mut rival.owner_player_id);
        rival.center.col = 8;
        state.cities.push(rival);
    }
    let cut = support::Fixture {
        state: decode_game_state(state).unwrap(),
        world: PreparedServerWorld::try_new(map.clone(), RulesetDefinition::standard().clone())
            .unwrap(),
    };
    let deliveries = verify_command_shape("dispatch road cut", &cut, map, submit.clone());
    if guarded {
        verify_halt_checkpoint(&cut, map, submit, report_stop);
    }
    assert_eq!(deliveries.len(), 2);
    for recipient in deliveries {
        let Some(ClientEvidenceDto::TurnKernel {
            invalidated_order_unit_ids,
            movement_executions,
            ..
        }) = recipient.evidence
        else {
            panic!("missing turn evidence");
        };
        let unit = &recipient.snapshot.units[0];
        let owner = recipient.recipient_player_id == "player-1";
        assert_eq!(unit.owned_details.is_some(), owner);
        let reason = unit
            .owned_details
            .as_ref()
            .and_then(|d| d.supply_return_stop);
        assert_eq!(
            reason,
            (owner && report_stop).then_some(aonw_contracts::SupplyReturnStopDto::SupplyLost)
        );
        if !owner {
            assert!(
                !serde_json::to_string(&recipient.patch)
                    .unwrap()
                    .contains("supplyReturnStop")
            );
        }
        assert_eq!(unit.coordinate.col == before, guarded);
        if owner && guarded {
            assert_eq!(invalidated_order_unit_ids, ["guard"]);
            assert!(movement_executions.is_empty());
            assert!(unit.movement_units > 0);
            assert!(unit.owned_details.as_ref().unwrap().queued_path.is_none());
        } else {
            assert!(invalidated_order_unit_ids.is_empty());
        }
    }
}

fn verify_halt_checkpoint(
    cut: &support::Fixture,
    map: &aonw_content::MapDefinition,
    submit: ClientCommandDto,
    report_stop: bool,
) {
    use aonw_contracts::{SaveGameDto, SupplyReturnStopDto};
    let rules = RulesetDefinition::standard();
    let mut local = LocalRuntime::default();
    local
        .open(OpenSession::from_state(
            map.clone(),
            rules.clone(),
            cut.state.clone(),
            player("player-1"),
        ))
        .unwrap();
    let result = dispatch_local(&mut local, submit);
    assert_eq!(result.outcome, ClientCommandOutcomeDto::Accepted);
    let save = local.export_save_json().unwrap();
    let checkpoint = SaveGameDto::from_json(&save).unwrap();
    let stop = report_stop.then_some(SupplyReturnStopDto::SupplyLost);
    assert_eq!(checkpoint.state.units[0].supply_return_stop, stop);
    if !report_stop {
        // Same order and road cut in API 63, without a new notification.
        assert_eq!(
            checkpoint.state_digest,
            "df7d91effdb36da6d66dad978bdb83f710a358b4271a33ebb65ddcc0c323d8a4"
        );
    }
    let replay = local.export_replay_json().unwrap();
    let replayed = LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &replay).unwrap();
    assert_eq!(&replayed.final_stamp, local.snapshot().unwrap().stamp());
    let mut fresh = LocalRuntime::default();
    fresh
        .open_save_json(map.clone(), rules.clone(), &save)
        .unwrap();
    let snapshot = local_snapshot(&mut fresh);
    assert_eq!(snapshot, local_snapshot(&mut local));
    assert_eq!(
        snapshot.units[0]
            .owned_details
            .as_ref()
            .unwrap()
            .supply_return_stop,
        stop
    );
    if report_stop {
        let changed = save.replace(
            r#""supplyReturnStop":"supplyLost""#,
            r#""supplyReturnStop":"occupied""#,
        );
        assert_ne!(save, changed);
        assert!(
            fresh
                .open_save_json(map.clone(), rules.clone(), &changed)
                .is_err()
        );
        assert_eq!(local_snapshot(&mut fresh), snapshot);
        let fortify = ClientCommandDto::FortifyUnit {
            expected_revision: result.stamp.revision,
            unit_id: "guard".into(),
        };
        assert_eq!(
            dispatch_local(&mut fresh, fortify).outcome,
            ClientCommandOutcomeDto::Accepted
        );
        assert_eq!(
            local_snapshot(&mut fresh).units[0]
                .owned_details
                .as_ref()
                .unwrap()
                .supply_return_stop,
            None
        );
    }
}

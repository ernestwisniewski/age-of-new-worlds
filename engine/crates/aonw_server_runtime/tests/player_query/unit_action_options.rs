use super::*;
use aonw_contracts::client::{ClientCommandRejectionCodeDto, ClientQueryResultDto};

#[test]
fn routine_unit_actions_match_local_server_lifecycle_and_recipient_privacy() {
    for submitted in [false, true] {
        let fixture = fixture(if submitted {
            vec![player("player-1")]
        } else {
            Vec::new()
        });
        for actor in ["player-1", "player-2"] {
            let mut local = LocalRuntime::default();
            local
                .open(OpenSession::from_state(
                    map(2),
                    RulesetDefinition::standard().clone(),
                    fixture.state.clone(),
                    player(actor),
                ))
                .expect("runtime");
            for (revision, unit) in [
                (7, "unit-1"),
                (7, "unit-2"),
                (6, "unit-1"),
                (7, "missing"),
                (7, "   "),
            ] {
                let query = ClientQueryDto::UnitActionOptions {
                    expected_revision: revision,
                    unit_id: unit.to_owned(),
                };
                let expected = local_query(&mut local, query.clone());
                let actual =
                    query_player_dto(fixture.world.clone(), request(&fixture, actor, query))
                        .expect("server");
                assert_eq!(actual, expected, "{actor} inspecting {unit} at {revision}");
                if revision == 7
                    && ((actor == "player-1" && unit == "unit-1")
                        || (actor == "player-2" && unit == "unit-2"))
                {
                    let ServerPlayerQueryOutcomeDto::Success { result } = actual else {
                        panic!("own routine actions")
                    };
                    let ClientQueryResultDto::UnitActionOptions {
                        can_fortify,
                        can_skip,
                        can_cancel,
                        fortify_rejection_code,
                        hit_points,
                        maximum_hit_points,
                        movement_units_per_point,
                        ..
                    } = *result
                    else {
                        panic!("routine query result")
                    };
                    let ready = !(submitted && actor == "player-1");
                    assert_eq!((can_fortify, can_skip, can_cancel), (ready, ready, ready));
                    assert_eq!(
                        fortify_rejection_code,
                        (!ready).then_some(ClientCommandRejectionCodeDto::TurnPlayerNotActive)
                    );
                    assert_eq!((hit_points, maximum_hit_points), (Some(8), Some(8)));
                    assert_eq!(movement_units_per_point, 2);
                } else {
                    let ServerPlayerQueryOutcomeDto::Failure { error } = actual else {
                        panic!("private or invalid routine query must reject")
                    };
                    let code = match (revision, unit) {
                        (6, _) => "stale_revision",
                        (_, "missing") => "unit_not_found",
                        (_, "   ") => "invalid_unit_id",
                        _ => "unit_not_controlled",
                    };
                    assert_eq!(error.code, code);
                }
            }
        }
    }
}

#[test]
fn disclosed_attack_targets_match_local_server_and_submitted_privacy() {
    use aonw_domain::{FogOfWarState, GameState, HexCoord, MovementUnits, Unit, UnitId, UnitKind};

    for (visible, submitted) in [(false, false), (true, false), (true, true)] {
        let mut fixture = fixture(if submitted {
            vec![player("player-1")]
        } else {
            Vec::new()
        });
        fixture.state = GameState::builder(
            fixture.state.revision(),
            fixture.state.turn(),
            fixture.state.bounds(),
            fixture.state.occupancy_policy(),
            [
                Unit::builder(
                    UnitId::new("unit-1").unwrap(),
                    player("player-1"),
                    UnitKind::Warrior,
                    "One",
                    HexCoord::new(0, 0),
                    MovementUnits::new(6),
                )
                .build()
                .unwrap(),
                Unit::builder(
                    UnitId::new("unit-2").unwrap(),
                    player("player-2"),
                    UnitKind::Warrior,
                    "Two",
                    HexCoord::new(1, 0),
                    MovementUnits::new(6),
                )
                .build()
                .unwrap(),
            ],
        )
        .with_match_lifecycle(fixture.state.match_lifecycle().clone())
        .with_fog_of_war(if visible {
            FogOfWarState::default()
        } else {
            fixture.state.fog_of_war().clone()
        })
        .try_build()
        .expect("battle fixture");
        let mut local = LocalRuntime::default();
        local
            .open(OpenSession::from_state(
                map(2),
                RulesetDefinition::standard().clone(),
                fixture.state.clone(),
                player("player-1"),
            ))
            .expect("local");
        let query = ClientQueryDto::UnitActionOptions {
            expected_revision: 7,
            unit_id: "unit-1".into(),
        };
        let expected = local_query(&mut local, query.clone());
        let actual = query_player_dto(fixture.world.clone(), request(&fixture, "player-1", query))
            .expect("server");
        assert_eq!(actual, expected);
        let ServerPlayerQueryOutcomeDto::Success { result } = actual else {
            panic!("owned options")
        };
        let ClientQueryResultDto::UnitActionOptions { attack, .. } = *result else {
            panic!("unit options")
        };
        assert!(attack.supports_attack);
        assert_eq!(attack.rejection_code.is_none(), !submitted);
        assert_eq!(attack.targets.len(), usize::from(visible && !submitted));
        if let Some(target) = attack.targets.first() {
            assert_eq!(target.coordinate, CoordinateDto { col: 1, row: 0 });
            assert_eq!(
                target.target,
                aonw_contracts::CombatTargetDto::Unit {
                    unit_id: "unit-2".into()
                }
            );
        }
    }
}

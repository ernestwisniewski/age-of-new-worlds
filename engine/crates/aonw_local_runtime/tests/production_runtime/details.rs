use super::*;
use aonw_contracts::CityProductionTargetDto;
use aonw_contracts::client::{ClientCommandRejectionCodeDto, ProductionTargetEffectsDto};

#[test]
fn selected_details_cache_keeps_targets_separate_and_queries_do_not_mutate_save() {
    let mut runtime = opened_runtime();
    let save = runtime.export_save_json().expect("save");
    let targets = [
        CityProductionTargetDto::Building {
            building_type: CityBuildingTypeDto::Workshop,
        },
        CityProductionTargetDto::Unit {
            unit_type: UnitKindDto::Warrior,
        },
        CityProductionTargetDto::Wonder {
            wonder_type: WonderTypeDto::GreatLibrary,
        },
        CityProductionTargetDto::Project {
            project_type: CityProjectTypeDto::Research,
        },
    ];
    let responses: Vec<_> = targets
        .iter()
        .map(|target| details(&mut runtime, *target, 9))
        .collect();
    for (target, response) in targets.iter().zip(&responses) {
        assert_eq!(details(&mut runtime, *target, 9), *response);
        let ClientResponseBodyDto::Query {
            result:
                ClientQueryResultDto::ProductionDetails {
                    option, effects, ..
                },
        } = response
        else {
            panic!("details");
        };
        assert_eq!(&option.target, target);
        match (target, effects) {
            (
                CityProductionTargetDto::Building { .. },
                ProductionTargetEffectsDto::Building(value),
            ) => {
                assert!(value.completed.production > value.current.production);
            }
            (CityProductionTargetDto::Unit { .. }, ProductionTargetEffectsDto::Unit(value)) => {
                assert!(value.maximum_movement_units > 0);
            }
            (CityProductionTargetDto::Wonder { .. }, ProductionTargetEffectsDto::Wonder(value)) => {
                assert!(value.grants_free_active_technology);
            }
            (CityProductionTargetDto::Project { .. }, ProductionTargetEffectsDto::Project) => {}
            _ => panic!("target/effect mismatch"),
        }
    }
    let ranking = ranks(&mut runtime, 9);
    let ClientResponseBodyDto::Query {
        result: ClientQueryResultDto::ProductionBuildingRanks { buildings, .. },
    } = &ranking
    else {
        panic!("ranks");
    };
    assert_eq!(buildings.len(), 59);
    assert_eq!(ranks(&mut runtime, 9), ranking);
    assert_eq!(
        runtime.export_save_json().expect("save after queries"),
        save
    );
    let (map, rules, _, _) = fixture();
    let mut resumed = LocalRuntime::default();
    resumed.open_save_json(map, rules, &save).expect("resume");
    for (target, response) in targets.into_iter().zip(responses) {
        assert_eq!(details(&mut resumed, target, 9), response);
    }
    assert_eq!(ranks(&mut resumed, 9), ranking);
}

#[test]
fn details_and_ranks_invalidate_after_completion_and_keep_replay_exact() {
    let mut runtime = opened_runtime();
    let target = CityProductionTargetDto::Building {
        building_type: CityBuildingTypeDto::Housing,
    };
    let before = details(&mut runtime, target, 9);
    let before_ranks = ranks(&mut runtime, 9);
    dispatch_client(
        &mut runtime,
        ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::RushProduction {
                expected_revision: 9,
                city_id: "capital".to_owned(),
            },
        },
    );
    let after = details(&mut runtime, target, 10);
    assert_ne!(before, after);
    assert_ne!(before_ranks, ranks(&mut runtime, 10));
    let ClientResponseBodyDto::Query {
        result:
            ClientQueryResultDto::ProductionDetails {
                option,
                effects: ProductionTargetEffectsDto::Building(value),
                ..
            },
    } = after
    else {
        panic!("building details");
    };
    assert!(option.availability.completed_in_city);
    assert_eq!(value.current, value.completed);
    let (map, rules, _, _) = fixture();
    let replay = runtime.export_replay_json().expect("replay");
    assert_eq!(
        LocalRuntime::verify_replay_json(map, rules, &replay)
            .expect("verify")
            .entry_count,
        1
    );
}

#[test]
fn supply_rejection_preserves_the_saved_queue_and_replays_at_the_same_revision() {
    // Center and granary yield four food. All four points are in use.
    let (map, rules, state, actor) = fixture_with_warriors(4);
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            map.clone(),
            rules.clone(),
            state,
            actor,
        ))
        .expect("open");
    let save = runtime.export_save_json().expect("save");
    let before = runtime
        .open_save_json(map.clone(), rules.clone(), &save)
        .expect("restore");
    let target = CityProductionTargetDto::Unit {
        unit_type: UnitKindDto::Warrior,
    };
    let ClientResponseBodyDto::Query {
        result:
            ClientQueryResultDto::ProductionDetails {
                option,
                effects: ProductionTargetEffectsDto::Unit(unit),
                ..
            },
    } = details(&mut runtime, target, 9)
    else {
        panic!("warrior details")
    };
    let code = ClientCommandRejectionCodeDto::UnitSupplyLimitReached;
    assert_eq!(unit.supply_capacity, 4);
    assert_eq!(unit.supply_used_without_city_queue, 4);
    assert_eq!(option.rejection, Some(code));

    let response = dispatch_client(
        &mut runtime,
        ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::StartUnitProduction {
                expected_revision: 9,
                city_id: "capital".to_owned(),
                unit: UnitKindDto::Warrior,
                resource_option_index: None,
            },
        },
    );
    let ClientResponseBodyDto::Command { result } = response else {
        panic!("production response")
    };
    assert_eq!(result.outcome, ClientCommandOutcomeDto::Rejected { code });
    assert!(result.events.is_empty());
    assert_eq!(runtime.export_save_json().expect("after rejection"), save);
    let replay = runtime.export_replay_json().expect("replay");
    let verified = LocalRuntime::verify_replay_json(map, rules, &replay).expect("verify rejection");
    assert_eq!(verified.entry_count, 1);
    assert_eq!(verified.final_stamp, before);
}

fn details(
    runtime: &mut LocalRuntime,
    target: CityProductionTargetDto,
    revision: u64,
) -> ClientResponseBodyDto {
    dispatch_client(
        runtime,
        ClientRequestBodyDto::Query {
            query: ClientQueryDto::ProductionDetails {
                expected_revision: revision,
                city_id: "capital".to_owned(),
                target,
            },
        },
    )
}

fn ranks(runtime: &mut LocalRuntime, revision: u64) -> ClientResponseBodyDto {
    dispatch_client(
        runtime,
        ClientRequestBodyDto::Query {
            query: ClientQueryDto::ProductionBuildingRanks {
                expected_revision: revision,
                city_id: "capital".to_owned(),
            },
        },
    )
}

use super::*;

#[test]
fn city_economy_cache_and_save_preserve_the_complete_current_evidence() {
    let mut runtime = opened_runtime();
    let save = runtime.export_save_json().expect("save");
    let before = inspect(&mut runtime, 9);
    assert_eq!(inspect(&mut runtime, 9), before);
    assert_eq!(runtime.query_cache_stats().hits, 1);
    assert_eq!(runtime.query_cache_stats().misses, 1);
    assert_eq!(runtime.export_save_json().expect("unchanged save"), save);
    let (map, rules, _, _) = fixture();
    let mut resumed = LocalRuntime::default();
    resumed.open_save_json(map, rules, &save).expect("resume");
    assert_eq!(inspect(&mut resumed, 9), before);

    dispatch_client(
        &mut runtime,
        ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::RushProduction {
                expected_revision: 9,
                city_id: "capital".to_owned(),
            },
        },
    );
    let after = inspect(&mut runtime, 10);
    assert_ne!(after, before);
    let ClientResponseBodyDto::Query {
        result: ClientQueryResultDto::CityEconomyDetails { details, .. },
    } = after
    else {
        panic!("city economy")
    };
    let ClientResponseBodyDto::Query {
        result:
            ClientQueryResultDto::CityEconomyDetails {
                details: previous, ..
            },
    } = before
    else {
        panic!("city economy")
    };
    assert!(details.max_controlled_hexes > previous.max_controlled_hexes);
    assert_eq!(runtime.query_cache_stats().misses, 2);
    let replay = runtime.export_replay_json().expect("replay");
    let (map, rules, _, _) = fixture();
    assert_eq!(
        LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &replay)
            .expect("verify")
            .entry_count,
        1
    );
    let save = runtime.export_save_json().expect("updated save");
    resumed
        .open_save_json(map, rules, &save)
        .expect("updated resume");
    assert_eq!(inspect(&mut resumed, 10), inspect(&mut runtime, 10));
}

fn inspect(runtime: &mut LocalRuntime, revision: u64) -> ClientResponseBodyDto {
    dispatch_client(
        runtime,
        ClientRequestBodyDto::Query {
            query: ClientQueryDto::CityEconomyDetails {
                expected_revision: revision,
                city_id: "capital".to_owned(),
            },
        },
    )
}

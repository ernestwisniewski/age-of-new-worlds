use super::*;

#[test]
fn city_economy_queries_match_local_success_rejections_and_privacy() {
    let fixture = super::production::production_fixture();
    for actor in ["player-1", "player-2"] {
        let mut local = LocalRuntime::default();
        local
            .open(OpenSession::from_state(
                map(2),
                RulesetDefinition::standard().clone(),
                fixture.state.clone(),
                player(actor),
            ))
            .expect("local");
        let saved = local.export_save_json().expect("save");
        for (revision, city) in [(7, "city-1"), (6, "city-1"), (7, "missing"), (7, " ")] {
            let query = ClientQueryDto::CityEconomyDetails {
                expected_revision: revision,
                city_id: city.to_owned(),
            };
            let expected = local_query(&mut local, query.clone());
            let actual = query_player_dto(fixture.world.clone(), request(&fixture, actor, query))
                .expect("boundary");
            assert_eq!(actual, expected);
            assert_eq!(
                matches!(actual, ServerPlayerQueryOutcomeDto::Success { .. }),
                actor == "player-1" && revision == 7 && city == "city-1"
            );
            if actor == "player-2" && revision == 7 && city == "city-1" {
                let ServerPlayerQueryOutcomeDto::Failure { error } = actual else {
                    panic!("foreign city")
                };
                assert_eq!(error.code, "city_not_controlled");
            }
        }
        assert_eq!(local.export_save_json().expect("unchanged save"), saved);
    }
}

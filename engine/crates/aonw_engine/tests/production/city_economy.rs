use super::*;
use aonw_domain::ProductionStateUpdate;
use aonw_engine::{CityEconomySourceKind, CityYieldQuery, EconomyQueryError, YieldValue};

#[test]
fn city_income_sources_reconcile_across_stability_and_continuous_projects() {
    let map = rich_map(TerrainType::Plains);
    let actor = player();
    let id = CityId::new("capital").expect("city");
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    for stability in [-100, -1, 0, 100] {
        for project in [CityProjectType::Research, CityProjectType::Wealth] {
            let city = inspected_city(&id, &actor)
                .try_with_production(
                    Some(
                        CityProductionQueue::try_new(
                            CityProductionTarget::Project(project),
                            0,
                            StrategicResourceStockpile::default(),
                        )
                        .expect("project"),
                    ),
                    0,
                )
                .expect("queue");
            let initial = state(
                &map,
                &actor,
                city,
                [TechnologyId::Writing, TechnologyId::Urbanization],
                BTreeMap::new(),
            );
            let state = with_stability(initial, &actor, stability);
            let before = state.clone();
            let details =
                GameEngine::city_economy_details(&state, context, CityYieldQuery::new(9, &id))
                    .expect("details");
            let sum = details
                .sources
                .iter()
                .fold(YieldValue::default(), |sum, row| {
                    YieldValue::new(
                        sum.food + row.value.food,
                        sum.production + row.value.production,
                        sum.gold + row.value.gold,
                        sum.defense + row.value.defense,
                    )
                });
            assert_eq!(sum, details.net_yield);
            assert_eq!(details.city_id, id);
            assert_eq!(details.revision, 9);
            assert_eq!(details.max_controlled_hexes, 7);
            assert_eq!(details.cohesion.core_city_id, id);
            assert_eq!(details.cohesion.distance, 0);
            assert!(details.cohesion.connected);
            assert_eq!(details.cohesion.cost, 0);
            assert_eq!(details.growth.growth_halted, stability < 0);
            assert_eq!(
                details.growth.food_deposit,
                details.growth.food_after_buildings + details.growth.stability_food_bonus
            );
            if details.growth.growth_halted {
                assert_eq!(details.growth.food_deposit, 0);
                assert_eq!(details.growth.estimated_turns, None);
            }
            assert!(details.sources.iter().any(
                |row| row.kind == CityEconomySourceKind::Buildings && row.value.production > 0
            ));
            let science = details.science;
            assert_eq!(
                science.total,
                science.base
                    + science.buildings
                    + science.specialization
                    + science.technology
                    + science.cap_adjustment
                    + science.artifacts
                    + science.wonders
                    + science.project
            );
            assert_eq!(
                science.project > 0,
                project == CityProjectType::Research
                    && details.project.expect("project").output > 0
            );
            let QueryResult::EconomyForecast(forecast) = GameEngine::query(
                &state,
                context,
                GameQuery::EconomyForecast(aonw_engine::EconomyForecastQuery::new(9)),
            )
            .expect("forecast") else {
                panic!("forecast")
            };
            assert_eq!(
                details.net_yield.gold,
                forecast.city_income() + forecast.project_income()
            );
            assert_eq!(state, before);
        }
    }
}

#[test]
fn inspection_rejects_foreign_missing_and_obsolete_city_requests() {
    let map = map();
    let actor = player();
    let id = CityId::new("capital").expect("city");
    let city = inspected_city(&id, &actor);
    let state = state(&map, &actor, city, [], BTreeMap::new());
    let foreign = PlayerId::new("foreign").expect("player");
    for (recipient, revision, city_id, rejection) in [
        (&actor, 8, id.clone(), CommandRejectionCode::StaleRevision),
        (
            &foreign,
            9,
            id.clone(),
            CommandRejectionCode::CityNotControlled,
        ),
        (
            &actor,
            9,
            CityId::new("missing").expect("city"),
            CommandRejectionCode::CityNotFound,
        ),
    ] {
        assert_eq!(
            GameEngine::city_economy_details(
                &state,
                EngineContext::canonical(recipient, &map, RulesetDefinition::standard()),
                CityYieldQuery::new(revision, &city_id)
            ),
            Err(EconomyQueryError::Rejected(rejection))
        );
    }
}

#[test]
fn city_cohesion_uses_the_same_disconnected_charge_as_empire_forecast() {
    let map = map();
    let actor = player();
    let core_id = CityId::new("core").expect("city");
    let frontier_id = CityId::new("frontier").expect("city");
    let core = City::new(core_id.clone(), actor.clone(), HexCoord::new(0, 0), []);
    let frontier = City::new(
        frontier_id.clone(),
        actor.clone(),
        HexCoord::new(3, 3),
        [HexCoord::new(0, 4)],
    );
    let state = state_with(
        &map,
        &actor,
        vec![core, frontier],
        vec![],
        [],
        BTreeMap::new(),
    );
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let details =
        GameEngine::city_economy_details(&state, context, CityYieldQuery::new(9, &frontier_id))
            .expect("frontier details");
    assert_eq!(details.cohesion.core_city_id, core_id);
    assert!(!details.cohesion.connected);
    assert!(details.cohesion.cost > 0);
    let QueryResult::EconomyForecast(forecast) = GameEngine::query(
        &state,
        context,
        GameQuery::EconomyForecast(aonw_engine::EconomyForecastQuery::new(9)),
    )
    .expect("forecast") else {
        panic!("forecast")
    };
    assert_eq!(details.cohesion.cost, forecast.stability().cohesion_cost());
}

fn inspected_city(id: &CityId, actor: &PlayerId) -> City {
    City::builder(id.clone(), actor.clone(), "Capital", HexCoord::new(2, 2))
        .with_progression(2, 5, 6, 2)
        .with_controlled_hexes([HexCoord::new(3, 2), HexCoord::new(2, 1)])
        .with_buildings([
            CityBuildingType::Granary,
            CityBuildingType::WaterMill,
            CityBuildingType::Academy,
            CityBuildingType::University,
        ])
        .with_planning(Some(CitySpecializationType::Science), None)
        .build()
        .expect("city")
}

#[test]
fn conquered_cities_keep_the_settlement_core_selection_and_fallback() {
    let map = map();
    let actor = player();
    let previous_owner = PlayerId::new("previous-owner").expect("player");
    let city = |name: &str, coordinate, founder| {
        City::builder(
            CityId::new(name).expect("city"),
            actor.clone(),
            name,
            coordinate,
        )
        .with_founding_owner(Some(founder))
        .build()
        .expect("city")
    };
    let captured = city("a-captured", HexCoord::new(0, 0), previous_owner.clone());
    let native = city("z-native", HexCoord::new(3, 3), actor.clone());
    let other_captured = city("b-captured", HexCoord::new(3, 3), previous_owner.clone());
    let participants = [&actor, &previous_owner].map(|player| {
        Participant::try_new(
            player.clone(),
            player.as_str(),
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
    let turns = TurnLifecycle::try_new(
        &identity,
        BTreeMap::from([
            (actor.clone(), PlayerTurnState::Active),
            (previous_owner, PlayerTurnState::Active),
        ]),
        [actor.clone()],
        [],
        BTreeMap::new(),
        [],
        [],
        None,
    )
    .expect("turns");
    for (other, expected) in [(native, "z-native"), (other_captured, "a-captured")] {
        let state = GameState::builder(
            StateRevision::new(9),
            4,
            map.bounds(),
            UnitOccupancyPolicy::Exclusive,
            [],
        )
        .with_cities([captured.clone(), other])
        .with_match_lifecycle(MatchLifecycle::new(identity.clone(), turns.clone()))
        .try_build()
        .expect("state");
        let details = GameEngine::city_economy_details(
            &state,
            EngineContext::canonical(&actor, &map, RulesetDefinition::standard()),
            CityYieldQuery::new(9, captured.id()),
        )
        .expect("captured city inspection");
        assert_eq!(
            details.cohesion.core_city_id,
            CityId::new(expected).unwrap()
        );
    }
}

fn with_stability(state: GameState, actor: &PlayerId, value: i64) -> GameState {
    let economy = EconomyState::try_new(
        state.match_lifecycle().identity(),
        state.bounds(),
        BTreeMap::new(),
        BTreeMap::new(),
        BTreeMap::from([(actor.clone(), value)]),
        BTreeMap::new(),
        InitialResourceDistribution::default(),
    )
    .expect("economy");
    let update = ProductionStateUpdate {
        revision: state.revision(),
        units: state.units().to_vec(),
        cities: state.cities().to_vec(),
        economy,
        knowledge: KnowledgeState::new(state.research().clone(), state.wonder_registry().clone()),
        fog_of_war: state.fog_of_war().clone(),
        diplomacy: state.diplomacy().clone(),
    };
    state.into_after_production(update).expect("state")
}

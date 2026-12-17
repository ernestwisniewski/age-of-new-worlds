use super::*;
use aonw_content::{MapDocument, ScenarioDefinition};
use aonw_domain::{MovementUnits, Unit};
use aonw_engine::{
    HexInspectionQuery, PlayerCommand, SelectWorkerImprovementCommand, WorkerOptionsQuery,
};

fn starter() -> (MapDefinition, InitialResourceDistribution) {
    let assets = std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("../../../clients/aonw_flutter/assets");
    let document = MapDocument::from_json(
        &std::fs::read(assets.join("maps/aonw2_starter/map.json")).expect("map"),
    )
    .expect("Starter map");
    let map = document.map();
    let rules = RulesetDefinition::standard();
    let scenario = ScenarioDefinition::from_json(
        &std::fs::read(assets.join("scenarios/aonw2_local_duel.json")).expect("scenario"),
        map,
        rules,
    )
    .expect("Starter scenario");
    let initial = scenario.bootstrap(map, rules).expect("initial state");
    (
        map.clone(),
        initial.economy().initial_resource_distribution().clone(),
    )
}

#[test]
fn worked_starter_bonus_matches_inspection_and_luxury_counts_for_stability() {
    let (map, distribution) = starter();
    let actor = player("player-1");
    let sheep = HexCoord::new(1, 2);
    let sugar = HexCoord::new(1, 4);
    let id = city_id("capital");
    let city = City::builder(id.clone(), actor.clone(), "Capital", HexCoord::new(1, 3))
        .with_progression(1, 0, 6, 2)
        .with_controlled_hexes([sheep, sugar])
        .build()
        .expect("city");
    let state = state_with_resource_parts(
        &map,
        vec![],
        vec![city],
        InteractionState::default(),
        InfrastructureState::default(),
        vec![],
        distribution,
        ResearchState::default(),
    );
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let inspected = GameEngine::inspect_hex(&state, context, HexInspectionQuery::new(9, sheep))
        .expect("sheep inspection");
    assert_eq!(inspected.resources, [MapResourceType::Sheep]);
    let QueryResult::CityYield(output) = GameEngine::query(
        &state,
        context,
        GameQuery::CityYield(CityYieldQuery::new(9, &id)),
    )
    .expect("city yield") else {
        panic!("expected city yield")
    };
    let worked = output
        .contributions()
        .iter()
        .find(|row| row.coordinate() == sheep)
        .expect("auto-worked sheep");
    assert_eq!(worked.value(), inspected.yield_value);
    let QueryResult::EconomyForecast(forecast) = GameEngine::query(
        &state,
        context,
        GameQuery::EconomyForecast(EconomyForecastQuery::new(9)),
    )
    .expect("economy forecast") else {
        panic!("expected forecast")
    };
    assert_eq!(forecast.stability().luxury_sources(), 1, "sugar");
}

#[test]
fn starter_oil_well_is_offered_and_can_be_built_only_after_combustion() {
    let (map, distribution) = starter();
    let actor = player("player-1");
    let target = HexCoord::new(3, 0);
    assert!(map.tile_at(target).unwrap().resources().is_empty());
    let id = support::unit_id("worker");
    let worker = Unit::builder(
        id.clone(),
        actor.clone(),
        UnitKind::Worker,
        "Worker",
        target,
        MovementUnits::new(10),
    )
    .with_worker_build_charges(2)
    .build()
    .expect("worker");
    let city = City::builder(
        city_id("capital"),
        actor.clone(),
        "Capital",
        HexCoord::new(2, 1),
    )
    .with_controlled_hexes([target])
    .build()
    .expect("city");
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    for unlocked in [false, true] {
        let techs = unlocked.then_some(TechnologyId::Combustion);
        let research = ResearchState::try_new([(
            actor.clone(),
            PlayerResearchState::try_new(techs, None, [], 0).expect("technology"),
        )])
        .expect("research");
        let state = state_with_resource_parts(
            &map,
            vec![worker.clone()],
            vec![city.clone()],
            InteractionState::default(),
            InfrastructureState::default(),
            vec![],
            distribution.clone(),
            research,
        );
        let QueryResult::WorkerOptions(options) = GameEngine::query(
            &state,
            context,
            GameQuery::WorkerOptions(WorkerOptionsQuery::new(9, &id)),
        )
        .expect("worker options") else {
            panic!("expected worker options")
        };
        let well = FieldImprovementKind::OilWell;
        assert_eq!(
            options
                .improvements()
                .iter()
                .any(|option| option.kind() == well),
            unlocked
        );
        let selected = GameEngine::apply_player_owned(
            state,
            context,
            PlayerCommand::SelectWorkerImprovement(SelectWorkerImprovementCommand::new(
                9, &id, well,
            )),
        )
        .expect("select improvement");
        assert_eq!(selected.is_accepted(), unlocked);
    }
}

#[test]
fn repeated_authored_and_placed_wheat_is_counted_once() {
    let map = economy_map();
    let actor = player("player-1");
    let target = HexCoord::new(1, 0);
    let id = city_id("capital");
    let city = City::builder(id.clone(), actor.clone(), "Capital", HexCoord::new(0, 0))
        .with_controlled_hexes([target])
        .build()
        .expect("city");
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let total = |distribution| {
        let state = state_with_resource_parts(
            &map,
            vec![],
            vec![city.clone()],
            InteractionState::default(),
            InfrastructureState::default(),
            vec![],
            distribution,
            ResearchState::default(),
        );
        let QueryResult::CityYield(output) = GameEngine::query(
            &state,
            context,
            GameQuery::CityYield(CityYieldQuery::new(9, &id)),
        )
        .expect("city yield") else {
            panic!("expected city yield")
        };
        output.total()
    };
    let repeated = InitialResourceDistribution::try_new(
        1,
        [InitialResourcePlacement::new(target, ResourceType::Wheat)],
    )
    .expect("distribution");
    assert_eq!(
        total(repeated),
        total(InitialResourceDistribution::default())
    );
}

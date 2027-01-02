use super::*;
use aonw_engine::{PlayerCommand, UnitActionCommand, UnitActionOptionsQuery};

const WORKED: HexCoord = HexCoord::new(1, 0);
const PASSIVE: HexCoord = HexCoord::new(2, 0);

fn capital() -> City {
    City::builder(
        city_id("city-1"),
        player("player-1"),
        "Capital",
        HexCoord::new(0, 0),
    )
    .with_progression(1, 0, 6, 2)
    .with_controlled_hexes([WORKED, PASSIVE])
    .with_worked_hexes([WORKED])
    .build()
    .unwrap()
}

#[test]
fn a_damaged_farm_retains_terrain_yield_but_no_worker_or_passive_bonus() {
    let actor = player("player-1");
    let city = capital();
    let map = economy_map();
    let ctx = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let worker = unit("worker-1", &actor, UnitKind::Worker, WORKED).after_worker_assigned(WORKED);
    let farm = FieldImprovement::new(WORKED, FieldImprovementKind::Farm, None).with_pillaged(true);
    let mine = FieldImprovement::new(PASSIVE, FieldImprovementKind::Mine, None).with_pillaged(true);
    let sites = InfrastructureState::try_new([farm, mine], TransportNetwork::default()).unwrap();
    let state = state_with_economy_parts(
        &map,
        vec![worker],
        vec![city.clone()],
        InteractionState::default(),
        sites,
        vec![],
    );
    let QueryResult::CityYield(output) = GameEngine::query(
        &state,
        ctx,
        GameQuery::CityYield(CityYieldQuery::new(9, city.id())),
    )
    .unwrap() else {
        panic!("city yield")
    };
    assert_eq!(
        output
            .contributions()
            .iter()
            .map(|value| (value.kind(), value.value()))
            .collect::<Vec<_>>(),
        [
            (
                CityYieldContributionKind::Center,
                YieldValue::new(2, 1, 0, 0)
            ),
            (
                CityYieldContributionKind::Population,
                YieldValue::new(5, 0, 0, 0)
            )
        ]
    );
}

#[test]
fn repairs_resume_revealed_extraction_without_backfilling_lost_stock() {
    let map = resource_map();
    let actor = player("player-1");
    let ctx = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let known = ResearchState::try_new([(
        actor.clone(),
        PlayerResearchState::try_new(
            [TechnologyId::Combustion, TechnologyId::Flight],
            None,
            [],
            0,
        )
        .unwrap(),
    )])
    .unwrap();
    let deposits = InitialResourceDistribution::try_new(
        17,
        [InitialResourcePlacement::new(
            PASSIVE,
            ResourceType::Aluminium,
        )],
    )
    .unwrap();
    for (hex, kind, resource) in [
        (WORKED, FieldImprovementKind::OilWell, ResourceType::Oil),
        (
            PASSIVE,
            FieldImprovementKind::BauxiteMine,
            ResourceType::Aluminium,
        ),
    ] {
        for revealed in [false, true] {
            let crew = unit("crew", &actor, UnitKind::Worker, hex);
            let id = crew.id().clone();
            let site = FieldImprovement::new(hex, kind, None).with_pillaged(true);
            let infrastructure =
                InfrastructureState::try_new([site], TransportNetwork::default()).unwrap();
            let state = state_with_resource_parts(
                &map,
                vec![crew],
                vec![capital()],
                InteractionState::default(),
                infrastructure,
                vec![],
                deposits.clone(),
                if revealed {
                    known.clone()
                } else {
                    ResearchState::default()
                },
            );
            let projection = |world: &aonw_domain::GameState| {
                let query = StrategicResourceProjectionQuery::new(world.revision().get());
                let QueryResult::StrategicResourceProjection(output) =
                    GameEngine::query(world, ctx, GameQuery::StrategicResourceProjection(query))
                        .unwrap()
                else {
                    panic!("resource output")
                };
                output
            };
            assert!(projection(&state).sources().is_empty());
            let options =
                GameEngine::unit_action_options(&state, ctx, UnitActionOptionsQuery::new(9, &id))
                    .unwrap();
            assert!(options.can_repair_improvement);
            let offer = options.improvement_impact.unwrap();
            assert_eq!(offer.resource, revealed.then_some(resource));
            assert_eq!(offer.amount_per_turn, u32::from(revealed));
            let command = PlayerCommand::RepairImprovement(UnitActionCommand::new(9, &id));
            let transition = GameEngine::apply_player_owned(state.clone(), ctx, command).unwrap();
            assert!(transition.is_accepted());
            assert_eq!(state.economy(), transition.state().economy());
            let restored = projection(transition.state());
            assert_eq!(
                restored.output().get(&resource).copied(),
                revealed.then_some(1)
            );
            assert_eq!(restored.sources().len(), usize::from(revealed));
        }
    }
}

#[test]
fn improvement_repair_prioritizes_known_shortages_including_fuel_for_deployed_tanks() {
    use aonw_engine::WorkerOptionsQuery;

    let map = resource_map();
    let actor = player("player-1");
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    for (revealed, production, deployed) in [
        (false, true, true),
        (true, false, false),
        (true, true, false),
        (true, false, true),
    ] {
        let crew = unit("crew", &actor, UnitKind::Worker, WORKED);
        let id = crew.id().clone();
        let mut units = vec![crew];
        if deployed {
            units.push(unit("tank", &actor, UnitKind::Tank, PASSIVE));
        }
        let unlocks = revealed
            .then_some(TechnologyId::Combustion)
            .into_iter()
            .chain(production.then_some(TechnologyId::MassProduction));
        let research = ResearchState::try_new([(
            actor.clone(),
            PlayerResearchState::try_new(unlocks, None, [], 0).unwrap(),
        )])
        .unwrap();
        let site =
            FieldImprovement::new(WORKED, FieldImprovementKind::OilWell, None).with_pillaged(true);
        let state = state_with_resource_parts(
            &map,
            units,
            vec![capital()],
            InteractionState::default(),
            InfrastructureState::try_new([site], TransportNetwork::default()).unwrap(),
            vec![],
            InitialResourceDistribution::default(),
            research,
        );
        let query = WorkerOptionsQuery::new(9, &id);
        let QueryResult::WorkerOptions(options) =
            GameEngine::query(&state, context, GameQuery::WorkerOptions(query)).unwrap()
        else {
            panic!("worker options")
        };
        let [plan] = options.improvement_repair_plans() else {
            panic!("one well")
        };
        assert_eq!(plan.impact.resource, revealed.then_some(ResourceType::Oil));
        assert_eq!(plan.impact.amount_per_turn, u32::from(revealed));
        assert_eq!(plan.shortage, revealed && (production || deployed));
    }
}

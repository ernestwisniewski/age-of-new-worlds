use super::*;
use aonw_engine::CityWorkedHexOptionsQuery;

#[test]
fn automatic_field_selection_ranks_improved_yields_and_respects_manual_choices() {
    let grass = HexCoord::new(0, 0);
    let center = HexCoord::new(1, 0);
    let plains = HexCoord::new(2, 0);
    let grass_tile =
        TileDefinition::try_new_for_simulation(grass, vec![TerrainType::Grassland], vec![], 0)
            .expect("grassland");
    let map = support::map(3, 1).replacing_tile(grass_tile).expect("map");
    let actor = player("player-1");
    let id = city_id("capital");
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    // The archived selector scores grass at 200 and plains at 130, or 230 with a farm.
    // Leaving the farm idle still adds its rounded-up passive food bonus.
    for (farm, manual, worked, food, production) in [
        (false, None, grass, 4, 1),
        (true, Some(grass), grass, 5, 1),
        (true, None, plains, 4, 2),
    ] {
        let city = City::builder(id.clone(), actor.clone(), "Capital", center)
            .with_progression(1, 0, 6, 2)
            .with_controlled_hexes([grass, plains])
            .with_worked_hexes(manual)
            .build()
            .expect("city");
        let improvement = farm
            .then(|| FieldImprovement::new(plains, FieldImprovementKind::Farm, Some(id.clone())));
        let state = state_with_economy_parts(
            &map,
            vec![],
            vec![city],
            InteractionState::default(),
            InfrastructureState::try_new(improvement, TransportNetwork::default()).expect("farm"),
            vec![],
        );
        let QueryResult::CityWorkedHexOptions(options) = GameEngine::query(
            &state,
            context,
            GameQuery::CityWorkedHexOptions(CityWorkedHexOptionsQuery::new(9, &id)),
        )
        .expect("fields") else {
            panic!("expected fields")
        };
        assert_eq!(options.selected_hexes(), manual.as_slice());
        assert_eq!(
            options.effective_hexes(),
            [worked],
            "farm={farm}, manual={manual:?}"
        );
        let QueryResult::CityYield(output) = GameEngine::query(
            &state,
            context,
            GameQuery::CityYield(CityYieldQuery::new(9, &id)),
        )
        .expect("output") else {
            panic!("expected city yield")
        };
        assert_eq!(output.total(), YieldValue::new(food, production, 0, 0));
    }
}

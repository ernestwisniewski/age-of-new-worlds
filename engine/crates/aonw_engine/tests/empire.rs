//! Own-empire inspection reconciles with existing authoritative city and unit queries.
use aonw_content::RulesetDefinition;
use aonw_domain::{
    ArtifactId, City, CityBuildingType, CityProductionQueue, CityProductionTarget, CityProjectType,
    FogOfWarState, GameState, HexCoord, InfrastructureState, InteractionState, PlayerFogState,
    StrategicResourceStockpile, UnitKind, WorldArtifact, WorldArtifactLocation, WorldArtifactType,
};
use aonw_engine::{
    CityYieldQuery, EmpireOverviewQuery, EmpireQueryError, EmpireStatistics, EngineContext,
    GameEngine, PendingTurnAction, PendingTurnActionsQuery, UnitWorkState,
};

#[path = "city/support.rs"]
#[allow(dead_code)]
mod support;
use support::{city_id, map, player, state_with_economy_parts, unit};

#[test]
fn overview_counts_only_owned_entities_and_reuses_city_settlement() {
    let map = map(12, 5);
    let world = world(&map);
    let before = world.clone();
    let actor = player("p1");
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let result = GameEngine::empire_overview(&world, context, EmpireOverviewQuery::new(9)).unwrap();
    assert_eq!(
        result.statistics,
        EmpireStatistics {
            units: 3,
            ready_units: 1,
            ordered_units: 1,
            waiting_units: 1,
            cities: 2,
            population: 3,
            buildings: 2,
            territory_hexes: 4,
            producing_cities: 1,
            stored_artifacts: 1,
        }
    );
    assert_eq!(
        result
            .cities
            .iter()
            .map(|c| c.city_id.as_str())
            .collect::<Vec<_>>(),
        world
            .cities()
            .iter()
            .filter(|c| c.owner_player_id() == &actor)
            .map(|c| c.id().as_str())
            .collect::<Vec<_>>()
    );
    for city in &result.cities {
        let economy = GameEngine::city_economy_details(
            &world,
            context,
            CityYieldQuery::new(9, &city.city_id),
        )
        .unwrap();
        assert_eq!(city.food, economy.growth.food_deposit);
        assert_eq!(city.production, economy.net_yield.production);
        assert_eq!(city.gold, economy.net_yield.gold);
        assert_eq!(city.defense, economy.net_yield.defense);
        assert_eq!(city.science, economy.science.total);
    }
    let pending =
        GameEngine::pending_turn_actions(&world, context, PendingTurnActionsQuery::new(9)).unwrap();
    let attention = pending
        .actions
        .iter()
        .filter_map(|a| match a {
            PendingTurnAction::Unit { unit_id, .. } => Some(unit_id),
            _ => None,
        })
        .collect::<Vec<_>>();
    assert_eq!(
        attention,
        result
            .units
            .iter()
            .filter(|u| u.work == UnitWorkState::Ready)
            .map(|u| &u.unit_id)
            .collect::<Vec<_>>()
    );
    assert_eq!(world, before);
    let rival = player("p2");
    let rival_view = GameEngine::empire_overview(
        &world,
        EngineContext::canonical(&rival, &map, RulesetDefinition::standard()),
        EmpireOverviewQuery::new(9),
    )
    .unwrap();
    assert_eq!(rival_view.statistics.cities, 1);
    assert_eq!(rival_view.statistics.population, 5);
    assert_eq!(rival_view.statistics.units, 1);
    assert_eq!(rival_view.cities[0].city_id.as_str(), "rival");
}

#[test]
fn fog_cannot_reveal_foreign_entities_or_remove_own_statistics() {
    let map = map(12, 5);
    let original = world(&map);
    let actor = player("p1");
    let hidden = GameState::builder(
        original.revision(),
        original.turn(),
        original.bounds(),
        original.occupancy_policy(),
        original.units().iter().cloned(),
    )
    .with_cities(original.cities().iter().cloned())
    .with_artifacts(original.artifacts().iter().cloned())
    .with_economy(original.economy().clone())
    .with_match_lifecycle(original.match_lifecycle().clone())
    .with_fog_of_war(
        FogOfWarState::try_new([
            PlayerFogState::new(actor.clone(), [], []),
            PlayerFogState::new(player("p2"), [], []),
        ])
        .unwrap(),
    )
    .try_build()
    .unwrap();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    assert_eq!(
        GameEngine::empire_overview(&original, context, EmpireOverviewQuery::new(9)),
        GameEngine::empire_overview(&hidden, context, EmpireOverviewQuery::new(9))
    );
}

#[test]
fn empty_empire_remains_inspectable_and_invalid_contexts_are_rejected() {
    let map = map(12, 5);
    let initial = world(&map);
    let empty = GameState::builder(
        initial.revision(),
        initial.turn(),
        initial.bounds(),
        initial.occupancy_policy(),
        [],
    )
    .with_match_lifecycle(initial.match_lifecycle().clone())
    .with_economy(initial.economy().clone())
    .try_build()
    .unwrap();
    let actor = player("p1");
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let result = GameEngine::empire_overview(&empty, context, EmpireOverviewQuery::new(9)).unwrap();
    assert_eq!(result.statistics, EmpireStatistics::default());
    assert!(result.units.is_empty() && result.cities.is_empty());
    assert_eq!(
        GameEngine::empire_overview(&initial, context, EmpireOverviewQuery::new(8)),
        Err(EmpireQueryError::StaleRevision)
    );
    let unknown = player("outsider");
    assert_eq!(
        GameEngine::empire_overview(
            &initial,
            EngineContext::canonical(&unknown, &map, RulesetDefinition::standard()),
            EmpireOverviewQuery::new(9)
        ),
        Err(EmpireQueryError::PlayerNotInMatch)
    );
}

fn world(map: &aonw_content::MapDefinition) -> GameState {
    let actor = player("p1");
    let rival = player("p2");
    let cities = [
        ("outpost", &actor, 2, 0),
        ("capital", &actor, 1, 4),
        ("rival", &rival, 5, 8),
    ]
    .into_iter()
    .map(|(id, owner, population, col)| {
        City::builder(city_id(id), owner.clone(), id, HexCoord::new(col, 0))
            .with_progression(population, 0, 6, 2)
            .with_controlled_hexes([HexCoord::new(col + 1, 0)])
            .with_buildings([CityBuildingType::Granary])
            .with_production(
                (id == "outpost").then(|| {
                    CityProductionQueue::try_new(
                        CityProductionTarget::Project(CityProjectType::Wealth),
                        0,
                        StrategicResourceStockpile::default(),
                    )
                    .unwrap()
                }),
                0,
            )
            .build()
            .unwrap()
    })
    .collect();
    state_with_economy_parts(
        map,
        vec![
            unit("ready", &actor, UnitKind::Warrior, HexCoord::new(0, 4)),
            unit("ordered", &actor, UnitKind::Warrior, HexCoord::new(1, 4)).after_fortify(),
            unit("waiting", &actor, UnitKind::Worker, HexCoord::new(2, 4)).after_skip_turn(),
            unit("foreign", &rival, UnitKind::Worker, HexCoord::new(8, 4)),
        ],
        cities,
        InteractionState::default(),
        InfrastructureState::default(),
        vec![
            WorldArtifact::new(
                ArtifactId::new("own").unwrap(),
                WorldArtifactType::AstronomersTablets,
                WorldArtifactLocation::Stored(city_id("capital")),
            ),
            WorldArtifact::new(
                ArtifactId::new("foreign").unwrap(),
                WorldArtifactType::TempleReliquary,
                WorldArtifactLocation::Stored(city_id("rival")),
            ),
        ],
    )
}

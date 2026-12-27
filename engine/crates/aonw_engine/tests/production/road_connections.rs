use super::*;
use aonw_domain::{TransportCondition, TransportNetwork, TransportSegment};
use aonw_engine::{
    CityEconomySourceKind, CityYieldQuery, EconomyForecastQuery, ProductionDetailsQuery,
    ProductionTargetEffects, TurnCommand,
};

#[test]
fn connected_cities_earn_one_flat_gold_each_in_both_turn_modes() {
    let map = map();
    let actor = player();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    for mode in [GameMode::HotSeat, GameMode::Multiplayer] {
        let mut totals = Vec::new();
        for condition in [
            TransportCondition::Pillaged,
            TransportCondition::Operational,
        ] {
            let state = empire(&map, mode, condition, 3, 0);
            let QueryResult::EconomyForecast(forecast) = GameEngine::query(
                &state,
                context,
                GameQuery::EconomyForecast(EconomyForecastQuery::new(9)),
            )
            .expect("forecast") else {
                panic!("economy forecast")
            };
            let mut city_income = 0;
            for city in state.cities() {
                let details = GameEngine::city_economy_details(
                    &state,
                    context,
                    CityYieldQuery::new(9, city.id()),
                )
                .expect("city");
                let roads = details
                    .sources
                    .iter()
                    .filter(|row| row.kind == CityEconomySourceKind::RoadConnection)
                    .map(|row| (row.count, row.value.gold))
                    .collect::<Vec<_>>();
                match condition {
                    TransportCondition::Operational => assert_eq!(roads, [(1, 1)]),
                    TransportCondition::Pillaged => assert_eq!(roads, [(0, 0)]),
                }
                let gold = details.net_yield.gold;
                assert_eq!(
                    details
                        .sources
                        .iter()
                        .map(|row| row.value.gold)
                        .sum::<i64>(),
                    gold
                );
                city_income += gold;
                let building = GameEngine::production_details(
                    &state,
                    context,
                    ProductionDetailsQuery::new(
                        9,
                        city.id(),
                        CityProductionTarget::Building(CityBuildingType::Granary),
                    ),
                )
                .expect("building");
                let ProductionTargetEffects::Building(effect) = building.effects else {
                    panic!("granary")
                };
                assert_eq!(effect.current.gold, gold);
                assert_eq!(effect.completed.gold, gold);
            }
            assert_eq!(forecast.city_income(), city_income);
            let turn = TurnCommand::new(9, &actor);
            let command = match mode {
                GameMode::HotSeat => PlayerCommand::EndTurn(turn),
                GameMode::Multiplayer => PlayerCommand::SubmitTurn(turn),
            };
            let result = GameEngine::apply_player_owned(state, context, command).expect("turn");
            assert!(result.is_accepted());
            let gold = result.state().economy().player_gold()[&actor];
            assert_eq!(gold, forecast.treasury() + forecast.net_per_turn());
            totals.push(gold);
        }
        assert_eq!(totals[1] - totals[0], 2);
    }
}

#[test]
fn a_link_can_unlock_unit_production_without_exceeding_the_map_limit() {
    let map = map();
    let actor = player();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    // Each city contributes three residents, no food surplus and at most
    // one point of road supply. This map permits twelve supply in total.
    for (condition, population, active, expected_capacity) in [
        (TransportCondition::Pillaged, 3, 6, 6),
        (TransportCondition::Operational, 3, 6, 8),
        (TransportCondition::Operational, 3, 8, 8),
        (TransportCondition::Operational, 6, 12, 12),
    ] {
        let state = empire(&map, GameMode::Multiplayer, condition, population, active);
        let id = state.cities()[0].id().clone();
        let target = CityProductionTarget::Unit(UnitKind::Warrior);
        let details = GameEngine::production_details(
            &state,
            context,
            ProductionDetailsQuery::new(9, &id, target),
        )
        .expect("warrior");
        let ProductionTargetEffects::Unit(unit) = details.effects else {
            panic!("unit")
        };
        assert_eq!(unit.supply_capacity, expected_capacity);
        assert_eq!(unit.supply_used_without_city_queue, i64::from(active));
        let rejection = (i64::from(active) == expected_capacity)
            .then_some(CommandRejectionCode::UnitSupplyLimitReached);
        assert_eq!(details.option.rejection(), rejection);
        let QueryResult::ProductionOptions(options) = GameEngine::query(
            &state,
            context,
            GameQuery::ProductionOptions(ProductionOptionsQuery::new(9, &id)),
        )
        .expect("catalog") else {
            panic!("production options")
        };
        let warrior = options
            .units()
            .iter()
            .find(|item| item.option().target() == target)
            .expect("warrior");
        assert_eq!(warrior.option(), details.option);
        let started = GameEngine::apply_player_owned(
            state,
            context,
            PlayerCommand::StartUnitProduction(StartUnitProductionCommand::new(
                9,
                &id,
                UnitKind::Warrior,
                None,
            )),
        )
        .expect("production");
        assert_eq!(
            started.rejection().map(aonw_engine::DomainRejection::code),
            rejection
        );
    }
}

fn empire(
    map: &MapDefinition,
    mode: GameMode,
    bridge: TransportCondition,
    population: i64,
    active: i32,
) -> GameState {
    let actor = player();
    let participant = Participant::try_new(
        actor.clone(),
        "Player",
        0xff00_0000,
        PlayerCountry::Poland,
        PlayerKind::Human,
        None,
    )
    .expect("participant");
    let identity =
        MatchIdentity::try_new(MatchRules::default(), [participant], mode).expect("identity");
    let lifecycle = TurnLifecycle::try_new(
        &identity,
        BTreeMap::from([(actor.clone(), PlayerTurnState::Active)]),
        [actor.clone()],
        [],
        BTreeMap::new(),
        [],
        [],
        None,
    )
    .expect("lifecycle");
    let cities = [("west", 0), ("east", 4)].map(|(name, col)| {
        City::builder(
            CityId::new(name).expect("id"),
            actor.clone(),
            name,
            HexCoord::new(col, 2),
        )
        .with_progression(population, 0, 6, 2)
        .build()
        .expect("city")
    });
    let roads = TransportNetwork::try_new((1..=3).map(|col| {
        TransportSegment::road(
            HexCoord::new(col, 2),
            if col == 2 {
                bridge
            } else {
                TransportCondition::Operational
            },
            actor.clone(),
            None,
        )
    }))
    .expect("roads");
    let units = (0..active).map(|n| {
        Unit::builder(
            UnitId::new(format!("warrior-{n}")).expect("unit id"),
            actor.clone(),
            UnitKind::Warrior,
            "Warrior",
            HexCoord::new(n % 5, n / 5),
            MovementUnits::ZERO,
        )
        .build()
        .expect("unit")
    });
    let economy = EconomyState::try_new(
        &identity,
        map.bounds(),
        BTreeMap::from([(actor.clone(), 20)]),
        BTreeMap::new(),
        BTreeMap::from([(actor.clone(), -100)]),
        BTreeMap::new(),
        InitialResourceDistribution::default(),
    )
    .expect("economy");
    GameState::builder(
        StateRevision::new(9),
        4,
        map.bounds(),
        RulesetDefinition::standard().occupancy_policy(),
        units,
    )
    .with_cities(cities)
    .with_economy(economy)
    .with_match_lifecycle(MatchLifecycle::new(identity, lifecycle))
    .with_transport_network(roads)
    .try_build()
    .expect("state")
}

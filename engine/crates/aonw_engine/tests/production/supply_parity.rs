use super::*;
use aonw_domain::CityBuilder;
use aonw_engine::{DomainRejection, ProductionDetailsQuery, ProductionTargetEffects};

#[test]
fn three_residents_working_three_plains_support_five_warriors() {
    // The center and three plains produce five food. Three residents consume three.
    let city = capital_with_plains().build().expect("capital");
    assert_warrior_supply(vec![city.clone()], 4, [], 5, 4);
    assert_warrior_supply(vec![city], 5, [], 5, 5);
}

#[test]
fn one_remaining_supply_point_allows_a_warrior_but_not_another_catapult() {
    let map = map();
    let actor = player();
    let id = CityId::new("capital").expect("city");
    let city = City::new(id.clone(), actor.clone(), HexCoord::new(2, 2), []);
    let catapult = Unit::builder(
        UnitId::new("siege").expect("unit"),
        actor.clone(),
        UnitKind::Catapult,
        "Catapult",
        HexCoord::new(0, 0),
        MovementUnits::ZERO,
    )
    .build()
    .expect("catapult");
    let state = state_with(
        &map,
        &actor,
        vec![city],
        vec![catapult],
        [TechnologyId::Siegecraft],
        BTreeMap::new(),
    );
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let blocked = Some(CommandRejectionCode::UnitSupplyLimitReached);
    for (kind, cost, rejection) in [
        (UnitKind::Warrior, 1, None),
        (UnitKind::Catapult, 2, blocked),
    ] {
        let target = CityProductionTarget::Unit(kind);
        let details = GameEngine::production_details(
            &state,
            context,
            ProductionDetailsQuery::new(9, &id, target),
        )
        .expect("details");
        let ProductionTargetEffects::Unit(unit) = details.effects else {
            panic!("unit")
        };
        assert_eq!(unit.supply_capacity, 3);
        assert_eq!(unit.supply_used_without_city_queue, 2);
        assert_eq!(unit.supply_cost, cost);
        assert_eq!(details.option.rejection(), rejection);
        let result = GameEngine::apply_player_owned(
            state.clone(),
            context,
            PlayerCommand::StartUnitProduction(StartUnitProductionCommand::new(9, &id, kind, None)),
        )
        .expect("start production");
        assert_eq!(result.rejection().map(DomainRejection::code), rejection);
    }
}

#[test]
fn flat_food_bonuses_increase_supply_but_storage_and_defense_do_not() {
    let granary = capital_with_plains()
        .with_buildings([CityBuildingType::Granary])
        .build()
        .expect("granary city");
    assert_warrior_supply(vec![granary], 6, [], 7, 6);

    // Growth and the granary add two food each. The storehouse scales only the
    // deposit (six to seven). Strategy increases the warrior's defense.
    let growth = capital_with_plains()
        .with_buildings([CityBuildingType::Granary, CityBuildingType::Storehouse])
        .with_planning(Some(CitySpecializationType::Growth), None)
        .build()
        .expect("growth city");
    assert_warrior_supply(vec![growth.clone()], 8, [], 9, 8);
    assert_warrior_supply(vec![growth], 9, [TechnologyId::Strategy], 9, 9);
}

#[test]
fn hanging_gardens_food_is_excluded_from_the_archived_supply_budget() {
    let city = capital_with_plains()
        .with_wonders([WonderType::HangingGardens])
        .build()
        .expect("wonder city");
    assert_warrior_supply(vec![city], 5, [], 5, 5);
}

#[test]
fn food_deficits_preserve_population_supply_and_only_the_other_queue_counts() {
    // Each center produces two food for three residents, contributing three supply.
    let queued_city = |name, center| {
        let queue = CityProductionQueue::try_new(
            CityProductionTarget::Unit(UnitKind::Worker),
            1,
            StrategicResourceStockpile::default(),
        )
        .expect("worker queue");
        City::new(CityId::new(name).expect("id"), player(), center, [])
            .try_with_production(Some(queue), 0)
            .expect("queued city")
    };
    let cities = vec![
        queued_city("capital", HexCoord::new(2, 2)),
        queued_city("second", HexCoord::new(4, 4)),
    ];
    assert_warrior_supply(cities.clone(), 4, [], 6, 5);
    assert_warrior_supply(cities, 5, [], 6, 6);
}

#[test]
fn the_map_limit_applies_to_the_sum_of_city_contributions() {
    let city = |name, center| {
        City::builder(CityId::new(name).expect("id"), player(), name, center)
            .with_progression(7, 0, 6, 2)
            .build()
            .expect("city")
    };
    let cities = vec![
        city("capital", HexCoord::new(2, 2)),
        city("second", HexCoord::new(4, 4)),
    ];
    assert_warrior_supply(cities.clone(), 11, [], 12, 11);
    assert_warrior_supply(cities, 12, [], 12, 12);
}

fn capital_with_plains() -> CityBuilder {
    City::builder(
        CityId::new("capital").expect("id"),
        player(),
        "Capital",
        HexCoord::new(2, 2),
    )
    .with_progression(3, 0, 6, 2)
    .with_controlled_hexes([
        HexCoord::new(3, 2),
        HexCoord::new(2, 1),
        HexCoord::new(1, 2),
    ])
}

fn assert_warrior_supply(
    cities: Vec<City>,
    active: i32,
    unlocked: impl IntoIterator<Item = TechnologyId>,
    capacity: i64,
    used: i64,
) {
    let map = map();
    let actor = player();
    let id = cities[0].id().clone();
    let units = (0..active)
        .map(|index| {
            Unit::builder(
                UnitId::new(format!("warrior-{index}")).expect("unit id"),
                actor.clone(),
                UnitKind::Warrior,
                format!("Warrior {index}"),
                HexCoord::new(index % 5, index / 5),
                MovementUnits::ZERO,
            )
            .build()
            .expect("warrior")
        })
        .collect();
    let state = state_with(&map, &actor, cities, units, unlocked, BTreeMap::new());
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let target = CityProductionTarget::Unit(UnitKind::Warrior);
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
        .expect("warrior in catalog")
        .option();
    let expected = (used >= capacity).then_some(CommandRejectionCode::UnitSupplyLimitReached);
    assert_eq!(warrior.rejection(), expected);

    let details = GameEngine::production_details(
        &state,
        context,
        ProductionDetailsQuery::new(9, &id, target),
    )
    .expect("details");
    assert_eq!(details.option, warrior);
    let ProductionTargetEffects::Unit(unit) = details.effects else {
        panic!("unit")
    };
    assert_eq!(unit.supply_capacity, capacity);
    assert_eq!(unit.supply_used_without_city_queue, used);
    assert_eq!(unit.supply_cost, 1);

    let result = GameEngine::apply_player_owned(
        state,
        context,
        PlayerCommand::StartUnitProduction(StartUnitProductionCommand::new(
            9,
            &id,
            UnitKind::Warrior,
            None,
        )),
    )
    .expect("start production");
    assert_eq!(result.rejection().map(DomainRejection::code), expected);
    if expected.is_none() {
        let queue = result
            .state()
            .city(&id)
            .expect("capital")
            .production_queue()
            .expect("warrior queued");
        assert_eq!(queue.target(), target);
    } else {
        assert_eq!(result.revision().get(), 9);
    }
}

use aonw_ai::{AiDifficulty, AiPersona, AiProfile, PlannedCommand, StrategicAssessment};
use aonw_domain::{
    ArmyTroop, City, CityId, CityProductionQueue, CityProductionTarget, HexCoord, MovementUnits,
    PlayerId, StrategicResourceStockpile, TroopKind, Unit, UnitId, UnitKind,
};
use aonw_local_runtime::{LocalRuntime, OpenSession, ProductionCommandRequest};

use super::{World, actor_fog, city, profiles::profiled_plan, unit};

#[test]
fn a_worker_order_fills_the_last_vacancy_for_both_cities() {
    let world = World::new("ai-policy-hiring", 8, 4);
    let cities = [
        city("west", &world.actor, HexCoord::new(0, 0)),
        city("east", &world.actor, HexCoord::new(7, 0)),
    ];
    let units = [
        unit(
            "builder",
            &world.actor,
            UnitKind::Worker,
            HexCoord::new(2, 0),
        ),
        unit(
            "west-guard",
            &world.actor,
            UnitKind::Warrior,
            HexCoord::new(1, 0),
        ),
        unit(
            "east-guard",
            &world.actor,
            UnitKind::Warrior,
            HexCoord::new(6, 0),
        ),
    ];
    let mut runtime = open(world, units, cities);
    let plan = profiled_plan(&mut runtime, AiProfile::default());
    assert!(plan.assessment().empire().needs_worker());
    assert!(matches!(
        plan.command(),
        PlannedCommand::Production(ProductionCommandRequest::StartUnitProduction {
            unit: UnitKind::Worker,
            ..
        })
    ));
    assert!(
        plan.execute(&mut runtime)
            .expect("hire worker")
            .is_accepted()
    );

    let next = profiled_plan(&mut runtime, AiProfile::default());
    assert_eq!(next.assessment().empire().worker_count(), 1);
    assert!(!next.assessment().empire().needs_worker());
    assert!(matches!(
        next.command(),
        PlannedCommand::Production(ProductionCommandRequest::StartBuilding { .. })
    ));
}

#[test]
fn pressure_redirects_new_settler_orders_but_preserves_existing_ones() {
    // The expansive profile already wants a third city in the opening.
    let profile = AiProfile::new(AiDifficulty::Normal, AiPersona::Expansive);
    for (rival_col, queued, expected) in [
        (0, false, Some("east")),
        (7, false, Some("west")),
        (0, true, Some("west")),
        (0, false, None), // Both cities under pressure. Either may recruit.
    ] {
        let world = World::new("ai-policy-settler-orders", 8, 4);
        let west = if queued {
            recruiting_city("west", &world.actor, 0, UnitKind::Settler)
        } else {
            city("west", &world.actor, HexCoord::new(0, 0))
        };
        let east = city("east", &world.actor, HexCoord::new(7, 0));
        let units = [
            ("guard", &world.actor, 0, 0),
            ("reserve", &world.actor, 7, 0),
            ("rival", &world.foreign, rival_col, 2),
        ]
        .map(|(id, owner, col, row)| unit(id, owner, UnitKind::Warrior, HexCoord::new(col, row)));
        let second_rival = expected.is_none().then(|| {
            unit(
                "raider",
                &world.foreign,
                UnitKind::Warrior,
                HexCoord::new(7, 2),
            )
        });
        let mut runtime = open(world, units.into_iter().chain(second_rival), [west, east]);
        let idle_cities = if queued { 1 } else { 2 };
        for _ in 0..idle_cities {
            let plan = profiled_plan(&mut runtime, profile);
            assert!(
                plan.execute(&mut runtime)
                    .expect("production")
                    .is_accepted()
            );
        }
        let view = runtime.snapshot().expect("view");
        let mut recruiting = view.cities().iter().filter(|city| {
            city.owned_details()
                .expect("own city")
                .production_queue()
                .expect("production")
                .target()
                == CityProductionTarget::Unit(UnitKind::Settler)
        });
        let chosen = recruiting.next().expect("one settler order");
        if let Some(id) = expected {
            assert_eq!(
                chosen.id().as_str(),
                id,
                "rival_col={rival_col} queued={queued}"
            );
        }
        assert!(recruiting.next().is_none());
    }
}

#[test]
fn only_friendly_queues_cover_demand_and_never_raise_deployed_strength() {
    for kind in [UnitKind::Settler, UnitKind::Warrior] {
        let world = World::new("ai-policy-queue-ownership", 8, 4);
        let cities = [
            recruiting_city("west", &world.actor, 0, kind),
            recruiting_city("east", &world.foreign, 7, UnitKind::Worker),
        ];
        let runtime = open(world, [], cities);
        let view = runtime.snapshot().expect("view");
        let empire = StrategicAssessment::from_snapshot(&view, AiProfile::default()).empire();
        assert_eq!(empire.settler_count(), 0);
        assert_eq!(empire.military_count(), 0);
        assert!(empire.needs_worker());
        assert_eq!(empire.needs_settler(), kind != UnitKind::Settler);
        assert_eq!(empire.needs_military(), kind != UnitKind::Warrior);
    }
}

#[test]
fn a_commander_with_settler_troops_is_one_available_founder() {
    let world = World::new("ai-policy-commanders", 6, 4);
    let capital = city("capital", &world.actor, HexCoord::new(0, 0));
    let commander = Unit::builder(
        UnitId::new("leader").expect("leader"),
        world.actor.clone(),
        UnitKind::Commander,
        "Commander",
        HexCoord::new(4, 1),
        MovementUnits::ZERO,
    )
    .with_army([ArmyTroop::new(TroopKind::Settler, 2)])
    .build()
    .expect("commander");
    let runtime = open(world, [commander], [capital]);
    let view = runtime.snapshot().expect("view");
    let empire = StrategicAssessment::from_snapshot(&view, AiProfile::default()).empire();
    assert_eq!(empire.settler_count(), 1);
    assert!(!empire.needs_settler());
    assert!(!empire.needs_military());
}

fn recruiting_city(id: &str, owner: &PlayerId, col: i32, kind: UnitKind) -> City {
    let queue = CityProductionQueue::try_new(
        CityProductionTarget::Unit(kind),
        0,
        StrategicResourceStockpile::default(),
    )
    .expect("queue");
    City::builder(
        CityId::new(id).expect("city id"),
        owner.clone(),
        id,
        HexCoord::new(col, 0),
    )
    .with_production(Some(queue), 0)
    .build()
    .expect("city")
}

fn open(
    world: World,
    units: impl IntoIterator<Item = Unit>,
    cities: impl IntoIterator<Item = City>,
) -> LocalRuntime {
    let state = world.state(units, cities).try_build().expect("state");
    open_state(world, state)
}

fn open_state(world: World, state: aonw_domain::GameState) -> LocalRuntime {
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map,
            world.rules,
            state,
            world.actor,
        ))
        .expect("open");
    runtime
}

#[test]
fn one_merchant_for_two_cities_leaves_the_other_city_free_to_run_a_project() {
    let mut runtime = established_empire(true, false, []);
    recruit(&mut runtime, UnitKind::Merchant);
    assert_starts_project(&mut runtime);
    assert_no_new_production(&mut runtime);
}

#[test]
fn an_existing_merchant_covers_the_trade_link_even_with_spare_supply() {
    let mut runtime = established_empire(true, false, [UnitKind::Merchant]);
    assert_starts_project(&mut runtime);
    assert_starts_project(&mut runtime);
    assert_no_new_production(&mut runtime);
}

#[test]
fn one_scout_can_explore_for_both_cities() {
    let mut runtime = established_empire(false, true, []);
    recruit(&mut runtime, UnitKind::Scout);
    assert_starts_project(&mut runtime);
    assert_no_new_production(&mut runtime);
}

#[test]
fn cities_without_fog_or_trade_do_not_fill_spare_supply_with_idle_units() {
    let mut runtime = established_empire(false, false, []);
    assert_starts_project(&mut runtime);
    assert_starts_project(&mut runtime);
    assert_no_new_production(&mut runtime);
}

fn recruit(runtime: &mut LocalRuntime, expected: UnitKind) {
    let plan = profiled_plan(runtime, AiProfile::default());
    assert!(
        matches!(
            plan.command(),
            PlannedCommand::Production(ProductionCommandRequest::StartUnitProduction { unit, .. })
                if *unit == expected
        ),
        "{:?}",
        plan.command()
    );
    assert!(plan.execute(runtime).expect("recruit unit").is_accepted());
}

fn assert_starts_project(runtime: &mut LocalRuntime) {
    let plan = profiled_plan(runtime, AiProfile::default());
    assert!(
        matches!(
            plan.command(),
            PlannedCommand::Production(ProductionCommandRequest::StartCityProject { .. })
        ),
        "{:?}",
        plan.command()
    );
    assert!(plan.execute(runtime).expect("start project").is_accepted());
}

fn assert_no_new_production(runtime: &mut LocalRuntime) {
    let next = profiled_plan(runtime, AiProfile::default());
    assert!(!matches!(next.command(), PlannedCommand::Production(_)));
}

fn established_empire<const N: usize>(
    trade: bool,
    fog: bool,
    extra: [UnitKind; N],
) -> LocalRuntime {
    use aonw_domain::{
        CityBuildingType, KnowledgeState, PlayerResearchState, ResearchState, TechnologyId,
        WonderRegistry,
    };

    let mut world = World::new("ai-policy-supply", 8, 4);
    if trade {
        world.knowledge = KnowledgeState::new(
            ResearchState::try_new([
                (
                    world.actor.clone(),
                    PlayerResearchState::try_new(
                        [TechnologyId::Agriculture, TechnologyId::Trade],
                        Some(TechnologyId::Mining),
                        [],
                        0,
                    )
                    .expect("trade"),
                ),
                (world.foreign.clone(), PlayerResearchState::default()),
            ])
            .expect("research"),
            WonderRegistry::default(),
        );
    }
    let cities = [("west", 0), ("east", 7)].map(|(id, col)| {
        City::builder(
            CityId::new(id).expect("city id"),
            world.actor.clone(),
            id,
            HexCoord::new(col, 0),
        )
        .with_buildings(
            [CityBuildingType::Granary]
                .into_iter()
                .chain(trade.then_some(CityBuildingType::MerchantHall)),
        )
        .build()
        .expect("city")
    });
    let units = [
        UnitKind::Warrior,
        UnitKind::Worker,
        UnitKind::Warrior,
        UnitKind::Worker,
    ]
    .into_iter()
    .chain(extra)
    .enumerate()
    .map(|(i, kind)| {
        Unit::builder(
            UnitId::new(format!("unit-{i}")).expect("id"),
            world.actor.clone(),
            kind,
            "Unit",
            HexCoord::new(i32::try_from(i).expect("col"), 1),
            MovementUnits::ZERO,
        )
        .build()
        .expect("unit")
    });
    let mut state = world.state(units, cities);
    if fog {
        state = state.with_fog_of_war(actor_fog(
            &world,
            [],
            [HexCoord::new(0, 0), HexCoord::new(7, 0)],
        ));
    }
    open_state(world, state.try_build().expect("state"))
}

#[test]
fn small_empires_keep_a_reserve_but_do_not_outbuild_every_visible_army() {
    // At two cities the archived planner asks for a third defender under
    // pressure, then tolerates two additional opposing troops.
    for (guards, enemies, needs_military) in [
        (2, 0, false),
        (2, 1, true),
        (3, 3, false),
        (3, 5, false),
        (3, 6, true),
        (6, 6, false),
    ] {
        let world = World::new("ai-policy-reinforcements", 8, 4);
        let cities = [
            city("west", &world.actor, HexCoord::new(0, 0)),
            city("east", &world.actor, HexCoord::new(7, 0)),
        ];
        let defenders = (0..guards).map(|col| {
            unit(
                &format!("guard-{col}"),
                &world.actor,
                UnitKind::Warrior,
                HexCoord::new(col, 1),
            )
        });
        let opponents = (0..enemies).map(|col| {
            unit(
                &format!("rival-{col}"),
                &world.foreign,
                UnitKind::Warrior,
                HexCoord::new(col, 2),
            )
        });
        let state = world
            .state(defenders.chain(opponents), cities)
            .try_build()
            .expect("state");
        let runtime = open_state(world, state);
        let view = runtime.snapshot().expect("view");
        let empire = StrategicAssessment::from_snapshot(&view, AiProfile::default()).empire();
        assert_eq!(
            empire.needs_military(),
            needs_military,
            "guards={guards} enemies={enemies}"
        );
    }
}

#[test]
fn a_nearby_reserve_covers_settler_production_only_with_a_visible_patrol_in_range() {
    let at = |col| HexCoord::new(col, 0);
    for (kind, patrol, visible, hold) in [
        (UnitKind::Settler, 7, true, true),
        (UnitKind::Settler, 8, true, false),
        (UnitKind::Settler, 7, false, false),
        (UnitKind::Worker, 7, true, false),
    ] {
        let world = World::new("ai-policy-recruit-cover", 10, 1);
        let cities = [
            recruiting_city("home", &world.actor, 0, UnitKind::Worker),
            recruiting_city("outpost", &world.actor, 4, kind),
        ];
        let units = [
            unit("reserve", &world.actor, UnitKind::Warrior, at(5)),
            unit("patrol", &world.foreign, UnitKind::Warrior, at(patrol)),
            unit("rival", &world.foreign, UnitKind::Settler, at(9)),
        ];
        let fog = actor_fog(
            &world,
            (0..10).map(at),
            (0..10).filter(|&col| visible || col != patrol).map(at),
        );
        let state = world
            .state(units, cities)
            .with_fog_of_war(fog)
            .try_build()
            .expect("state");
        let mut runtime = open_state(world, state);
        let plan = profiled_plan(&mut runtime, AiProfile::default());
        match plan.command() {
            PlannedCommand::EndTurn(_) if hold => {}
            PlannedCommand::MoveUnit(request) if !hold => {
                assert_eq!(request.unit_id.as_str(), "reserve");
            }
            other => panic!("queue={kind:?} patrol={patrol} visible={visible} got {other:?}"),
        }
        assert!(plan.execute(&mut runtime).expect("execute").is_accepted());
    }
}

#[test]
fn the_reserve_can_vacate_the_only_spawn_tile_for_a_completed_settler() {
    let at = |col| HexCoord::new(col, 0);
    let world = World::new("ai-policy-blocked-recruit", 8, 1);
    // The center is busy and the only land neighbor is the reserve's tile.
    let queue = CityProductionQueue::try_new(
        CityProductionTarget::Unit(UnitKind::Settler),
        1_000,
        StrategicResourceStockpile::default(),
    )
    .expect("completed settler");
    let outpost = City::builder(
        CityId::new("outpost").expect("id"),
        world.actor.clone(),
        "outpost",
        at(0),
    )
    .with_production(Some(queue), 0)
    .build()
    .expect("city");
    let cities = [
        outpost,
        recruiting_city("home", &world.actor, 7, UnitKind::Worker),
    ];
    let units = [
        unit("worker", &world.actor, UnitKind::Worker, at(0))
            .after_turn_movement_reset(MovementUnits::ZERO),
        unit("reserve", &world.actor, UnitKind::Warrior, at(1)),
        unit("patrol", &world.foreign, UnitKind::Warrior, at(3)),
    ];
    let state = world
        .state(units, cities)
        .with_fog_of_war(actor_fog(&world, (0..8).map(at), (0..8).map(at)))
        .try_build()
        .expect("state");
    let mut runtime = open_state(world, state);
    let plan = profiled_plan(&mut runtime, AiProfile::default());
    let PlannedCommand::MoveUnit(request) = plan.command() else {
        panic!("expected reserve move, got {:?}", plan.command());
    };
    assert_eq!(request.unit_id.as_str(), "reserve");
    assert_eq!(request.target, at(2));
    assert!(plan.execute(&mut runtime).expect("execute").is_accepted());
}

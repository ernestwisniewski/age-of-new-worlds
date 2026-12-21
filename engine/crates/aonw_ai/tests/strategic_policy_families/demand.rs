use aonw_ai::{AiProfile, PlannedCommand, StrategicAssessment};
use aonw_domain::{
    ArmyTroop, City, CityId, CityProductionQueue, CityProductionTarget, HexCoord, MovementUnits,
    PlayerId, StrategicResourceStockpile, TroopKind, Unit, UnitId, UnitKind,
};
use aonw_local_runtime::{LocalRuntime, OpenSession, ProductionCommandRequest};

use super::{World, city, profiles::profiled_plan, unit};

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

fn open<const U: usize, const C: usize>(
    world: World,
    units: [Unit; U],
    cities: [City; C],
) -> LocalRuntime {
    let state = world.state(units, cities).try_build().expect("state");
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

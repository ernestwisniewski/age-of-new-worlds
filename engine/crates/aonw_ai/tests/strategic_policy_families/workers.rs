use super::{World, actor_fog, city, producing_city, profiles::profiled_plan, unit};
use aonw_ai::AiProfile;
use aonw_domain::{
    City, CityProductionQueue, CityProductionTarget, HexCoord, StrategicResourceStockpile, UnitKind,
};
use aonw_local_runtime::{LocalRuntime, OpenSession};

const WORKER: CityProductionTarget = CityProductionTarget::Unit(UnitKind::Worker);

#[derive(Clone, Copy, Debug)]
enum Case {
    SafeRecruit,
    AllThreatened,
    TwoCities,
    NoRecruit,
    BlockedRecruit,
    SlowerRecruit,
    HiddenPatrol,
    EmptyCenter,
    NoFog,
    AlreadyOrdered,
}

#[test]
fn a_worker_due_in_a_safe_city_spares_the_exposed_center_a_second_order() {
    assert_ne!(front_order(Case::SafeRecruit), WORKER);
}

#[test]
fn keep_worker_production_outside_an_exposed_expansion_with_safe_backup() {
    for case in [
        Case::AllThreatened,
        Case::TwoCities,
        Case::NoRecruit,
        Case::BlockedRecruit,
        Case::SlowerRecruit,
        Case::HiddenPatrol,
        Case::EmptyCenter,
        Case::NoFog,
    ] {
        assert_eq!(front_order(case), WORKER, "{case:?}");
    }
}

#[test]
fn a_replacement_does_not_cancel_worker_training_at_the_front() {
    assert_eq!(front_order(Case::AlreadyOrdered), WORKER);
}

fn front_order(case: Case) -> CityProductionTarget {
    let world = World::new("ai-policy-worker-orders", 12, 4);
    let at = HexCoord::new;
    let front = at(1, 1);
    let rear = at(5, 1);
    let east = at(10, 1);
    let patrol = at(1, 2);
    let cities = production_sites(&world, case, front, rear, east);
    let guard = if matches!(case, Case::EmptyCenter) {
        at(1, 0)
    } else {
        front
    };
    let mut units = vec![
        unit("guard", &world.actor, UnitKind::Warrior, guard),
        unit("reserve", &world.actor, UnitKind::Warrior, rear),
        unit("commander", &world.actor, UnitKind::Commander, at(3, 1)),
        unit("patrol", &world.foreign, UnitKind::Warrior, patrol),
    ];
    if matches!(case, Case::AllThreatened) {
        units.push(unit("raider", &world.foreign, UnitKind::Warrior, at(5, 2)));
        units.push(unit("enemy", &world.foreign, UnitKind::Warrior, at(10, 2)));
    }
    if matches!(case, Case::BlockedRecruit) {
        // The entire spawn ring is occupied, without any military pressure.
        for (index, hex) in rear.neighbors().enumerate() {
            units.push(unit(
                &format!("blocker-{index}"),
                &world.foreign,
                UnitKind::Worker,
                hex,
            ));
        }
    }
    let mut state = world.state(units, cities.clone());
    if !matches!(case, Case::NoFog) {
        let hexes = (0..12).flat_map(|x| (0..4).map(move |y| at(x, y)));
        state = state.with_fog_of_war(actor_fog(
            &world,
            hexes.clone(),
            hexes.filter(|&h| !matches!(case, Case::HiddenPatrol) || h != patrol),
        ));
    }
    let state = state.try_build().expect("state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map,
            world.rules,
            state,
            world.actor,
        ))
        .expect("open");
    let plan = profiled_plan(&mut runtime, AiProfile::default());
    assert!(plan.assessment().empire().needs_worker());
    assert!(
        plan.execute(&mut runtime)
            .expect("execute plan")
            .is_accepted()
    );
    let view = runtime.snapshot().expect("view");
    let mut target = None;
    for city in &cities {
        let queue = view
            .cities()
            .iter()
            .find(|c| c.id() == city.id())
            .expect("city")
            .owned_details()
            .expect("owner")
            .production_queue()
            .expect("production");
        if let Some(original) = city.production_queue() {
            assert_eq!(queue, original);
        }
        if city.center() == front {
            target = Some(queue.target());
        }
    }
    target.expect("front order")
}

fn production_sites(
    world: &World,
    case: Case,
    front: HexCoord,
    rear: HexCoord,
    east: HexCoord,
) -> Vec<City> {
    let mut cities = vec![
        if matches!(case, Case::AlreadyOrdered) {
            training(world, "front", front, 1)
        } else if matches!(case, Case::SlowerRecruit) {
            city("front", &world.actor, front)
                .try_with_production(None, worker_cost(world) / 2)
                .expect("overflow")
        } else {
            city("front", &world.actor, front)
        },
        if matches!(case, Case::NoRecruit) {
            producing_city("rear", &world.actor, rear)
        } else {
            let remaining = match case {
                Case::SlowerRecruit => worker_cost(world),
                Case::BlockedRecruit => 0,
                _ => 1,
            };
            training(world, "rear", rear, remaining)
        },
    ];
    if !matches!(case, Case::TwoCities) {
        cities.push(if matches!(case, Case::AlreadyOrdered) {
            city("east", &world.actor, east)
        } else {
            producing_city("east", &world.actor, east)
        });
    }
    cities
}

fn worker_cost(world: &World) -> i64 {
    let production = world.rules.production();
    let base = production
        .unit(UnitKind::Worker)
        .expect("worker")
        .base_cost();
    let pace = world.identity.match_rules().game_length().pace_profile();
    production.unit_cost(base, pace).expect("cost")
}

fn training(world: &World, id: &str, center: HexCoord, remaining: i64) -> City {
    let cost = worker_cost(world);
    let queue = CityProductionQueue::try_new(
        WORKER,
        cost - remaining,
        StrategicResourceStockpile::default(),
    )
    .expect("worker queue");
    city(id, &world.actor, center)
        .try_with_production(Some(queue), 0)
        .expect("training")
}

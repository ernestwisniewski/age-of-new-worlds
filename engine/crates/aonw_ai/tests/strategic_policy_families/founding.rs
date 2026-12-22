//! Founding and movement use the same disclosed choices as the human planner.

use super::*;
use aonw_ai::{AiProfile, PlannedCommand};

#[test]
fn the_first_city_connects_a_productive_tile_to_the_best_new_growth_tile() {
    assert_eq!(
        founding_tiles(true, true).as_ref(),
        [HexCoord::new(3, 0), HexCoord::new(4, 0)]
    );
}

#[test]
fn undiscovered_second_ring_yields_cannot_change_the_capital() {
    let plains = founding_tiles(false, true);
    assert_eq!(plains, founding_tiles(false, false));
    assert_eq!(plains.as_ref(), [HexCoord::new(3, 0), HexCoord::new(1, 0)]);
}

fn founding_tiles(discovered: bool, river: bool) -> Box<[HexCoord]> {
    let id = "ai-capital-territory";
    let mut world = World::new(id, 5, 1);
    let at = |col| HexCoord::new(col, 0);
    let tiles = (0..5).map(|col| {
        let tags = match col {
            3 => vec![TerrainType::Plains],
            4 if river => vec![TerrainType::Plains, TerrainType::River],
            _ => vec![TerrainType::Grassland],
        };
        TileDefinition::try_new_for_simulation(at(col), tags, Vec::new(), 0).expect("tile")
    });
    world.map = MapDefinition::try_new(
        id,
        GridLayout::OddQFlatTop,
        5,
        1,
        tiles.collect(),
        Vec::new(),
    )
    .expect("map");
    let settler = unit("settler", &world.actor, UnitKind::Settler, at(2));
    let visible = (0..=3).map(at);
    let known = visible.clone().chain(discovered.then_some(at(4)));
    let state = world
        .state([settler], [])
        .with_fog_of_war(actor_fog(&world, known, visible))
        .try_build()
        .expect("state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map,
            world.rules,
            state,
            world.actor,
        ))
        .expect("open");
    let plan = profiles::profiled_plan(&mut runtime, AiProfile::default());
    let PlannedCommand::FoundCity(request) = plan.command() else {
        panic!("expected founding")
    };
    assert!(plan.execute(&mut runtime).expect("found").is_accepted());
    request.controlled_hexes.clone()
}

#[test]
fn second_city_ranks_a_known_ring_away_from_foreign_cities() {
    let at = |col, row| HexCoord::new(col, row);
    let rich = at(5, 1);
    let found = |rival: Option<i32>, hidden: bool| {
        let id = "ai-second-city-territory";
        let mut world = World::new(id, 9, 3);
        let coords = (0..9).flat_map(|x| (0..3).map(move |y| at(x, y)));
        let tiles = coords.clone().map(|hex| {
            let mut tags = vec![TerrainType::Grassland];
            if hex == rich {
                tags.push(TerrainType::River);
            }
            TileDefinition::try_new_for_simulation(hex, tags, vec![], 0).expect("tile")
        });
        world.map =
            MapDefinition::try_new(id, GridLayout::OddQFlatTop, 9, 3, tiles.collect(), vec![])
                .expect("map");
        let known = coords.filter(|&hex| !hidden || hex != rich);
        let capital = producing_city("home", &world.actor, at(0, 1));
        let cities = std::iter::once(capital)
            .chain(rival.map(|col| city("rival", &world.foreign, at(col, 1))));
        let founder = unit("settler", &world.actor, UnitKind::Settler, at(4, 1));
        let state = world
            .state([founder], cities)
            .with_fog_of_war(actor_fog(&world, known.clone(), known))
            .try_build()
            .expect("state");
        let mut runtime = LocalRuntime::default();
        runtime
            .open(OpenSession::from_state(
                world.map,
                world.rules,
                state,
                world.actor,
            ))
            .expect("open");
        let plan = profiles::profiled_plan(&mut runtime, AiProfile::default());
        let PlannedCommand::FoundCity(request) = plan.command() else {
            panic!("expected founding")
        };
        assert!(plan.execute(&mut runtime).expect("found").is_accepted());
        request.controlled_hexes.clone()
    };
    assert!(found(Some(8), false).contains(&rich));
    assert!(!found(None, false).contains(&rich));
    assert!(!found(Some(7), false).contains(&rich));
    assert!(!found(Some(8), true).contains(&rich));
}

#[test]
fn the_third_city_can_use_a_reachable_site_with_three_free_neighbors() {
    let world = World::new("ai-policy-last-pocket", 7, 2);
    let at = |col| HexCoord::new(col, 1);
    let capital = producing_city("home", &world.actor, at(0));
    let outpost = producing_city("outpost", &world.actor, at(3));
    let settler = unit("settler", &world.actor, UnitKind::Settler, at(4))
        .after_turn_movement_reset(MovementUnits::new(2 * MovementUnits::PER_POINT));
    let state = world
        .state([settler], [capital, outpost])
        .try_build()
        .expect("state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map,
            world.rules,
            state,
            world.actor,
        ))
        .expect("open");
    let plan = profiles::profiled_plan(&mut runtime, AiProfile::default());
    let PlannedCommand::MoveUnit(request) = plan.command() else {
        panic!("expected a move to the remaining site")
    };
    assert_eq!(request.target, at(6));
    assert!(plan.execute(&mut runtime).expect("move").is_accepted());
    let found = profiles::profiled_plan(&mut runtime, AiProfile::default());
    let PlannedCommand::FoundCity(request) = found.command() else {
        panic!("expected founding")
    };
    assert_eq!(
        request.controlled_hexes.as_ref(),
        [HexCoord::new(5, 0), at(5)]
    );
    assert!(found.execute(&mut runtime).expect("found").is_accepted());
}

#[test]
fn the_settler_can_finish_a_five_neighbor_site_in_one_turn() {
    let site = HexCoord::new(3, 1);
    let hidden = HexCoord::new(3, 0);
    let (destination, mut runtime) = step(5, &[hidden], None, 1);
    assert_eq!(destination, site);
    let next = profiles::profiled_plan(&mut runtime, AiProfile::default());
    assert!(matches!(next.command(), PlannedCommand::FoundCity(_)));
    assert!(next.execute(&mut runtime).expect("found").is_accepted());

    // A hidden city cannot influence the move. The engine can still
    // reject founding once the settler has arrived.
    let (destination, mut runtime) = step(5, &[hidden], Some(hidden), 1);
    assert_eq!(destination, site);
    let next = profiles::profiled_plan(&mut runtime, AiProfile::default());
    assert!(!matches!(next.command(), PlannedCommand::FoundCity(_)));
}

#[test]
fn the_shorter_route_still_needs_a_visible_site_and_five_free_neighbors() {
    let site = HexCoord::new(3, 1);
    let hidden = HexCoord::new(3, 0);
    assert_ne!(step(5, &[hidden, HexCoord::new(3, 2)], None, 1).0, site);
    assert_ne!(step(5, &[hidden, site], None, 1).0, site);
}

#[test]
fn a_complete_ring_takes_priority_over_a_closer_incomplete_site() {
    let hidden = HexCoord::new(2, 2);
    assert_eq!(step(6, &[hidden], None, 2).0, HexCoord::new(4, 1));
}

fn step(
    width: u16,
    hidden: &[HexCoord],
    foreign: Option<HexCoord>,
    movement: u32,
) -> (HexCoord, LocalRuntime) {
    let world = World::new("ai-policy-reachable-ring", width, 3);
    let home = producing_city("home", &world.actor, HexCoord::new(0, 1));
    let founder = unit(
        "settler",
        &world.actor,
        UnitKind::Settler,
        HexCoord::new(2, 1),
    )
    .after_turn_movement_reset(MovementUnits::new(movement * MovementUnits::PER_POINT));
    let visible = (0..i32::from(width))
        .flat_map(|col| (0..3).map(move |row| HexCoord::new(col, row)))
        .filter(|hex| !hidden.contains(hex));
    let cities = std::iter::once(home).chain(foreign.map(|at| city("foreign", &world.foreign, at)));
    let state = world
        .state([founder], cities)
        .with_fog_of_war(actor_fog(&world, visible.clone(), visible))
        .try_build()
        .expect("state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map,
            world.rules,
            state,
            world.actor,
        ))
        .expect("open");
    let plan = profiles::profiled_plan(&mut runtime, AiProfile::default());
    let PlannedCommand::MoveUnit(request) = plan.command() else {
        panic!("expected settler movement, got {:?}", plan.command())
    };
    assert!(plan.execute(&mut runtime).expect("move").is_accepted());
    (request.target, runtime)
}

#[test]
fn an_adjacent_mobile_settler_prompts_a_step_back_on_visible_friendly_ground() {
    let field = HexCoord::new(1, 2);
    assert_eq!(contested_step(true, true), field);
    assert_ne!(contested_step(false, true), field);
    assert_ne!(contested_step(true, false), field);
}

fn contested_step(mobile: bool, visible: bool) -> HexCoord {
    let world = World::new("ai-policy-contested-ground", 4, 3);
    let center = HexCoord::new(1, 1);
    let field = HexCoord::new(1, 2);
    let city = City::builder(
        CityId::new("home").expect("id"),
        world.actor.clone(),
        "home",
        center,
    )
    .with_controlled_hexes([field])
    .with_production(
        Some(
            CityProductionQueue::try_new(
                CityProductionTarget::Building(CityBuildingType::Granary),
                0,
                StrategicResourceStockpile::default(),
            )
            .expect("queue"),
        ),
        0,
    )
    .build()
    .expect("home");
    let guard = unit("guard", &world.actor, UnitKind::Warrior, center);
    let settler = unit(
        "settler",
        &world.actor,
        UnitKind::Settler,
        HexCoord::new(2, 1),
    );
    let rival = unit(
        "rival",
        &world.foreign,
        UnitKind::Settler,
        HexCoord::new(3, 1),
    )
    .after_turn_movement_reset(MovementUnits::new(
        u32::from(mobile) * MovementUnits::PER_POINT,
    ));
    let known = world.map.tiles().iter().map(TileDefinition::coordinate);
    let sight = known.clone().filter(|&hex| visible || hex != field);
    let state = world
        .state([guard, settler, rival], [city])
        .with_fog_of_war(actor_fog(&world, known, sight))
        .try_build()
        .expect("state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map,
            world.rules,
            state,
            world.actor,
        ))
        .expect("open");
    let plan = profiles::profiled_plan(&mut runtime, AiProfile::default());
    let PlannedCommand::MoveUnit(request) = plan.command() else {
        panic!("expected settler movement, got {:?}", plan.command())
    };
    assert_eq!(request.unit_id.as_str(), "settler");
    assert!(plan.execute(&mut runtime).expect("move").is_accepted());
    request.target
}

#[test]
fn fallback_keeps_a_settler_clear_of_an_unseen_garrison() {
    use aonw_domain::FogVisibility::{Discovered, Hidden, Visible};

    // The enemy city is at 0, a worker at 1 and our city at 5. Neither
    // direction offers room for a new city. The last approach ends three hexes away.
    let at = |col| HexCoord::new(col, 0);
    for (origin, sight, see_worker, expected) in [
        (3, Discovered, false, 4),
        (3, Visible, false, 2),
        (3, Hidden, false, 2),
        (3, Discovered, true, 2),
        (4, Discovered, false, 3),
    ] {
        let world = World::new("ai-policy-remembered-city", 6, 1);
        let founder = unit("settler", &world.actor, UnitKind::Settler, at(origin))
            .after_turn_movement_reset(MovementUnits::new(MovementUnits::PER_POINT));
        let worker = unit("worker", &world.foreign, UnitKind::Worker, at(1));
        let home = producing_city("home", &world.actor, at(5));
        let rival = city("rival", &world.foreign, at(0));
        let visible = (2..=5)
            .map(at)
            .chain((sight == Visible).then_some(at(0)))
            .chain(see_worker.then_some(at(1)));
        let known = (sight != Hidden).then_some(at(0));
        let state = world
            .state([founder, worker], [home, rival])
            .with_fog_of_war(actor_fog(&world, known, visible))
            .try_build()
            .expect("state");
        let mut runtime = LocalRuntime::default();
        runtime
            .open(OpenSession::from_state(
                world.map,
                world.rules,
                state,
                world.actor,
            ))
            .expect("open");
        let plan = profiles::profiled_plan(&mut runtime, AiProfile::default());
        let PlannedCommand::MoveUnit(request) = plan.command() else {
            panic!("expected settler movement, got {:?}", plan.command())
        };
        assert_eq!(
            request.target,
            at(expected),
            "origin={origin}, city={sight:?}, worker={see_worker}"
        );
        assert!(plan.execute(&mut runtime).expect("move").is_accepted());
    }
}

#[test]
fn later_settlers_wait_on_safe_friendly_ground_until_a_clear_site_is_known() {
    #[derive(Debug)]
    enum Case {
        Safe,
        Blocked,
        Threat,
        Frontier,
        OneCity,
        OpenGround,
    }
    let at = |col| HexCoord::new(col, 1);
    // The enemy is two steps west of the outpost. The first complete
    // ring to the east becomes available when the frontier is disclosed.
    for (origin, case) in [
        (at(3), Case::Safe),
        (at(4), Case::Safe),
        (at(3), Case::Threat),
        (at(4), Case::Frontier),
        (at(4), Case::Blocked),
        (at(3), Case::OneCity),
        (HexCoord::new(3, 2), Case::OpenGround),
    ] {
        let world = World::new("ai-policy-later-settler", 8, 3);
        let home_owner = if matches!(case, Case::OneCity) {
            &world.foreign
        } else {
            &world.actor
        };
        let home = producing_city("home", home_owner, at(0));
        let outpost = City::builder(
            CityId::new("outpost").expect("id"),
            world.actor.clone(),
            "outpost",
            at(3),
        )
        .with_controlled_hexes([at(4)])
        .with_production(home.production_queue().cloned(), 0)
        .build()
        .expect("outpost");
        let settler = unit("settler", &world.actor, UnitKind::Settler, origin)
            .after_turn_movement_reset(MovementUnits::new(2 * MovementUnits::PER_POINT));
        let patrol = if matches!(case, Case::Blocked) {
            at(7)
        } else {
            at(1)
        };
        let warrior = unit("warrior", &world.foreign, UnitKind::Warrior, patrol);
        let known = world
            .map
            .tiles()
            .iter()
            .map(TileDefinition::coordinate)
            .filter(|hex| matches!(case, Case::Frontier | Case::Blocked) || hex.col() <= 4);
        let visible = known
            .clone()
            .filter(|&hex| matches!(case, Case::Threat) || hex != at(1));
        let state = world
            .state([settler, warrior], [home, outpost])
            .with_fog_of_war(actor_fog(&world, known, visible))
            .try_build()
            .expect("state");
        let mut runtime = LocalRuntime::default();
        runtime
            .open(OpenSession::from_state(
                world.map,
                world.rules,
                state,
                world.actor,
            ))
            .expect("open");
        let plan = profiles::profiled_plan(&mut runtime, AiProfile::default());
        match (&case, plan.command()) {
            (Case::Safe | Case::Blocked, PlannedCommand::EndTurn(_))
            | (Case::OneCity | Case::OpenGround, PlannedCommand::MoveUnit(_)) => {}
            (Case::Threat, PlannedCommand::MoveUnit(request)) => {
                assert!(request.target.distance_to(at(1)) > 2);
            }
            (Case::Frontier, PlannedCommand::MoveUnit(request)) => {
                assert_eq!(request.target, at(6));
            }
            (_, other) => panic!("origin={origin:?}, case={case:?}, got {other:?}"),
        }
        assert!(plan.execute(&mut runtime).expect("execute").is_accepted());
        if matches!(case, Case::Frontier) {
            let next = profiles::profiled_plan(&mut runtime, AiProfile::default());
            assert!(matches!(next.command(), PlannedCommand::FoundCity(_)));
            assert!(next.execute(&mut runtime).expect("found").is_accepted());
        }
    }
}

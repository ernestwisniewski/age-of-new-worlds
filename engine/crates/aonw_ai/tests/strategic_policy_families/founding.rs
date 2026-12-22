//! Capital territory uses the same disclosed choices as the human planner.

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

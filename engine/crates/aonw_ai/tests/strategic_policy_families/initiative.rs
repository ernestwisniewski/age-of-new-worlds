//! Cover an exposed deployment before the opposing patrol can act again.

use super::*;
use aonw_ai::{AiProfile, PlannedCommand};

#[test]
fn the_reserve_screens_the_first_open_neighbor_only_when_a_settler_is_due() {
    let at = HexCoord::new;
    // The reserve can take one step. Ordinary movement approaches the
    // exhausted patrol or the worker. A second patrol can put every
    // other deployment tile within two steps of a visible enemy.
    for (due, visible, alternative, expected) in [
        (false, true, Alternative::Open, at(5, 1)),
        (true, false, Alternative::Open, at(7, 1)),
        (true, true, Alternative::Threatened, at(5, 1)),
        (true, true, Alternative::Lake, at(5, 1)),
        (true, true, Alternative::Open, at(5, 2)),
    ] {
        let center = at(4, 3);
        let patrol = at(4, 1);
        let mut world = World::new("ai-policy-deployment", 9, 6);
        if matches!(alternative, Alternative::Lake) {
            flood_other_exits(&mut world, center, at(5, 2));
        }
        let production = world.rules.production();
        let base = production
            .unit(UnitKind::Settler)
            .expect("settler")
            .base_cost();
        let cost = production
            .unit_cost(
                base,
                world.identity.match_rules().game_length().pace_profile(),
            )
            .expect("cost");
        let queue = CityProductionQueue::try_new(
            CityProductionTarget::Unit(UnitKind::Settler),
            if due { cost - 1 } else { 1 },
            StrategicResourceStockpile::default(),
        )
        .expect("queue");
        let outpost = City::builder(
            CityId::new("outpost").expect("id"),
            world.actor.clone(),
            "outpost",
            center,
        )
        .with_production(Some(queue), 0)
        .build()
        .expect("city");
        let units = [
            unit("guard", &world.actor, UnitKind::Warrior, center)
                .after_turn_movement_reset(MovementUnits::ZERO),
            unit("reserve", &world.actor, UnitKind::Warrior, at(6, 2))
                .after_turn_movement_reset(MovementUnits::new(MovementUnits::PER_POINT)),
            unit("patrol", &world.foreign, UnitKind::Warrior, patrol)
                .after_turn_movement_reset(MovementUnits::ZERO),
            unit("worker", &world.foreign, UnitKind::Worker, at(8, 1)),
        ];
        let second = matches!(alternative, Alternative::Threatened)
            .then(|| unit("second", &world.foreign, UnitKind::Warrior, at(4, 5)));
        let hexes = (0..9).flat_map(|x| (0..6).map(move |y| at(x, y)));
        let fog = actor_fog(
            &world,
            hexes.clone(),
            hexes.filter(|&h| visible || h != patrol),
        );
        let state = world
            .state(
                units.into_iter().chain(second),
                [producing_city("home", &world.actor, at(0, 5)), outpost],
            )
            .with_fog_of_war(fog)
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
            panic!("expected reserve move, got {:?}", plan.command());
        };
        assert_eq!(request.unit_id.as_str(), "reserve");
        assert_eq!(
            request.target, expected,
            "due={due} visible={visible} alternative={alternative:?}"
        );
        assert!(plan.execute(&mut runtime).expect("execute").is_accepted());
    }
}

#[derive(Debug)]
enum Alternative {
    Open,
    Threatened,
    Lake,
}

fn flood_other_exits(world: &mut World, center: HexCoord, only_land: HexCoord) {
    let tiles = world
        .map
        .tiles()
        .iter()
        .map(|tile| {
            let at = tile.coordinate();
            if at.distance_to(center) == 1 && at != only_land {
                TileDefinition::try_new_for_simulation(at, vec![TerrainType::Lake], vec![], 0)
                    .expect("lake")
            } else {
                tile.clone()
            }
        })
        .collect();
    world.map = MapDefinition::try_new(
        "ai-policy-deployment",
        GridLayout::OddQFlatTop,
        9,
        6,
        tiles,
        vec![],
    )
    .expect("map");
}

use aonw_content::{GridLayout, MapDefinition, RulesetDefinition, TerrainType, TileDefinition};
use aonw_domain::{
    GameMode, GameState, HexCoord, MovementStep, MovementUnits, QueuedMovePath, UnitId,
};
use aonw_engine::{
    EngineContext, GameEngine, GameQuery, PlayerCommand, QueryResult, ReachableMovementQuery,
    TerrainMovementQuery, TurnCommand, UnitActionCommand, UnitActionOptionsQuery,
    stored_route_step_turns,
};

use super::{advance, free_oil, map, player, state, tank, world};

#[test]
fn simultaneous_settlement_only_limits_the_owner_who_was_short() {
    let first = player("player-1");
    let second = player("player-2");
    let initial = world(
        GameMode::Multiplayer,
        [0, 1],
        [tank("first", &first, 0), tank("second", &second, 1)],
        false,
        [],
    );
    let partial = advance(initial, "player-1");
    assert!(partial.units().iter().all(|unit| !unit.fuel_limited()));
    let final_state = advance(partial, "player-2");
    assert_eq!(free_oil(&final_state), [0, 0]);
    let limited = final_state.unit(&UnitId::new("first").unwrap()).unwrap();
    let supplied = final_state.unit(&UnitId::new("second").unwrap()).unwrap();
    assert!(limited.fuel_limited());
    assert_eq!(limited.movement_units().get(), 8);
    assert!(!supplied.fuel_limited());
    assert_eq!(supplied.movement_units().get(), 10);
}

#[test]
fn resupply_restores_the_resetting_owner_only_even_when_it_uses_the_last_oil() {
    let first = player("player-1");
    let second = player("player-2");
    let initial = world(
        GameMode::HotSeat,
        [1, 1],
        [
            tank("first", &first, 0).with_fuel_limited(true),
            tank("second", &second, 1).with_fuel_limited(true),
        ],
        false,
        [],
    );
    let handoff = advance(initial, "player-1");
    assert_eq!(free_oil(&handoff), [1, 0]);
    let waiting = handoff.unit(&UnitId::new("first").unwrap()).unwrap();
    let supplied = handoff.unit(&UnitId::new("second").unwrap()).unwrap();
    assert!(waiting.fuel_limited());
    assert!(!supplied.fuel_limited());
    assert_eq!(supplied.movement_units().get(), 10);
}

#[test]
fn fortified_preview_and_cancel_cannot_bypass_the_limited_allowance() {
    let owner = player("player-2");
    let initial = world(
        GameMode::HotSeat,
        [0, 0],
        [
            tank("other", &player("player-1"), 0),
            tank("tank", &owner, 1).after_fortify(),
        ],
        false,
        [],
    );
    let handoff = advance(initial, "player-1");
    let id = UnitId::new("tank").unwrap();
    let map = map();
    let context = EngineContext::canonical(&owner, &map, RulesetDefinition::standard());
    let revision = handoff.revision().get();
    let options = GameEngine::unit_action_options(
        &handoff,
        context,
        UnitActionOptionsQuery::new(revision, &id),
    )
    .unwrap();
    assert_eq!(options.maximum_movement_units, Some(8));
    assert_eq!(options.movement_units, 0);
    let QueryResult::Reachable(tiles) = GameEngine::query(
        &handoff,
        context,
        GameQuery::Reachable(ReachableMovementQuery::new(revision, &id)),
    )
    .unwrap() else {
        panic!("reachable query")
    };
    assert_eq!(tiles.available_movement().get(), 8);
    let result = GameEngine::apply_player_owned(
        handoff,
        context,
        PlayerCommand::CancelUnitAction(UnitActionCommand::new(revision, &id)),
    )
    .unwrap();
    assert!(result.is_accepted(), "{:?}", result.rejection());
    let tank = result.state().unit(&id).unwrap();
    assert!(tank.fuel_limited());
    assert_eq!(tank.movement_units().get(), 8);
}

#[test]
fn automatic_order_and_both_route_previews_use_the_same_reduced_budget() {
    let actor = player("player-1");
    let owner = player("player-2");
    let destination = HexCoord::new(9, 0);
    let map = MapDefinition::try_new(
        "fuel-test",
        GridLayout::OddQFlatTop,
        10,
        1,
        (0..10)
            .map(|col| {
                TileDefinition::try_new_for_simulation(
                    HexCoord::new(col, 0),
                    vec![TerrainType::Plains],
                    Vec::new(),
                    0,
                )
                .unwrap()
            })
            .collect(),
        Vec::new(),
    )
    .unwrap();
    let steps = (0..10)
        .map(|col| {
            MovementStep::new(
                HexCoord::new(col, 0),
                MovementUnits::new(if col == 0 { 0 } else { 2 }),
                MovementUnits::new(u32::try_from(col).unwrap() * 2),
            )
        })
        .collect::<Vec<_>>();
    let path = QueuedMovePath::try_new(destination, steps).unwrap();
    let ordered = tank("tank", &owner, 0)
        .after_movement(HexCoord::new(0, 0), MovementUnits::ZERO, Some(path))
        .unwrap();
    let initial = state(GameMode::HotSeat, [], None);
    let world = GameState::builder(
        initial.revision(),
        initial.turn(),
        map.bounds(),
        initial.occupancy_policy(),
        [ordered],
    )
    .with_match_lifecycle(initial.match_lifecycle().clone())
    .try_build()
    .unwrap();
    let rules = RulesetDefinition::standard();
    let result = GameEngine::apply_player_owned(
        world,
        EngineContext::canonical(&actor, &map, rules),
        PlayerCommand::EndTurn(TurnCommand::new(initial.revision().get(), &actor)),
    )
    .unwrap();
    assert!(result.is_accepted());
    let state = result.state();
    let selected = &state.units()[0];
    assert!(selected.fuel_limited());
    assert_eq!(selected.position(), HexCoord::new(4, 0));
    assert_eq!(selected.movement_units(), MovementUnits::ZERO);
    let remaining = selected.queued_path().unwrap();
    let saved_turns = stored_route_step_turns(selected, rules, remaining.steps())
        .unwrap()
        .collect::<Vec<_>>();
    let QueryResult::Route(plan) = GameEngine::query(
        state,
        EngineContext::canonical(&owner, &map, rules),
        GameQuery::PlanRoute(TerrainMovementQuery::new(
            state.revision().get(),
            selected.id(),
            destination,
        )),
    )
    .unwrap() else {
        panic!("route preview")
    };
    assert_eq!(saved_turns, [1, 2, 2, 2, 2, 3]);
    assert_eq!(saved_turns, plan.step_turns().collect::<Vec<_>>());
    assert_eq!(plan.estimated_turns(), 3);
}

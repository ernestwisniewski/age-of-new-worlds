use aonw_content::{GridLayout, MapDefinition, RulesetDefinition, TerrainType, TileDefinition};
use aonw_domain::{
    City, CityId, GameMode, GameState, HexCoord, MovementUnits, StateRevision, TransportCondition,
    TransportNetwork, TransportSegment, Unit, UnitId, UnitKind, UnitPosture,
};
use aonw_engine::{
    ArmySupplyStatus, CommandRejectionCode, EngineContext, FinalizeTimedOutTurnCommand, GameEngine,
    PlayerCommand, SystemCommand, SystemContext, TurnCommand, UnitActionOptionsQuery,
};

use super::{map, player, state};

#[test]
fn sequential_recovery_occurs_at_the_next_owners_start_without_a_healing_event() {
    let map = map();
    let rules = aonw_content::RulesetDefinition::standard();
    let initial = recovery_state(GameMode::HotSeat, []);
    let next = GameEngine::apply_player_owned(
        initial,
        EngineContext::canonical(&player("player-1"), &map, rules),
        PlayerCommand::EndTurn(TurnCommand::new(7, &player("player-1"))),
    )
    .unwrap();
    assert!(next.is_accepted());
    assert_health(next.state(), [Some(7), None]);
    assert!(matches!(
        next.events(),
        [aonw_engine::DomainEvent::TurnEnded(_)]
    ));
    let following = GameEngine::apply_player_owned(
        next.state().clone(),
        EngineContext::canonical(&player("player-2"), &map, rules),
        PlayerCommand::EndTurn(TurnCommand::new(8, &player("player-2"))),
    )
    .unwrap();
    assert!(following.is_accepted());
    assert_health(following.state(), [Some(8), None]);
}

#[test]
fn simultaneous_partial_duplicate_and_stale_submissions_do_not_heal() {
    let map = map();
    let rules = aonw_content::RulesetDefinition::standard();
    let first = player("player-1");
    let second = player("player-2");
    let partial = GameEngine::apply_player_owned(
        recovery_state(GameMode::Multiplayer, []),
        EngineContext::canonical(&first, &map, rules),
        PlayerCommand::SubmitTurn(TurnCommand::new(7, &first)),
    )
    .unwrap();
    assert_health(partial.state(), [Some(7), Some(9)]);
    let repeated = GameEngine::apply_player_owned(
        partial.state().clone(),
        EngineContext::canonical(&first, &map, rules),
        PlayerCommand::SubmitTurn(TurnCommand::new(8, &first)),
    )
    .unwrap();
    assert_eq!(repeated.state(), partial.state());
    let stale = GameEngine::apply_player_owned(
        repeated.state().clone(),
        EngineContext::canonical(&second, &map, rules),
        PlayerCommand::SubmitTurn(TurnCommand::new(7, &second)),
    )
    .unwrap();
    assert_eq!(
        stale.rejection().unwrap().code(),
        CommandRejectionCode::StaleRevision
    );
    assert_eq!(stale.state(), partial.state());
    let final_submit = GameEngine::apply_player_owned(
        partial.state().clone(),
        EngineContext::canonical(&second, &map, rules),
        PlayerCommand::SubmitTurn(TurnCommand::new(8, &second)),
    )
    .unwrap();
    assert!(final_submit.is_accepted());
    assert_health(final_submit.state(), [Some(8), None]);
}

#[test]
fn timeout_finalization_uses_the_same_active_participant_scope_once() {
    let map = map();
    let rules = aonw_content::RulesetDefinition::standard();
    let initial = recovery_state(GameMode::Multiplayer, [player("player-1")]);
    let scope = GameEngine::timed_out_turn_scope(&initial, 7)
        .unwrap()
        .unwrap();
    let healed = GameEngine::apply_system_owned(
        initial,
        SystemContext::canonical(&map, rules),
        SystemCommand::FinalizeTimedOutTurn(FinalizeTimedOutTurnCommand::new(
            7,
            scope.player_ids(),
            scope.skipped_player_ids(),
            None,
        )),
    )
    .unwrap();
    assert!(healed.is_accepted());
    assert_health(healed.state(), [Some(8), None]);
    let repeated = GameEngine::apply_system_owned(
        healed.state().clone(),
        SystemContext::canonical(&map, rules),
        SystemCommand::FinalizeTimedOutTurn(FinalizeTimedOutTurnCommand::new(
            7,
            scope.player_ids(),
            scope.skipped_player_ids(),
            None,
        )),
    )
    .unwrap();
    assert_eq!(
        repeated.rejection().unwrap().code(),
        CommandRejectionCode::StaleRevision
    );
    assert_eq!(repeated.state(), healed.state());
}

fn recovery_state(
    mode: GameMode,
    submitted: impl IntoIterator<Item = aonw_domain::PlayerId>,
) -> GameState {
    let base = state(mode, submitted, None);
    let units = [("unit-1", "player-1", 0, 7), ("unit-2", "player-2", 1, 9)]
        .into_iter()
        .map(|(id, owner, col, health)| {
            Unit::builder(
                UnitId::new(id).unwrap(),
                player(owner),
                UnitKind::Warrior,
                id,
                aonw_domain::HexCoord::new(col, 0),
                MovementUnits::ZERO,
            )
            .with_posture(UnitPosture::Fortified)
            .with_hit_points(Some(health))
            .build()
            .unwrap()
        });
    GameState::builder(
        StateRevision::new(7),
        7,
        map().bounds(),
        base.occupancy_policy(),
        units,
    )
    .with_match_lifecycle(base.match_lifecycle().clone())
    .try_build()
    .unwrap()
}

fn assert_health(state: &GameState, expected: [Option<u32>; 2]) {
    assert_eq!(state.units().len(), expected.len());
    for (unit, expected) in state.units().iter().zip(expected) {
        assert_eq!(unit.hit_points(), expected);
        assert_eq!(unit.posture(), UnitPosture::Fortified);
        assert_eq!(unit.movement_units(), MovementUnits::ZERO);
        assert!(unit.queued_path().is_none());
    }
}

fn supply_world(mode: GameMode, connected: bool, first_col: i32) -> (GameState, MapDefinition) {
    let terrain = (0..6)
        .map(|col| {
            TileDefinition::try_new_for_simulation(
                HexCoord::new(col, 0),
                vec![TerrainType::Plains],
                vec![],
                0,
            )
            .unwrap()
        })
        .collect();
    let map =
        MapDefinition::try_new("supply", GridLayout::OddQFlatTop, 6, 1, terrain, vec![]).unwrap();
    let initial = recovery_state(mode, []);
    let units = initial
        .units()
        .iter()
        .zip([first_col, 5])
        .map(|(unit, col)| {
            Unit::builder(
                unit.id().clone(),
                unit.owner_player_id().clone(),
                UnitKind::Warrior,
                "Garrison",
                HexCoord::new(col, 0),
                MovementUnits::ZERO,
            )
            .with_posture(UnitPosture::Fortified)
            .with_hit_points(unit.hit_points())
            .build()
            .unwrap()
        });
    let cities = [("player-1", 0), ("player-2", 5)].map(|(owner, col)| {
        City::builder(
            CityId::new(owner).unwrap(),
            player(owner),
            owner,
            HexCoord::new(col, 0),
        )
        .build()
        .unwrap()
    });
    let roads = TransportNetwork::try_new([(1, "player-1"), (2, "player-1"), (4, "player-2")].map(
        |(col, owner)| {
            let condition = if col == 1 && !connected {
                TransportCondition::Pillaged
            } else {
                TransportCondition::Operational
            };
            TransportSegment::road(HexCoord::new(col, 0), condition, player(owner), None)
        },
    ))
    .unwrap();
    let world = GameState::builder(
        initial.revision(),
        initial.turn(),
        map.bounds(),
        initial.occupancy_policy(),
        units,
    )
    .with_match_lifecycle(initial.match_lifecycle().clone())
    .with_cities(cities)
    .with_transport_network(roads)
    .try_build()
    .unwrap();
    (world, map)
}

#[test]
fn army_supply_query_matches_actual_recovery_for_both_turn_modes_and_caps_health() {
    let rules = RulesetDefinition::standard();
    let first = player("player-1");
    let second = player("player-2");
    for mode in [GameMode::HotSeat, GameMode::Multiplayer] {
        for (connected, first_col, status, rate) in [
            (true, 3, ArmySupplyStatus::Road, 2),
            (false, 3, ArmySupplyStatus::OutOfRange, 1),
            (true, 2, ArmySupplyStatus::City, 2),
            (false, 2, ArmySupplyStatus::NoRoad, 1),
        ] {
            let (initial, map) = supply_world(mode, connected, first_col);
            let options = |state: &GameState, index: usize| {
                let unit = &state.units()[index];
                GameEngine::unit_action_options(
                    state,
                    EngineContext::canonical(unit.owner_player_id(), &map, rules),
                    UnitActionOptionsQuery::new(state.revision().get(), unit.id()),
                )
                .unwrap()
                .supply
                .unwrap()
            };
            let before = GameEngine::state_digest(&initial);
            let first_supply = options(&initial, 0);
            assert_eq!(first_supply.status, status);
            assert_eq!(first_supply.recovery_per_turn, rate);
            let second_supply = options(&initial, 1);
            assert_eq!(second_supply.status, ArmySupplyStatus::City);
            assert_eq!(second_supply.recovery_per_turn, 2);
            assert_eq!(GameEngine::state_digest(&initial), before);
            let advance = |state: GameState, actor: &aonw_domain::PlayerId| {
                let command = TurnCommand::new(state.revision().get(), actor);
                let result = GameEngine::apply_player_owned(
                    state,
                    EngineContext::canonical(actor, &map, rules),
                    PlayerCommand::EndTurn(command),
                )
                .unwrap();
                assert!(result.is_accepted(), "{:?}", result.rejection());
                result.into_parts().state
            };
            let next = advance(initial, &first);
            let second_hp = (mode == GameMode::Multiplayer).then_some(9);
            assert_health(&next, [Some(7), second_hp]);
            let following = advance(next, &second);
            assert_health(&following, [Some(7 + rate), None]);
        }
    }
}

#[test]
fn ending_a_sequential_turn_retires_stops_before_the_next_round() {
    let owner = player("player-1");
    let prior = state(GameMode::HotSeat, [], None);
    let mut dto = aonw_contract_mapping::encode_game_state(&prior);
    dto.units[0].supply_return_stop = Some(aonw_contracts::SupplyReturnStopDto::LostSight);
    let initial = aonw_contract_mapping::decode_game_state(dto).unwrap();
    assert!(initial.units()[0].supply_return_stop().is_some());
    let transition = GameEngine::apply_player_owned(
        initial,
        EngineContext::canonical(&owner, &map(), aonw_content::RulesetDefinition::standard()),
        PlayerCommand::EndTurn(TurnCommand::new(7, &owner)),
    )
    .unwrap();
    assert!(transition.is_accepted());
    assert_eq!(transition.state().units()[0].supply_return_stop(), None);
}

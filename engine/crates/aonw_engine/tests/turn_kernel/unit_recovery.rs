use aonw_domain::{
    GameMode, GameState, MovementUnits, StateRevision, Unit, UnitId, UnitKind, UnitPosture,
};
use aonw_engine::{
    CommandRejectionCode, EngineContext, FinalizeTimedOutTurnCommand, GameEngine, PlayerCommand,
    SystemCommand, SystemContext, TurnCommand,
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

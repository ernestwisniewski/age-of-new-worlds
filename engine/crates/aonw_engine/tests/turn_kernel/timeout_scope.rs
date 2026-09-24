use aonw_content::RulesetDefinition;
use aonw_domain::GameMode;
use aonw_engine::{
    CommandRejectionCode, FinalizeTimedOutTurnCommand, GameEngine, KickParticipantCommand,
    ResignParticipantCommand, SystemCommand, SystemContext,
};

use super::system_commands::three_player_state;
use super::{map, player, state};

#[test]
fn timeout_scope_matches_submission_order_and_does_not_mutate_state() {
    let p1 = player("player-1");
    let p2 = player("player-2");
    let original = state(GameMode::Multiplayer, [p1.clone()], None);
    let digest = GameEngine::state_digest(&original);
    let scope = GameEngine::timed_out_turn_scope(&original, 7)
        .expect("scope")
        .expect("pending");
    assert_eq!(scope.player_ids(), &[p1, p2.clone()]);
    assert_eq!(scope.skipped_player_ids(), &[p2]);
    assert_eq!(GameEngine::state_digest(&original), digest);
    let applied = GameEngine::apply_system_owned(
        original,
        SystemContext::canonical(&map(), RulesetDefinition::standard()),
        SystemCommand::FinalizeTimedOutTurn(FinalizeTimedOutTurnCommand::new(
            7,
            scope.player_ids(),
            scope.skipped_player_ids(),
            None,
        )),
    )
    .expect("apply prepared scope");
    assert!(applied.is_accepted());
    assert_eq!(applied.state().turn(), 8);
}

#[test]
fn timeout_scope_ignores_removed_players_and_preserves_identity_order() {
    let players = [player("z-last"), player("a-first"), player("middle")];
    for kick in [true, false] {
        let original = three_player_state(&players);
        let command = if kick {
            SystemCommand::KickParticipant(KickParticipantCommand::new(7, &players[1], "host", 0))
        } else {
            SystemCommand::ResignParticipant(ResignParticipantCommand::new(7, &players[1]))
        };
        let removed = GameEngine::apply_system_owned(
            original,
            SystemContext::canonical(&map(), RulesetDefinition::standard()),
            command,
        )
        .expect("remove participant");
        let scope = GameEngine::timed_out_turn_scope(removed.state(), 8)
            .expect("scope")
            .expect("remaining");
        assert_eq!(
            scope.player_ids(),
            &[players[0].clone(), players[2].clone()]
        );
        assert_eq!(scope.skipped_player_ids(), scope.player_ids());
    }
}

#[test]
fn timeout_scope_returns_no_work_for_sequential_submitted_or_terminal_turns() {
    let p1 = player("player-1");
    let p2 = player("player-2");
    let sequential = state(GameMode::HotSeat, [], None);
    let submitted = state(GameMode::Multiplayer, [p1.clone(), p2], None);
    assert_eq!(GameEngine::timed_out_turn_scope(&sequential, 7), Ok(None));
    assert_eq!(GameEngine::timed_out_turn_scope(&submitted, 7), Ok(None));
    let terminal = GameEngine::apply_system_owned(
        state(GameMode::Multiplayer, [], None),
        SystemContext::canonical(&map(), RulesetDefinition::standard()),
        SystemCommand::ResignParticipant(ResignParticipantCommand::new(7, &p1)),
    )
    .expect("terminal");
    assert_eq!(
        GameEngine::timed_out_turn_scope(terminal.state(), 8),
        Ok(None)
    );
    assert_eq!(
        GameEngine::timed_out_turn_scope(terminal.state(), 7),
        Err(CommandRejectionCode::StaleRevision),
    );
}

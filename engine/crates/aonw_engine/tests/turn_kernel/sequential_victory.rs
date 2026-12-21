//! Victory streaks in two-player hot seat games.

use super::*;
use aonw_domain::GameOutcomeCondition;

#[test]
fn domination_survives_handoffs_and_announces_the_threshold_once() {
    let owner = player("player-2");
    let map = map(3, vec![]);
    let game = opening(
        &map,
        victory_rules(true, false),
        [city("capital", &owner, 0, [HexCoord::new(1, 0)])],
        [],
        0,
    );
    play_five_rounds(
        game,
        &map,
        GameOutcomeCondition::Domination,
        ObjectiveState::domination_hold_turns_by_player_id,
    );
}

#[test]
fn six_stored_types_win_after_five_consecutive_turns() {
    let owner = player("player-2");
    let map = map(8, vec![]);
    let game = opening(
        &map,
        victory_rules(false, true),
        (0..6).map(|col| city(&format!("city-{col}"), &owner, col, [])),
        collection(),
        0,
    );
    play_five_rounds(
        game,
        &map,
        GameOutcomeCondition::Cultural,
        ObjectiveState::cultural_victory_hold_turns_by_player_id,
    );
}

#[test]
fn losing_territory_and_artifacts_ends_both_streaks_before_the_next_turn() {
    let map = map(8, vec![]);
    let game = opening(&map, victory_rules(true, true), [], [], 4);
    let transition = end(game, &map, &player("player-2"));
    assert_eq!(transition.state().objectives(), &ObjectiveState::default());
    assert!(!transition.state().outcome().is_terminal());
}

// The first player has finished. EndTurn now resets the first player,
// then each alternating handoff resets only the incoming player.
fn opening(
    map: &MapDefinition,
    rules: MatchRules,
    cities: impl IntoIterator<Item = City>,
    artifacts: impl IntoIterator<Item = WorldArtifact>,
    previous_hold: u32,
) -> GameState {
    let p1 = player("player-1");
    let p2 = player("player-2");
    let identity = MatchIdentity::try_new(
        rules,
        [
            participant(p1.clone(), "One"),
            participant(p2.clone(), "Two"),
        ],
        GameMode::HotSeat,
    )
    .expect("identity");
    let previous = if previous_hold == 0 {
        ObjectiveState::default()
    } else {
        let holds = BTreeMap::from([(p2.clone(), previous_hold)]);
        ObjectiveState::try_new(&identity, holds.clone(), holds, []).expect("previous holds")
    };
    state(
        map,
        identity,
        &p1,
        &p2,
        cities,
        artifacts,
        EconomyState::default(),
        previous,
    )
}

fn end(game: GameState, map: &MapDefinition, actor: &PlayerId) -> aonw_engine::DomainTransition {
    let revision = game.revision().get();
    let transition = GameEngine::apply_player_owned(
        game,
        EngineContext::canonical(actor, map, RulesetDefinition::standard()),
        PlayerCommand::EndTurn(TurnCommand::new(revision, actor)),
    )
    .expect("end sequential turn");
    assert!(transition.is_accepted(), "{:?}", transition.rejection());
    transition
}

fn play_five_rounds(
    mut game: GameState,
    map: &MapDefinition,
    victory: GameOutcomeCondition,
    counts: fn(&ObjectiveState) -> &BTreeMap<PlayerId, u32>,
) {
    let p1 = player("player-1");
    let p2 = player("player-2");
    for round in 1..=5 {
        for actor in [&p2, &p1] {
            let transition = end(game, map, actor);
            let threshold_events = transition
                .events()
                .iter()
                .filter(|event| matches!(event, DomainEvent::DominationThresholdReached(_)))
                .count();
            assert_eq!(
                threshold_events,
                usize::from(
                    victory == GameOutcomeCondition::Domination && actor == &p1 && round == 1
                )
            );
            game = transition.state().clone();
            let held = if actor == &p1 { round } else { round - 1 };
            assert_eq!(
                counts(game.objectives()).get(&p2).copied(),
                (held > 0).then_some(held)
            );
            assert_eq!(game.outcome().is_terminal(), held == 5);
        }
    }
    assert_eq!(game.outcome().condition(), victory);
    assert_eq!(game.outcome().winner_player_id(), Some(&p2));
}

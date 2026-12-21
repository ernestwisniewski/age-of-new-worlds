//! Compare orders on identical Starter worlds without imposing a win-rate target.

use aonw_domain::{PlayerId, TurnMode};
use serde_json::json;

use super::{
    STARTER,
    full_matches::{Series, play_match},
};

#[test]
#[ignore = "80 simultaneous Starter matches with mirrored starting positions"]
fn paired_turn_order() {
    let mut pairs = 0;
    let mut winner_changes = 0;
    let mut second_attacks_first = 0;
    let mut second_wins = 0;
    let mut no_attacks = 0;
    let mut draws = 0;
    let mut commands = 0;
    // Four independent batches keep the simulation bounded and the output ordered.
    let batches = [false, true].map(|swap_starts| {
        [false, true].map(|reverse_order| {
            std::thread::spawn(move || {
                let series = Series::Paired {
                    swap_starts,
                    reverse_order,
                };
                (0..20)
                    .map(|offset| play_match(STARTER, TurnMode::Simultaneous, offset, series))
                    .collect::<Vec<_>>()
            })
        })
    });
    for (swap_starts, batch) in [false, true].into_iter().zip(batches) {
        let [forward, reverse] = batch.map(|games| games.join().expect("Starter simulation"));
        for (a, b) in forward.iter().zip(&reverse) {
            assert_eq!(
                a.initial, b.initial,
                "different opening for seed {}",
                a.seed
            );
            assert_ne!(a.last_actor, b.last_actor);
            pairs += 1;
            winner_changes +=
                u32::from(a.outcome.winner_player_id() != b.outcome.winner_player_id());
            for game in [a, b] {
                let second = game.last_actor.as_str();
                let winner = game.outcome.winner_player_id().map(PlayerId::as_str);
                let attacker = game.first_attacker.as_deref();
                commands += game.verified_commands;
                second_attacks_first += u32::from(attacker == Some(second));
                second_wins += u32::from(winner == Some(second));
                no_attacks += u32::from(attacker.is_none());
                draws += u32::from(winner.is_none());
                println!(
                    "{}",
                    json!({
                        "seed": game.seed, "swappedStarts": swap_starts, "secondPlanner": second,
                        "firstAttacker": attacker, "winner": winner, "turn": game.turn,
                        "condition": format!("{:?}", game.outcome.condition()),
                        "verifiedCommands": game.verified_commands,
                    })
                );
            }
        }
    }
    println!(
        "{}",
        json!({
            "pairs": pairs, "winnerChanges": winner_changes,
            "secondAttacksFirst": second_attacks_first, "secondWins": second_wins,
            "noAttacks": no_attacks, "draws": draws, "verifiedCommands": commands,
        })
    );
}

# AI planning order and economy

For behavior 7, see the [victory and starting position trials](victory-and-starts.md).

On 21 December 2026 the planner at `d229140e` finished 25 full matches
and 80 Starter trials. The two suites verified 151,942 commands by replay.
The suites share some openings. These controlled trials cannot establish
win rates in live games.

Run the long tests explicitly from the repository root.

```sh
make test-full-matches
make test-starter-order
```

The [full-match comparison](full-matches.md) describes the packaged maps,
seats, difficulty, fog, turn modes and archived Dart run. The two commands
above use the local Rust runtime. Neither requires the archived client.

## Starter planning order

The [paired test](../../engine/crates/aonw_ai/tests/packaged_ai_start/starter_order.rs)
uses 20 seeds from 1001 through 1020 in simultaneous mode. For each seed it
plays the original opening and an opening with the two sets of starting
coordinates exchanged. Poland and Germany keep their seats and AI seeds.
Each opening runs twice, reversing the order in which the two AIs plan
each round. The test checks matching initial session stamps and reads the
first attack from verified replay commands.

| Planner stage | Second planner attacked first | Second planner won | Winner changed on reversal | Median final turn |
| --- | ---: | ---: | ---: | ---: |
| Main before changes | 80/80 | 79/80 | 39/40 | 30 |
| Defense and combat | 40/80 | 57/80 | 27/40 | 157 |
| Plus production and routes | 40/80 | 59/80 | 19/40 | 176 |
| Plus artifacts and resource agreements | 40/80 | 57/80 | 17/40 | 120.5 |

The baseline used the same test harness on the planner from `2621182a`.
The final run verified 76,833 commands. Every game included an attack.
Domination ended 56 games and score ended 24.

The first attack still came from the original player one starting
position in 78 of 80 games. That position won 33 games. Planning order
still mattered in 17 pairs. The next comparison should vary the starting
locations and countries independently on additional maps before changing
combat rules. The test checks the openings and replay integrity without imposing
a target win rate.

## Production on Dravonia

After 90 completed rounds in each AI-only match, the two seeds and both
turn modes gave the following totals across players. The baseline counts
come from the unit rosters at `2621182a`. A link is a distinct pair of
cities served by an assigned merchant route in either direction.

| Seed | Mode | Earlier merchants / all units | Current merchants / all units | Assigned merchants | Links |
| --- | --- | ---: | ---: | ---: | ---: |
| 1002 | Sequential | 76 / 112 | 11 / 47 | 11 | 11 |
| 1002 | Simultaneous | 76 / 111 | 12 / 50 | 11 | 11 |
| 1102 | Sequential | 75 / 112 | 14 / 51 | 14 | 14 |
| 1102 | Simultaneous | 74 / 112 | 16 / 54 | 16 | 16 |
| Total | Both | 301 / 447 | 53 / 202 | 52 | 52 |

[Production](../game-design/cities-and-production.md#choosing-production)
counts queued recruits toward demand. Spare cities can run projects.
[Merchants](../game-design/turn-flow-and-action-focus.md#artifacts-and-trade-routes)
prefer underserved links. An assignment alone does not measure gold earned.

## Results across five maps

The [full-match tests](../../engine/crates/aonw_ai/tests/packaged_ai_start/full_matches.rs)
verified 75,109 commands and recorded 12,932 AI turns. The busiest turn
used 19 of the 256 available commands. Of the 20 AI-only games, 18 ended
on score, one on domination and one on conquest. The five games with a
passing human ended on score four times and conquest once.

At the end of each match we counted distinct stored artifact types for
each player, then summed the counts across all players and matches.
This total rose from 14 after the economy changes to 52 after the last
two stages. No player stored more than three types at a checkpoint and
there were no cultural victories.

At least one [resource agreement](../game-design/strategic-resource-economy.md#production-and-trade)
was active at a checkpoint in five of the 25 games. Short agreements
between checkpoints can go unobserved. Counting matches also avoids
counting both trading partners as separate agreements.

Two runs agreed on all 124 full-match checkpoints and all 80 paired game
summaries after excluding elapsed planning time. These checks cover replays
produced by the tested engine. Before upgrading a live game, verify older
[behavior 6 archives](../engine-persistence.md#behavior-6) that include a
forced retreat with a queued path or a blocked merchant arrival. Both cases
now have different settlement handling.

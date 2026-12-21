# Full matches on the five packaged maps

See the [victory and starting position trials](victory-and-starts.md) for
the behavior 7 planner. The results below describe the migration baseline.

On 21 December 2026 the Rust planner finished **25 of 25 matches** under
the existing limit of 256 commands per AI turn. The busiest turn used 112.
The same scenarios at `fddb2ef0` finished only four matches. In the other
21 the planner repeatedly assigned an active merchant route until it ran
out of commands.

The [verified run](https://github.com/ernestwisniewski/age-of-new-worlds/tree/04893be8)
replayed all 126,449 commands, including human passes. Across two runs
with different save intervals, all 115 reported checkpoints agreed on
outcome, turn counters, command peaks, cities, units, military unit counts,
population, completed technologies and gold.

## Reproduce the comparison

Run from the repository root with the [local toolchains](../README.md).
The long tests are opt-in. The normal Rust suite still checks every opening
and includes small regressions for the failures below.

```sh
make test-full-matches
make test-reference-matches
```

The [Rust tests](../../engine/crates/aonw_ai/tests/packaged_ai_start/full_matches.rs)
use the Flutter maps and local scenarios. They run each map in sequential
and simultaneous mode with its packaged seed, then again with 100 added to
the seed in memory. In five more sequential games the first seat passes
and observes the other seats via `advance_ai_turn_observed`. This exercises
the local runtime without a UI, network or platform storage.

The [reference driver](../../tool/fixtures/archived_matches.dart) runs on a
temporary export of `c6473641e57eb4337218234669c361db01c45d6e` from
`../aonw`. Set `AONW_REFERENCE_REPO` to use another checkout. The default
reference run uses the five original seeds and both turn modes. For a
shorter check use `make test-reference-matches REFERENCE_SEEDS=1001`.

Both runs use Normal90, fog of war, all available seats, Utility, Normal
difficulty and AI seeds starting at 10000. Seat order is Poland, Germany,
Ukraine and France, truncated to map capacity. The observer series uses
Poland, Japan, Germany and France. Actors plan in seat order in both modes.
The turn mode determines when the engine settles orders.

In the archive, Utility uses BasicStrategy and Balanced can resolve to a
country's preferred persona. Rust uses the standard runtime profile and
Balanced directly. The archive plans a batch and can skip stale actions
or continue after a rejected order. Rust replans after each command and
fails the test on a rejection. The same seeds provide comparison cases
without guaranteeing the same decisions or random draws.

## Outcomes

Each cell gives the winning seat, condition and engine turn. The score
fallback is at turn 180, after 179 completed rounds. An earlier conquest
can finish during a round.

| Map and seed | Dart sequential | Rust sequential | Dart simultaneous | Rust simultaneous |
| --- | --- | --- | --- | --- |
| Starter 1001 | P1 score 180 | P2 conquest 36 | P1 score 180 | P2 conquest 28 |
| Dravonia 1002 | P4 score 180 | P4 score 180 | P2 score 180 | P4 score 180 |
| Myranth 1003 | P3 score 180 | P3 score 180 | P3 score 180 | P3 score 180 |
| Terenos 1004 | P2 score 180 | P3 score 180 | P2 score 180 | P3 conquest 105 |
| Verdantia 1005 | P2 score 180 | P1 score 180 | P2 score 180 | P3 score 180 |

| Rust series | Matches | AI turns | Pass only | Score | Conquest | Peak commands |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Packaged seeds | 10 | 4,912 | 505 | 7 | 3 | 35 |
| Alternate seeds | 10 | 4,577 | 412 | 6 | 4 | 112 |
| Human observer | 5 | 1,618 | 33 | 3 | 2 | 36 |

A pass-only AI turn issues just the turn command. This includes seats that
have lost their cities and units. The first-seat human passes are excluded.
The three series cover 11,107 AI turns. A sample of two seeds per map with
fixed countries cannot establish a faction advantage or a win probability.

## Development and balance

At round 15 the ten original-seed matches had 38 cities and 62 units in
Rust, compared with 40 cities and 80 units in Dart. Compare only the eight
longer games at round 90 because both Rust Starter games had ended. Those
eight games had 87 cities and 493 units in Rust, versus 111 cities and 344
units in Dart.

Dravonia merits a closer look at production. At turn 180 with seed 1002,
Rust had 128 units in sequential play and 124 in simultaneous play. Dart
had 79 and 41. With seed 1102 Rust reached 224 and 246. Track production
choices, supply and casualties per seat before changing costs. On Starter,
compare first contact and capital defense before tuning the score limit.
All four Rust AI-only games on that map ended by conquest by turn 36.

Across the 20 AI-only games, seats 1 through 4 won 2, 6, 10 and 2 times.
Seat 3 won every game on Myranth and Terenos. Seats 3 and 4 appear only on
maps with enough players. Rotate countries and starting positions to
separate map effects from player order.

## What the tests check

- A merchant with an assigned route keeps it. The planner can act with
  other units even when a hidden obstacle stops a move. It assigns one
  movement destination per unit during a bounded turn request.
- Continuous Wealth and Research projects give way to newly available
  production. A city keeps finite work in progress.
- Retreats interrupt excavation, lost units and cities release pending
  selections, and a consumed settler leaves its artifact at the city site.
- Each checkpoint reads the owning player's view, then restores the original
  observer. Output includes cities, population, units, military units,
  completed technologies and gold. `aiMicros` measures accumulated wall
  time inside AI calls and varies with the host.
- The tests verify each replay before opening a fresh session. They compare
  the entry count to commands actually dispatched, check the final session
  stamp and compare the restored view with the pre-save view. Save points
  occur after rounds 15 and 90 and when a replay window reaches 2,048
  commands at a round boundary. The last window ends at the match outcome.

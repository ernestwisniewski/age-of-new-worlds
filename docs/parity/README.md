# Migration history and reference files

The archived `aonw` client at `c6473641e57eb4337218234669c361db01c45d6e`
provided the comparison cases for the Rust engine and Flutter UI. The
[developer guide](../README.md) describes the current project.

Run `make test-expansion-workers` for the [worker production trials](expansion-workers.md).
They compare training, improvements, losses before the owner's first
order and city captures on 80 additional Starter worlds.

Run `make test-expansion-priorities` for the [combat priority trials](expansion-priorities.md).
They compare strikes against city threats, civilian losses and later
captures on 80 additional Starter worlds.

Run `make test-expansion-reinforcements` for the [reserve trials](expansion-reinforcements.md).
They compare routes to an exposed third city, actual arrivals and
artifact deliveries across 80 additional Starter worlds.

Run `make test-expansion-relief` for the [city relief trials](expansion-relief.md).
They check whether an adjacent defender can return when the owner
gets to plan, then identify the guard at the end of the round.

Run `make test-expansion-consolidation` for the [city defense trials](expansion-consolidation.md).
They compare cover, attacks and territory over the first ten turns
after each player's third foundation.

Run `make test-expansion-initiative` for the [deployment trials](expansion-initiative.md).
They track the first opposing orders and show where settlers appeared
even when the owner never had a turn to move them.

Run `make test-expansion-exits` for the [settler exit trials](expansion-exits.md).
They compare the available exits at turn start and after allied moves on
80 additional Starter worlds, in both planning orders.

Run `make test-expansion-departure` for the [settler departure trials](expansion-departure.md).
They follow the first settler trained after the second city through
two turns on 80 additional Starter worlds.

Run `make test-expansion-routing` for the [third city routing trials](expansion-routing.md).
They track return trips, losses and score finishes in both planning
orders on 80 additional Starter worlds.

Run `make test-expansion-timing` for the [third city timing trials](expansion-timing.md).
They compare waits, movement, visible threats and access through
turn 60 with replay orders and completed cities in 320 Starter games.

Run `make test-expansion-scouting` for the [first expansion scouting trials](expansion-scouting.md).
They pair opposite planning orders on 80 Starter worlds and trace
terrain discovered by workers and settlers before the second city.

Run `make test-expansion-access` for the [expansion access trials](expansion-access.md).
They record land connections when the next settler is ready, new
border claims and completed third cities on Starter and Dravonia.

Run `make test-expansion-geography` for the [Starter border trials](expansion-geography.md).
They compare access from each starting position before and after the
second cities, with ordinary fog and paired full-map discovery.

Run `make test-expansion-balance` for the [third city trials](expansion-balance.md).
They compare known sites, settler movement and completed foundings
by starting position on 40 additional Starter worlds.

Run `make test-settler-defense` for the [settler defense trials](settler-defense.md).
They trace recruitment, movement before a loss and the timing of the
third city in 320 games on two sets of 40 Starter worlds.

Run `make test-founder-protection` for the [founder protection trials](founder-protection.md).
They record the enemies visible after submission and identify who
interrupted an accepted founding order on 40 additional Starter worlds.

Run `make test-expansion-safety` for the [expansion safety trials](expansion-safety.md).
They trace visible threats and distinguish a founding order from a
completed second city on 80 Starter worlds.

Run `make test-capital-openings` for the [capital production trials](capital-openings.md).
They compare first worker and settler timing, early casualties and the
effect of reversing the planning order on 40 Starter worlds.

Run `make test-settler-visibility` for the [Starter discovery trials](settler-visibility.md).
These compare reachable sites for each side's first additional settler
with ordinary fog, full maps and partial knowledge of two locations.

Run `make test-starter-openings` for the [Starter expansion trials](starter-openings.md).
They track the first attack, settler loss, fortification and the turn each
side founded its second city across 160 paired openings.

Run `make test-start-rotation` and `make test-start-validation` to compare
both AI orders without moving resources or artifacts. The [victory and
starting position results](victory-and-starts.md) cover Starter and Dravonia.
The [earlier AI trials](ai-planning.md) use `make test-starter-order` and
the original coordinate swap.

The [full-match comparison](full-matches.md) covers both turn modes on
the five packaged maps, AI turn limits and replay verification. Run
`make test-full-matches` for Rust and `make test-reference-matches`
for the archived Dart engine.

## What the comparisons covered

- Opening a match from the menu on five maps, founding a city, producing a
  worker, saving, replaying and reconnecting online.
- Comparing the map, fog, unit orders, city labels, research tree and dialogs
  at phone, tablet and desktop sizes. The [popup captures](m2/popups/) include
  before and after images. They use Polish at 390 × 844 and normal text size.
- Separating rule checks and player visibility in Rust from focus, sorting,
  artwork and wording in Flutter. Translation corrections were intentional.

The reports at [revision 34448a99](https://github.com/ernestwisniewski/age-of-new-worlds/tree/34448a992eee80e122fcccd5ef32fc91c9c4c0be/docs/parity)
include the plan, acceptance matrix, field maps, benchmarks and visual comparisons.
To read a report offline, use the same revision in Git.

```sh
git show 34448a99:docs/parity/migration-plan.md
git show 34448a99:docs/parity/migration-scenarios.md
git show 34448a99:docs/parity/m2-visuals.md
git show 34448a99:docs/parity/m2-popups.md
```

The same revision contains the [projection measurements](https://github.com/ernestwisniewski/age-of-new-worlds/blob/34448a992eee80e122fcccd5ef32fc91c9c4c0be/docs/recipient-projection-performance-review.md)
and [device benchmark notes](https://github.com/ernestwisniewski/age-of-new-worlds/blob/34448a992eee80e122fcccd5ef32fc91c9c4c0be/docs/performance-benchmarks.md).
Those results apply to the recorded builds. Open checks included supply costs,
long games and victory paths, two-client recovery, upgrade and rollback,
physical controllers, device rendering and movement-camera memory use.

## Reproduce a comparison

`make start-assets-test` checks the packaged scenarios and the image manifests
in `reference-*/`. Flutter pixel tests read `static-sprite-pixels.json` and
`unit-sprite-pixels.json` directly. Keep these files in place.

For comparisons with the archived game, keep its Git repository at `../aonw`
or set `AONW_REFERENCE_REPO` to its absolute path. Run `make test-reference-start`
for opening scenarios or `make test-reference-m2` for the board and HUD.
The [capture scripts](../../tool/reference/) use the pinned revision.

Match the map, seed, turn, player, language, viewport, pixel ratio, text size,
camera and animation time before comparing images. Record the two revisions
and explain differences. Verify input and animation separately on hardware.

## Hex inspection vectors

The [fixture generator](../../tool/fixtures/generate_hex_inspection_reference.dart)
uses the archived Dart rules at the pinned revision above. With dependencies
resolved in that checkout, run this from the current repository root.

```sh
dart --packages=../aonw/.dart_tool/package_config.json tool/fixtures/generate_hex_inspection_reference.dart
```

Compare the output with the [committed vectors](../../engine/fixtures/hex_inspection/reference_assessments.json).
The Rust tests and CI read the committed file directly.

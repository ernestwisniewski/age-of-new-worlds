# Choosing between a civilian raid and city defense

A guard can give up a civilian attack to protect a nearly lost city.
In 4,000 Starter games with city events, early losses of older cities
after expansion fell from six to two. The four gains came from one
repeated opening. Across all 5,120 games, seven winners changed.
Each change favored the player who sent the guard home.

## When the guard should return

The [reserve trials](expansion-reinforcements.md#next-comparison) found a
warrior that could reach a nearly lost city but attacked a worker instead.
Replaying the opening from the start reveals two earlier chances to
redirect the same warrior. The timing matters.

On Starter worlds 1402, 1628 and 3905, swap the seats and let the north
plan first. The south owns two cities. Its warrior at (2, 3) can reach
the empty center at (1, 3) for two of its six movement units.

| Turn | What the south sees | Accepted order |
| ---: | --- | --- |
| 41 | A northern warrior has attacked the city from (1, 2). | Strike that warrior. |
| 42 | The city has four hit points. | Kill a worker at (3, 2). |
| 43 | The city has two hit points. A worker is due at settlement. | Kill another worker at (3, 2). |
| 44 | The northern warrior killed the new worker on the center. The city has three hit points. | Return to (1, 3). |

A trial using only a four-point threshold first changed play on turn 42.
A three-point threshold alone first changed play on turn 43.
The north won all three games under each trial. Both gave away two
southern wins. These pilots are excluded from the comparison below.

The [planner](../../engine/crates/aonw_ai/src/policy_actions/tactical.rs)
first ranks legal attacks as usual. Only a selected civilian attack can
give way to a [return to the city](../../engine/crates/aonw_ai/src/actions/garrison/priorities.rs).
A strike against a direct threat, another combatant or a city keeps its
priority. The decision uses the player's current view with fog enabled.

- The attacker must be an adjacent, ready ground guard that has not
  moved. Exclude guards in friendly centers, units with queued paths,
  artifact carriers and armies carrying a settler.
- An empty friendly center must have at most three hit points and a
  visible enemy military unit next to it. A basic warrior can deal four
  damage, enough to take a three-point city even after one point of
  recovery. This is a conservative threshold for the opening.
- Check the weakest city first, breaking ties by city ID. Require a
  legal move this turn. As in ordinary movement, keep movement in
  reserve if an enemy can attack the destination.
- If the center is outside immediate attack range, leave it free for
  a unit forecast to finish by settlement. Ships launch on the coast.
  If an enemy can already strike, the recruit would arrive too late.

There is no turn limit or city count in the rule. The planner checks
the position again after each order. In the three original games, the
first different accepted order was number 272. The third city was
still founded at (2, 6) on turn 44.

## Following the same city

The table gives the turn when (1, 3) fell and each game ended.

| World | Capture before | Capture after | Finish before | Finish after | Winner under both policies |
| ---: | ---: | ---: | ---: | ---: | --- |
| 1402 | 45 | 83 | 180 | 180 | South |
| 1628 | 45 | Held to the end | 163 | 91 | South |
| 3905 | 45 | 83 | 180 | 180 | North |
| 4214 | 45 | 90 | 57 | 102 | North |

World 4214 is a fourth instance in the new sample. Treat these as
repetitions of one opening. Three defenses bought time and one kept
the city until victory. In 1402 the south won on the last turn in
both games. The victory condition changed from score to domination.

Two later decisions in the detailed sample illustrate the wider
effect. On 4024 the guard gave up a merchant attack on turn 82.
Its city changed hands once on turn 89, previously three times on
turns 84, 85 and 93. On 4135 the northern guard returned to a
one-point city on turn 117. The south previously captured it on
turn 118 and won on turn 130. The north held it and won on turn 172.

## Counting attacks and losses

The [duel observer](../../engine/crates/aonw_ai/tests/packaged_ai_start/priorities.rs)
takes the owner's view at the start of planning. Match accepted unit
attacks to visible enemies by turn, actor and target ID. An immediate
threat has an owned center in its attack range. An adjacent military
unit may have already spent its attack. The groups overlap. A unit
threatening several cities counts once per attack within each group.

Count a kill only when the target dies in the same receipt. A retreat
or the attacker's death does not qualify. Count civilian deaths by the
victim's kind at the time of the event. A replacement can reuse an ID.
Record every capture by city and turn, including recaptures.

We recorded both policies in 1,280 games with detailed combat data.
The first 960 include the original cases. The new 320 contain 4214.
Counts refer to events except where the row specifies games.

| Measure | Previous policy | City defense |
| --- | ---: | ---: |
| Attacks on immediate threats through turn 45 | 909 | 909 |
| Targets killed by those attacks | 1 | 1 |
| Attacks on adjacent military units through turn 45 | 1,073 | 1,073 |
| Targets killed by those attacks | 3 | 3 |
| Worker deaths through turn 45 | 10,997 | 10,993 |
| Settler / merchant deaths through turn 45 | 183 / 68 | 183 / 68 |
| Captures through turn 45 | 6 | 2 |
| Captures through turn 60 | 42 | 38 |
| Captures through turn 90 | 234 | 231 |
| Captures over complete games | 625 | 621 |
| Games with any capture | 521 | 520 |
| Attacks on immediate threats / kills over complete games | 4,953 / 674 | 4,959 / 676 |
| Attacks on adjacent military units / kills over complete games | 6,332 / 558 | 6,337 / 555 |
| Worker deaths over complete games | 63,459 | 63,424 |
| Settler / merchant deaths over complete games | 7,275 / 15,987 | 7,293 / 15,997 |

By turn 45, guards had passed up four worker kills and prevented
four captures.
Over complete games, worker losses fell by 35 while settler and
merchant losses rose by 18 and 10. Different match lengths change
the number of opportunities for combat. On 1508 the south kept its
older city under both policies, captured the northern capital on
turn 95 under the new policy and won 34 turns earlier. Seven of the
1,280 records changed.

Both runs recorded 2,716 artifact deliveries by turn 45. By turn 90
the count rose from 4,443 to 4,448. At the end it rose from 4,702
to 4,711.

## Early losses after expansion

In the 4,000 games with city events, follow each [third foundation](expansion-consolidation.md#the-first-ten-turns)
through the end of its tenth subsequent turn. Both policies recorded
3,951 foundations. The number of complete windows depends on when
each match ends.

| Measure | Previous policy | City defense |
| --- | ---: | ---: |
| Third cities attacked | 754 | 754 |
| Third cities captured / destroyed | 4 / 0 | 4 / 0 |
| Foundations followed by an attack elsewhere | 620 | 617 |
| Foundations followed by a loss elsewhere | 6 | 2 |
| Complete windows | 3,939 | 3,941 |
| Complete windows ending with less territory | 10 | 6 |

The four avoided losses are the games in the opening table. The other
six losses occurred on the same turns. No new window recorded a loss.
The result is sensitive to how often that southern opening occurs.

## Results across 1,280 Starter worlds

| Measure | Previous policy | City defense |
| --- | ---: | ---: |
| Northern wins in 5,120 games | 2,681 | 2,682 |
| First planner wins | 2,591 | 2,588 |
| Reversals in 2,560 pairs | 1,205 | 1,202 |
| Northern / southern third city by turn 45 | 2,447 / 2,095 | 2,447 / 2,095 |
| By turn 60 | 2,560 / 2,326 | 2,560 / 2,325 |
| By turn 90 | 2,604 / 2,410 | 2,604 / 2,409 |
| Games with a settler loss by turn 30 | 70 | 70 |
| By turn 45 | 572 | 572 |
| By turn 60 | 1,431 | 1,432 |
| Reached turn 180 | 1,188 | 1,190 |
| Median finishing turn | 134 | 134 |
| Replay-verified commands | 5,129,492 | 5,134,175 |

Twenty-five games differed in at least one previously recorded field.
In their replays the first different order always replaced a lethal
attack with a move to a city. The targets were 22 workers, two settlers
and a merchant. In ten games the guard prevented a capture for the
rest of the match. In eleven the city fell later. In four the owner
kept the city from the decision to the end under both policies.

All seven changes of winner favored the returning guard's side.
Four favored the north and three the south. Five pairs stopped
reversing the winner when planning order changed and two started.
Fifteen games lasted longer, five ended earlier and the remainder
finished on the same turn. There were no draws.

Four more games saw the return on turn 44 before the third city
was founded. On 2114, 2407 and 2739 the south founded its third city
on turn 50, one turn later. On 3513 the south held (1, 3) until
turn 160 but lost a settler on turn 52. Its third foundation moved
from turn 48 to 103. The north still won. Keep this case when
comparing protection for replacement units.

| Sample | Northern wins before / after | First planner wins before / after | Reversals before / after |
| --- | ---: | ---: | ---: |
| Previous 4,800 games | 2,510 / 2,510 | 2,440 / 2,438 | 1,122 / 1,118 |
| New 320 games | 171 / 172 | 151 / 150 | 83 / 84 |

Repeat the [paired bootstrap](expansion-initiative.md#sensitivity-to-world-selection)
with 1,280 sorted worlds, 10,000 resamples and seed 3301. Retain all
four games of each drawn world for both policies. Use pairs for the
reversal denominator and individual games elsewhere.

| Change in percentage points | Observed | Central 95% of resamples |
| --- | ---: | ---: |
| Northern wins | +0.02 | −0.08 to +0.12 |
| First planner wins | −0.06 | −0.16 to +0.04 |
| Reversals | −0.12 | −0.31 to +0.08 |

The results support the local defense decision. They give little
evidence of a change in the overall advantage of either start or
planning slot.

## Other maps and discovery

The 40 Dravonia duels kept the same winners and finishing turns.
One record changed. On 2105, order 1,346 moved a warrior to the
captured city at (12, 5) on turn 118. That city previously changed
hands twice on turn 119 and twice on turn 121. The new guard's side
held it and took three more cities. The opponent lost its first
settler on turn 135. The game still ended on turn 180 with the
same winner. Total verified commands rose from 95,401 to 95,436.

All 160 extra discovery results matched. The 25 full matches across
five maps matched at all 124 checkpoints after sorting parallel runs
and excluding elapsed time. They recorded 79,912 commands, 21 score
wins, three domination wins and one conquest.

## Reproduction

Use `c630c1d6` for the previous policy with combat observations and
`087ab87d` for the guard decision. Commit `fb611c21` adds the worker
observation below. Use ordinary fog and fixed countries. Pair games
by `seed`, `swappedStarts` and `secondPlanner`. The first authored start
is north. The new seeds are 4101–4140 and 4201–4240.

```sh
make test-expansion-priorities test-expansion-reinforcements
make test-founder-protection test-capital-openings test-expansion-safety
make test-expansion-relief test-expansion-consolidation
make test-expansion-balance test-expansion-departure
make test-expansion-initiative test-expansion-exits test-expansion-routing
make test-settler-defense test-starter-openings
make test-expansion-geography test-expansion-access
make test-expansion-scouting test-expansion-timing
make test-full-matches
```

The first two lines give 1,280 games. Under `priorities`, count
`immediate` and `adjacent` entries separately, then filter by `killed`.
Count `civilianLosses` by kind and `captures` by city. Include events
on the cutoff turn. The first six lines give 4,000 games with
`consolidation` data. Add the 160 ordinary geography games and 320
each for access, scouting and timing to reach 5,120. Keep Dravonia,
extra discovery and the full matches separate.

The comparison reuses the [previous 4,800 results](expansion-reinforcements.md)
for fields already recorded. Repeating the 960 older games in the
combat sample reproduced every common field. The first different
orders and later ownership changes come from replaying the 25 games
with changed records. We repeated the first 1,280 games run before
adding the ship and immediate attack checks. Every recorded field
matched in those repeats.

## Next comparison

Look at repeated worker production in cities exposed to attack.
For the 320 games from `make test-expansion-priorities` on the current
policy, compare `priorities.civilianLosses.worker` with
`priorities.workersLostBeforeOrder`. Use the producing city's owner
when training finishes. A worker is exposed from completion until
the owner's first accepted order of any kind. The window starts after
the submission that produced the worker and survives a save. Group
losses by game and city. The last column counts each game once.

| Through turn | Worker deaths | Before first owner order | Games affected | Games with at least two such losses from one city |
| ---: | ---: | ---: | ---: | ---: |
| 45 | 2,709 | 823 | 253 | 215 |
| 60 | 5,034 | 1,439 | 269 | 243 |
| 90 | 9,373 | 2,941 | 281 | 262 |
| End | 16,168 | 5,992 | 286 | 268 |

All 823 losses before the owner's first order through turn 45 belonged
to the second planner. When the north planned second it lost 580
workers this way across all 160 games. The city at (5, 1) accounted
for 569 of those losses. When the south planned second it lost 243
workers this way in 93 of its 160 games.

Compare a safer production site for replacement workers when another
city can train one. Keep the first worker, existing queues and the
option to train under pressure when every city is threatened. Track
completed improvements, production delays, city losses and planning
order together. A worker can absorb a strike that would otherwise
hit a city, as on turn 44 in the original opening.

The [worker production trials](expansion-workers.md) follow those
orders through training and compare work completed in both empires.

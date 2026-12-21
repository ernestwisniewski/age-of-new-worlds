# Checking recorded matches across engine builds

Keep the original archives and a copy of the recording engine. The
[replay verifier](../../engine/crates/aonw_local_runtime/examples/verify_replay.rs)
uses the standard ruleset and leaves the input files untouched. Run it from
the repository root with the map used to record the match.

```sh
cargo run --locked --manifest-path engine/Cargo.toml -p aonw_local_runtime \
  --example verify_replay -- \
  clients/aonw_flutter/assets/maps/aonw2_starter/map.json replay.json save.json
```

Omit `save.json` unless the save was captured immediately after the final
recorded command. The verifier checks the replay receipts, restores the
optional save and compares its session stamp and event offset with the
replay result. A failure exits with a nonzero status.

Run the same command on both builds with the same input files. For an older
checkout that predates the example, copy just the example source into the
same location there. Compare command count, final revision, event offset and
state digest. A behavior mismatch requires the matching engine. Editing the
archive header can hide a difference in the rules.

## Behavior 6 trials on 21 December 2026

Both `2621182a` and `0dcee793` used behavior 6. The same three external
Starter recordings verified on both builds with identical results.

| Commands | Final revision | Event offset | State digest prefix |
| ---: | ---: | ---: | --- |
| 78 | 78 | 167 | `b24da816915d` |
| 84 | 84 | 177 | `3dca6fe0b608` |
| 395 | 475 | 830 | `c652d49978e6` |

The third recording also matched its final save. Both builds rejected a
different final save, a different map and a replay from behavior 5.

A separate controlled test exposed a compatibility break. In the
[retreat case](../../engine/crates/aonw_local_runtime/tests/combat_runtime/common.rs)
the defender at (1, 0) had a queued step to (1, 1) before the archer attacked.
The old engine verified its own attack receipt, yet neither build could
load the resulting save because the queued path still began at (1, 0).
The newer build cleared the path, verified its own replay and restored its
save. It rejected the old attack receipt at segment 0, entry 0 with
`ReplayResultMismatch`.

The [merchant arrival cases](../../engine/crates/aonw_engine/tests/turn_kernel/merchant_arrival.rs)
used both a one-way order and a cyclic route. When the foreign occupant
was visible, the older build aborted settlement and produced no successful
receipt. The newer build completed settlement with the order pending.
When the occupant was hidden, both older receipts verified on the newer
build. These cases show why several successful recordings alone cannot
establish compatibility for every command.

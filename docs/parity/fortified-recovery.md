# Fortified health recovery

Reference: `flame_4x` at `c6473641e57eb4337218234669c361db01c45d6e`,
`packages/aonw_core/lib/game/domain/unit/unit_fortification_rules.dart` and
`lib/game/domain/movement/unit_movement_turn_rules.dart`.

The reference's Heal control starts the existing fortification command. At each
new owner turn, a fortified wounded unit recovers one health point and retains
fortification with zero movement. Full health is represented by absent explicit
health. Cancelling fortification stops subsequent recovery. The reference emits
no separate healing event.

Rust performs recovery during its existing scoped movement reset, after worker,
production and artifact phases. Sequential play resets only the incoming
player's units. Simultaneous play resets the required active participants after
settlement; an intermediate submission does not run recovery. The current
effective maximum comes from the shared native combat profile, including army
composition and persistent modifiers.

`unit_can_heal` exposes the injury fact separately from command availability.
Missing explicit health, explicit health at or above the maximum, and units
without a positive health deficit do not recover. Active units do not recover.
Fortified units with explicit health require a valid native maximum; a missing
definition rejects the enclosing turn atomically. Recovery preserves unrelated
unit state and uses the existing turn diff, digest and save/replay pipeline.

The durable engine fingerprint advances from behavior 4 to 5 because replaying
future turns can now produce different health. Persistence schema 3 retains its format. Client API 47 exposes the native
injury and active-order facts used by the toolbar. Native host API 11 carries
persisted behavior identity through live boundaries and shares these queries. The existing archive policy
rejects other behavior fingerprints; it does not reinterpret behavior-4
archives using the new rules. Rust fixture authors regenerate their own
current-behavior saves.

Live player, system and timeout transitions, queries and checkpoint projection
validate the match's stored behavior identity in Rust before restoring state.
The required nullable host field preserves historical missing identity instead
of inferring compatibility. Lobby activation uses the same guarded native
checkpoint boundary; replay retains its strict validation. Existing online
matches have not been migrated or deployed. See `docs/multiplayer-protocol.md`.

With [client API 49](active-unit-orders.md), Flutter combines the native
injury fact and projected posture to choose Heal, Stop healing or Stop
fortifying. Heal starts the existing
fortification command. Flutter does not calculate the health deficit, recovery
amount, turn scope or maximum health.

Verification covers native injury/recovery helpers, scoped turn-kernel
transitions, atomic failure, and real client-protocol save/reopen/replay. The
Rust-authored `engine/fixtures/recovery/fortified_recovery.json` records two
owner turns: player 2 recovers from 9 HP to implicit full health, then player 1
recovers from 7 to 8 HP. The existing army and merchant save authors regenerate
their behavior identity without changing their canonical state or digest.

Two complete portable performance reports retain the same 300-workload census,
signatures and structural ceilings as the existing baseline. This gate covers
the registered workloads; it does not qualify wounded-unit latency on physical
devices. No performance baseline was increased.

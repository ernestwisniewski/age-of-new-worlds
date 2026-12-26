# Rust engine

![A brass model of the solar system beside a drawing of its gears.](../docs/images/orrery.jpg)

The same rules drive local play, multiplayer, AI turns and replay.
Run `make engine-check` from the repository root for Rust formatting, Clippy,
tests, documentation, release compilation and architecture checks.
`make engine-quality-check` adds the Dart client and portable benchmarks.

## Follow a command

1. [Contracts](crates/aonw_contracts/src/) describe requests and responses.
   [Contract mapping](crates/aonw_contract_mapping/src/) converts them into domain types.
2. [Game rules](crates/aonw_engine/src/) validate the command against the
   [state](crates/aonw_domain/src/) and [content](crates/aonw_content/src/).
   A rejected command leaves state, revision and replay unchanged.
3. [Projection](crates/aonw_projection/src/) constructs each player's view.
   The [local runtime](crates/aonw_local_runtime/src/) manages the session.
   The [server runtime](crates/aonw_server_runtime/src/) handles one transaction
   at a time with state supplied by Serverpod.

## Trace a partial move

In the [movement test](crates/aonw_engine/src/movement/transition_tests.rs),
a warrior starts at `(0, 0)` and targets `(3, 0)`. Run the test from the
repository root. This uses the SDK from `make bootstrap-start` if present,
or the [pinned toolchain](rust-toolchain.toml) on your path.

```sh
(
  if [ -x .toolchains/cargo/bin/cargo ]; then
    export CARGO_HOME="$PWD/.toolchains/cargo" RUSTUP_HOME="$PWD/.toolchains/rustup"
    export PATH="$CARGO_HOME/bin:$PATH"
  fi
  cd engine && cargo test --locked -p aonw_engine --lib partial_move_rebases
)
```

Step through [`apply_move_unit`](crates/aonw_engine/src/movement/transition.rs).
The warrior spends its remaining movement at `(1, 0)`. The queued path now
starts there with zero accumulated cost and still targets `(3, 0)`.
Compare this result with the [Flutter preview and animation](../docs/README.md#how-a-move-works).

## Other entry points

| Task | Crates |
| --- | --- |
| Change AI planning | [`aonw_ai`](crates/aonw_ai/) |
| Debug a client binding | [Flutter](crates/aonw_flutter/) · [Godot](crates/aonw_godot/) · [Serverpod](crates/aonw_server_native/) |
| Edit or compile maps | [Authoring](crates/aonw_map_authoring/) · [Workbench](crates/aonw_map_workbench/) · [Compiler](crates/aonw_map_compiler/) |
| Add a test case | [Test helpers](crates/aonw_testkit/) · [Fixtures](fixtures/) |

See [engine checks](../docs/engine-quality.md), [persistence](../docs/engine-persistence.md),
[performance](../docs/performance-benchmarks.md) and
[architecture decisions](../docs/adr/README.md).

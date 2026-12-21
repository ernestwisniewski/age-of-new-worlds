# Engine checks

Start with the [Rust workspace](../engine/README.md). A rule change should
produce the same result for a given state, command, content and trusted input,
whether it runs locally, online or during replay.

## What to verify

- **Rules** — Keep clocks, random system input, files, networking and UI
  out of pure engine crates. Pass the required inputs explicitly.
- **Commands** — Test success and rejection. Check state, events and evidence
  against independent expectations. A rejected command leaves the state,
  revision, replay and projections intact.
- **Queries** — Check the player and revision before returning a result.
  Exercise stale inputs and hidden information. For example, an unseen
  foreign city must never remove a visible suggestion from city planning.
- **AI** — `advanceAiTurn` requires `standard` or `batterySaver`. Battery
  saver halves the search iterations, nodes and depth within their minimums.
  Difficulty, seed, legal moves and the command budget stay fixed. Replay
  records the executed commands and results.
- **Compatibility** — Update strict readers, writers, fixtures and affected
  callers together. Check [save and replay](engine-persistence.md) and
  [network compatibility](multiplayer-protocol.md#changing-the-protocol)
  separately from changes to the presentation.

## Checks from the repository root

`make engine-quality-check` runs the following groups.

| Command | Coverage |
| --- | --- |
| `make rust-check` | Formatting, Clippy, workspace tests, Rustdoc and release compilation |
| `make engine-architecture-check` | [Dependency, complexity and unsafe code limits](../engine/quality/architecture_policy.json) and negative tests |
| `make engine-client-test` | Dart protocol tests and native Flutter smoke tests |
| `make engine-performance-check` | [Deterministic workloads and budgets](performance-benchmarks.md) |

Use `make engine-check` for the first two groups. Run the affected
[client and server checks](../CONTRIBUTING.md#choose-a-check) as well.
See [engine ownership](adr/0008-engine-ownership.md) for the design constraints.

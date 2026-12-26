# Developer guide

![A brass compass, quill and ink rest on a chart of the islands.](images/chart.jpg)

[macOS setup](#macos-setup) · [Browser](web.md) · [Local multiplayer](#local-multiplayer) · [Godot](../clients/aonw_godot/README.md) · [Find a guide](#find-a-guide) · [Trace a move](#how-a-move-works)

## Run the game

For a first game, try **Single player** or **Hotseat** on macOS or in the
[browser](web.md). Only [local multiplayer](#local-multiplayer) needs Docker.
Use [Godot](../clients/aonw_godot/README.md) for map editing. The dashed
branch marks a future option. Run all `make` commands from the repository root.

```mermaid
flowchart TD
  accTitle: Choose Flutter for play or Godot for map editing
  accDescr: Flutter runs in the browser or as a macOS app with optional local multiplayer. Godot offers the Map Workbench today. The 3D game client is planned.
  Target["Flutter and Rust SDKs"] -->|Browser| Web["make web-setup"]
  Target -->|macOS app| App["make bootstrap"]
  Web --> Serve["make run-web"]
  App -->|Single player or Hotseat| Play["make flutter-client-run"]
  App -->|Local multiplayer| Setup["Docker + .env"]
  Setup --> Online["make local"]
  Godot["Godot"] --> Editor["Map Workbench"]
  Godot -. Planned .-> Game["3D gameplay"]
  classDef default fill:#F7EDD6,stroke:#B58A45,color:#132D42
  classDef launch fill:#122B42,stroke:#D6A652,color:#FFF1CF,stroke-width:2px
  class Serve,Play,Online,Editor launch
```

### macOS setup

Install Git, Make, Python 3, Xcode and CocoaPods. Choose one way to set up the SDKs.

- **Apple Silicon** — `make bootstrap-start` installs the pinned SDKs under
  `.toolchains/` and runs the opening tests. Make finds them automatically.
- **Existing SDKs** — Match [Flutter](../.fvmrc) and [Rust](../engine/rust-toolchain.toml).
  Flutter includes Dart. Make uses `.fvm/flutter_sdk` if present.
  Check `flutter doctor` and `rustc --version` from the repository root.

Fetch the locked dependencies and launch the macOS app.

```sh
make bootstrap
make flutter-client-run
```

Choose **Single player** or **Hotseat** from the menu. Open **Starter**,
select the settler and preview a city site. Both modes work without
a server. The native build requires the target OS and architecture to match
the host.

## Other options

- **Browser** — With Flutter, Rust, rustup and Python 3.10+, run `make web-setup`
  once, then `make run-web`. Open <http://127.0.0.1:7357>.
  See [browser setup and tests](web.md).
- **Map editor** — See [Godot and Terrain3D](../clients/aonw_godot/README.md)
  for editor setup and the current native gameplay limitation.
- **Rust only** — Run `make engine-check` with Rust and Python 3.
  This check skips Flutter and Serverpod setup.

## Local multiplayer

After `make bootstrap`, start Docker with Compose. If you have no `.env` yet, copy
[`.env.example`](../.env.example) to `.env`. Replace all `replace-with-` values.
Use the same password for `POSTGRES_PASSWORD` and `SERVERPOD_DATABASE_PASSWORD`.

```sh
make local
```

This starts the API at <http://127.0.0.1:8080>, creates four test accounts
and launches Flutter. Sign in as `test1@example.test` through `test4@example.test`
using `AONW_SEED_PASSWORD` from `.env`. The domain comes from `AONW_SEED_EMAIL_DOMAIN`.

Use `make local-start` for the server and accounts alone. Run
`make local-multiplayer-smoke` to test the API. Stop the stack with
`make local-down` to keep the database volume.

## Find a guide

| I want to… | Start here |
| --- | --- |
| Make my first change | [Checks, generated code and pull requests](../CONTRIBUTING.md) |
| Change a rule or AI behavior | [Rust workspace](../engine/README.md) · [Gameplay and UI](game-design/README.md) · [Engine checks](engine-quality.md) |
| Work on a screen, controls or translations | [Flutter and Flame](../clients/aonw_flutter/README.md) · [Client boundaries](../clients/README.md) |
| Edit maps or starting positions | [Maps and scenarios](../content/README.md) · [Map Workbench](../clients/aonw_godot/README.md) |
| Debug an online match | [Lobbies and multiplayer](multiplayer-protocol.md) · [Match history](match-history.md) · [Sign-in providers](serverpod-social-auth-setup.md) |
| Change saves or replay | [Persistence](engine-persistence.md) · [Replay receipts](adr/0017-recipient-facts-and-replay-receipts.md) |
| Investigate a test failure | [End-to-end tests](critical-e2e.md) · [Performance](performance-benchmarks.md) · [Static analysis](static-analysis.md) · [Architecture limits](architecture-budgets.md) |
| Understand a design decision | [Architecture decisions](adr/README.md) |

## How a move works

Select a warrior and preview a distant tile. Cancel the preview, then
repeat and confirm. Only the second attempt should send a move order.

1. **Preview.** In [`EngineMovementGateway`](../clients/aonw_flutter/lib/features/map/infrastructure/engine_movement_gateway.dart),
   `reachable` asks which tiles the unit can reach and `routePlan` asks
   for a path. Flame draws the preview. Both queries leave the game unchanged.
2. **Confirm.** `moveUnit` sends the unit ID, target hex and `expectedRevision`.
   The [local runtime](../engine/crates/aonw_local_runtime/src/command_dispatch.rs)
   and the [online host](../engine/crates/aonw_server_runtime/src/host.rs)
   both call the [Rust movement rules](../engine/crates/aonw_engine/src/movement/transition.rs).
   If only one mode fails, check the [Dart binding](../packages/aonw_engine_client/README.md)
   for local play or the [Serverpod transaction](multiplayer-protocol.md#command-flow)
   and [native host](../packages/aonw_server_native/README.md) for online play.
3. **Display.** Rust builds a separate view for each player. This **projection**
   hides private orders and unseen units. Flutter applies the changes and
   Flame animates only the [steps visible to that player](game-design/movement-and-route-preview.md#animation).

An accepted order can leave part of the route queued. [Run the partial move
test](../engine/README.md#trace-a-partial-move) to see where the warrior stops.

## Release and operations

- [macOS release](../clients/aonw_flutter/docs/release.md) · [Browser build](web.md) · [Privacy](../clients/aonw_flutter/docs/privacy.md) · [Store artwork](marketing/README.md)
- [Server and website deployment](build-and-deploy.md) · [Staging checks](multiplayer-testflight.md) · [Scaling](multiplayer-scale-out.md)
- [Failure drills](multiplayer-chaos-alerts.md) · [Backups and restore](postgres-backup.md) · [Data retention](data-retention.md)

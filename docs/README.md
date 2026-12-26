# Developer guide

![A brass compass, quill and ink rest on a chart of the islands.](images/chart.jpg)

## Run the game

Run commands from the repository root. For local play on macOS, install
Git, Make, Python 3, Xcode and CocoaPods. Choose one way to set up the SDKs.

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

- **Browser** — With Flutter, Rust and Python 3.10+, run `make web-setup`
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

1. Flutter asks which tiles a unit can reach. Rust returns the tiles and
   costs for the current player and revision. Flame draws the preview.
2. On confirmation, Rust checks the command against the current game state.
   Local play uses the [Dart binding](../packages/aonw_engine_client/README.md).
   Online, Serverpod authenticates the player and calls the
   [Rust host](../packages/aonw_server_native/README.md) inside a transaction.
3. Rust builds a separate view for each player. This **projection** hides
   private orders and unseen units. The client applies the returned changes
   and animates the move.

## Release and operations

- [macOS release](../clients/aonw_flutter/docs/release.md) · [Browser build](web.md) · [Privacy](../clients/aonw_flutter/docs/privacy.md) · [Store artwork](marketing/README.md)
- [Server and website deployment](build-and-deploy.md) · [Staging checks](multiplayer-testflight.md) · [Scaling](multiplayer-scale-out.md)
- [Failure drills](multiplayer-chaos-alerts.md) · [Backups and restore](postgres-backup.md) · [Data retention](data-retention.md)

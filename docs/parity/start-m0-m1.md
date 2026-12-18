# M0 and M1 · Starting a match

Status as of December 17, 2026. The [plan](migration-plan.md) describes the baseline before these changes. The [acceptance matrix](migration-scenarios.md) also covers later milestones.

## Baseline

The archive is revision `c6473641e57eb4337218234669c361db01c45d6e` in `../aonw`. At revision `c7d2321f344c15e434dc0de6635562d90887b668` of the target project, each of the 16 players across five maps received a commander with an empty army. None had a settler. The [asset check](../../tool/test_start_assets.py) reproduced five failures before the scenario changes.

Version 1 preserves the author's unit list and existing scenario hashes. The separate preview scenario `aonw2_starter.json` remains in that format. Existing saves and replays retain their recorded state, including the old unit placement.

## New starting rules

Version 2 of the [packaged scenarios](../../clients/aonw_flutter/assets/scenarios/) requires a positive 32-bit `startSeed`. The map author sets the warrior and settler coordinates. [Validation](../../engine/crates/aonw_content/src/scenario/roster.rs) checks the roster, terrain, adjacency, objectives and minimum city spacing. The [shared Rust bootstrap](../../engine/crates/aonw_content/src/scenario/bootstrap.rs) rejects unknown IDs and skips vacant seats before creating extra deposits and eight artifacts. Separate economy state stores the seed and deposit locations. The base map keeps its hash.

| Map | Hotseat players | Seed | Settler positions in player order (column, row) |
|---|---|---|---|
| Starter | 2 | 1001 | (2, 1), (4, 4) |
| Dravonia | 2–4 | 1002 | (10, 7), (30, 22), (30, 6), (10, 22) |
| Myranth | 2–3 | 1003 | (6, 4), (17, 14), (13, 5) |
| Terenos | 2–3 | 1004 | (5, 9), (15, 11), (14, 5) |
| Verdantia | 2–4 | 1005 | (7, 4), (19, 15), (22, 4), (11, 14) |

Flutter handles map, roster and pace selection and reads the engine results. The default pace is `normal90` in Single and `unlimited` in Hotseat. Player interface settings stay in the client. Online play reads map and rules IDs from the lobby. Synchronization checks the map and rules hashes, match ID and player identity.

The engine discloses extra deposits through `fog.discoveredResources` once the player discovers the tile and the required technology. It accounts for resources in city site evaluation, income, stability and worker tasks. Flutter chooses icons for the current player's resources according to visibility settings. Changing players in Hotseat refreshes the icons. The [contract](../multiplayer-protocol.md) requires compatible library and client versions. At this milestone the client API was version 48, the native server host was version 12 and the save schema remained at version 3.

## Reproducing the checks

| Command from the repository root | Coverage |
|---|---|
| `make bootstrap-start` | Installs Rust and Flutter with Dart under `.toolchains/` on Apple Silicon Macs, verifies download checksums and runs `make test-start`. Leaves the shell profile unchanged. |
| `make test-start` | Checks data and Rust libraries including the economy, the Dart protocol and Flutter startup, Hotseat, settings, deposit visibility, sessions and replays. |
| `make start-assets-test` | Compares map copies, 16 unit pairs and 84 PNG files against archive manifests and validates release parameters. Requires Python 3. |
| `make test-reference-start` | Runs selected archive Dart and Flutter tests in a temporary copy. Override the default path with `AONW_REFERENCE_REPO`. |
| `make rust-test` | Runs all Rust workspace tests. |
| `make flutter-client-check` | Runs the full Flutter suite, including visual tests, map checks, formatting, analysis and layer boundaries. |
| `make bootstrap generated-code-check` | After SDK installation, fetches dependencies and the matching Serverpod CLI version. Verifies generated output in a temporary copy. |
| `make server-integration-test` | Runs Serverpod integration tests with PostgreSQL and pgvector. Requires Docker running with Compose. |
| `make test-start-online` | Fetches dependencies and runs the SDK and Flutter against local Serverpod and a separate PostgreSQL instance. Supports the OrbStack Docker context. |

## Evidence

- The [gameplay test](../../engine/crates/aonw_local_runtime/tests/packaged_start.rs) covers all 31 supported rosters, including gaps between occupied seats. Starter has one roster, Myranth and Terenos have four each, and Dravonia and Verdantia have eleven each. Four combinations of pace, mode and fog produce 124 matches and 304 seat checks. The test covers all initial cities, completed worker production, resume and replay.
- The [worker resume test](../../engine/crates/aonw_local_runtime/tests/packaged_start/worker_resume.rs) extends five of these matches. On each map, the first player in a full roster plays sequentially with fog and `normal90` pace, researches agriculture and automates a worker. The test saves after work starts and resumes in a second engine instance. It compares state and events after every turn. Both runs complete the same improvement exactly once at the same location and on the same turn.
- The [AI test](../../engine/crates/aonw_ai/tests/packaged_ai_start.rs) checks 32 positions across two turn modes with fog. Every AI founds its own city and issues a production order.
- The [menu test](../../clients/aonw_flutter/test/features/local_game/presentation/packaged_opening_test.dart) covers map selection, review, settler and territory selection and the first founding order. It uses Flutter, Flame and native Rust on all five maps. The [session test](../../clients/aonw_flutter/test/features/local_game/infrastructure/local_game_catalog_smoke_test.dart) plays two rounds with AI and restores the second player's private turn from a Hotseat save.
- The [deposit test](../../engine/crates/aonw_engine/tests/economy/deposits.rs) checks income, stability, oil extraction after discovering the internal combustion engine and protection against double counting. The [player view test](../../engine/crates/aonw_server_runtime/tests/submit_turn/standard_start.rs) checks deposit privacy when one player discovers a technology.
- The [server test](../../engine/crates/aonw_server_runtime/tests/submit_turn/standard_start.rs) opens each map for two participants and checks the privacy of their views. WebSocket transport is outside its scope.
- The [interrupted synchronization test](../../clients/aonw_flutter/test/features/multiplayer/infrastructure/packaged_multiplayer_resync_test.dart) uses two clients, a shared Rust session and simulated transport. The [decoder test](../../clients/aonw_flutter/test/features/multiplayer/infrastructure/server_projection_decoder_test.dart) forces a response for a different player, match, map or ruleset and verifies that the client rejects it before reporting readiness.
- The [network test](../../clients/aonw_flutter/test_live/multiplayer_packaged_starts.dart) starts a match on each of the five maps with the original map and scenario. It limits the roster to two accounts. After the guest disconnects, the host issues an order. A fresh guest client restores the account and compares the revision, hash and unit view. On the Mac the test passed through Serverpod with automatic migration of a fresh PostgreSQL 16 database with pgvector in OrbStack. The integration tests and client test used separate Compose projects. Each listened on a random port at `127.0.0.1`. The script removed the test containers, networks and volumes afterward.
- In the macOS ARM64 library check, all 31 supported seat subsets accepted the first founding order. State hashes matched after saving, resuming and verifying replay. The [save](../../engine/fixtures/persistence/starter_founding_save.json) and [replay](../../engine/fixtures/persistence/starter_founding_replay.json) come from the Starter run. The settler at (2, 1) has one turn left to complete the city.

## macOS ARM64 results

The Mac used local installations of Rust 1.97.1, Flutter 3.44.2 with Dart 3.12.2 and Serverpod CLI 3.4.11. The tests ran on the updated working copy. Each row describes a separate scope. A separate `make bootstrap-start` run confirmed 3 data and configuration checks, 721 Rust tests, 6 Dart tests and 501 Flutter tests. The suites below include the startup tests.

| Scope | Result |
|---|---|
| `aonw` archive | 25 Dart tests and 20 Flutter tests in a temporary copy |
| Rust engine | 929 workspace tests, formatting, Clippy and documentation |
| Dart engine library | 192 tests |
| Flutter client | 3,224 tests plus map geometry and bundle checks. Static analysis and architecture checks passed |
| Code generation | Translations, protocol, server client, test tools and database schema matched after regeneration |
| Libraries and server | 1 server SDK test, 45 native host tests and 118 Serverpod tests |
| PostgreSQL in OrbStack | 64 integration tests and a separate SDK and Flutter network path. Flutter played the opening of six matches, one for the v1 scenario and one for each of the five v2 maps |
| Performance | 300 cases in the [engine benchmarks](../performance-benchmarks.md) after updating API signatures and allocation limits. Measurements exclude on-device performance of the application window |

## Visual comparisons on Apple Silicon

Flutter 3.44.2 on macOS 26.7.3 ARM64 initially reported 173 failing tests covering 180 images. Five additional tests wrote differences despite passing. The [PNG byte comparison](../../clients/aonw_flutter/test/game/map_image_golden.dart) propagates failures to the regular Dart test. Without local references, all five tests failed with differences of 11 to 107 pixels. A separate client copy at revision `c7d2321f` reproduced each of the 185 images byte for byte. This compares the target client before and after the changes. Full-screen parity with the archived `aonw` remains a separate milestone.

On macOS ARM64 the [comparator](../../clients/aonw_flutter/test/flutter_test_config.dart) uses [SHA-256 hashes](../../clients/aonw_flutter/test/support/macos_arm64_goldens.json) for an ordered pair consisting of the original PNG followed by the render from `c7d2321f`. If either image changes, Flutter runs its usual pixel comparison against the repository. The original PNGs remain unchanged. The comparison uses no percentage tolerance.

## Remaining work at this milestone

Each scenario has a fixed seed. Server selection of a seed for each new match and validation of variants require separate work. Other open items include comparing map balance in longer matches, completing an artifact expedition, editing Hotseat player names and selecting online pace. Launching the app in a separate macOS window also awaits verification. The test environment has Command Line Tools, and compiling the windowed app requires full Xcode.

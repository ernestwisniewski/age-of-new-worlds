# End-to-end tests

Run from the repository root after [setup](README.md#run-the-game).
Use an unlocked macOS desktop for native window tests and Docker for the
database and network tests.

| Check | What it exercises |
| --- | --- |
| `make test-start` | Packaged maps, starting rosters, city founding, worker production, AI, save and replay |
| `make flutter-client-device-test` | Native Flutter app, Rust binding, map, audio, window lifecycle, turn automation, zoom and replay |
| `make test-web` | [Browser builds](web.md#test-in-chrome), worker, map interaction and IndexedDB |
| `make server-integration-test` | PostgreSQL transactions, permissions, lobbies, command retries, journal and replay |
| `make test-start-online` | Authenticated SDK and Flutter sessions against an isolated Serverpod instance |
| `make local-multiplayer-smoke` | HTTP flow against the [local development stack](README.md#local-multiplayer) |

## Native gameplay

[Device tests](../clients/aonw_flutter/integration_test/) use the packaged
Rust library. In sequential and simultaneous games, check AI turn completion,
skip, research dismissal and selection. Verify that changing battery saver
affects the next AI profile and that an idle map sends no repeated commands.

Minimize the app during AI animation. Rendering and commands should pause
until the app regains focus, then resume once. During a Hotseat handoff,
check that each player sees an opaque screen until they confirm. Test
controller disconnect and reconnect separately on real hardware.

## Online play

The [integration runner](../tool/run_server_integration.sh) creates an isolated
Compose project with a fresh PostgreSQL volume and random loopback ports.
It removes its own services and volume when finished.

The [SDK journey](../packages/aonw_server_client/tool/critical_e2e.dart)
checks that an identical turn submission returns the original receipt and
that reusing its ID with a changed revision returns `command_id_conflict`.

The [Flutter journey](../clients/aonw_flutter/test_live/multiplayer_gameplay_journey.dart)
joins a private invitation, holds presence, starts a game and exercises
research, movement, combat and founding. Both players submit and reconnect.
The [packaged scenarios](../clients/aonw_flutter/test_live/multiplayer_packaged_starts.dart)
also check recovery after disconnection on all five maps.

For a failure, first identify the boundary. Check authentication for HTTP
errors, transactions and command IDs for duplicate actions, and player,
revision, content hashes and event offset for a stale view. See the
[two-device checklist](multiplayer-testflight.md#two-device-acceptance) and
[failure drills](multiplayer-chaos-alerts.md) for staging.

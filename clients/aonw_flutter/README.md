# AoNW Flutter Client

This is the Flutter and Flame presentation client for the authoritative engine. It
consumes the strict client protocol through
`package:aonw_engine_client`. Cargo builds the same Rust engine for a native
host or for a dedicated Web Worker in the browser.

## Modules

| Area | Responsibility |
| --- | --- |
| `lib/app/` | Bootstrap, composition, routing, lifecycle, and process error handling. |
| `lib/design_system/` | Shared visual tokens and accessible widgets. |
| `lib/features/map/` | Local engine session orchestration, interaction state, and map presentation. |
| `lib/features/multiplayer/` | Serverpod auth, lobby, recipient projections, reconnect, and resync. |
| `lib/features/settings/` | Client-only preferences and persistence. |
| `lib/features/turns/` | Presentation queue for authoritative turn updates. |
| `lib/game/` | Flame viewport, camera, rendering, and presentation-only effects. |
| `lib/l10n/` | ARB catalogs and generated localization APIs. |

`AppComposition.production()` is the production composition root. Widgets do
not construct FFI sessions or repositories, and presentation code receives
immutable read models rather than wire DTOs.

## Boundary

- The authoritative engine owns movement, combat, economy, turns, AI, saves, and replays.
- Flutter owns presentation, input, accessibility, camera, and local animation.
- One gateway retains one engine session for its complete local-game lifecycle.
- Each multiplayer flow uses one Serverpod session and recipient-only state.
- Accepted commands are followed by an authoritative snapshot or patch; Dart
  never reduces gameplay state locally.
- The client depends only on its current engine and Serverpod boundaries and has
  no alternate game engine or per-command fallback.
- Incompatible API versions and unknown closed-enum values fail closed.

## Quick start

Run from the repository root:

```sh
make bootstrap
make flutter-client-check
make flutter-client-run
```

For browser play, run `make web-setup` once, then `make run-web`. Run
`make test-web` for the worker and both browser builds. See the
[web guide](../../docs/build-and-deploy.md#browser-client) for prerequisites,
storage and deployment details.

Useful focused gates:

```sh
make flutter-client-coverage-report
make flutter-client-device-test
make flutter-client-performance-check
make flutter-client-release-check
make flutter-client-map-contract-test
```

Map assets are generated from `content/maps/` for both presentation clients.
The contract gate verifies every packaged map without rewriting Flutter visual
goldens.

The device gate exercises turn automation through the native Rust session and
the production map screen. Its Single scenarios cover sequential and
simultaneous turns with an AI opponent, unit skipping, research dismissal and
selection, and automatic return to the human player. The request trace also
checks that an idle map sends no repeated queries or commands. The Hotseat
scenario covers both directions of a private handoff with fog enabled: an
opaque, non-dismissible curtain blocks the map and automation until the next
human confirms, then automatic action focus resumes for that participant.
Native automation tests restore their window when it loses foreground activity.
Window pause probes require an unlocked desktop that allows the app to gain focus;
they report the actual window and lifecycle state when this prerequisite fails.
Dedicated sequential and simultaneous cases minimize the window during an AI
animation, verify that the renderer and commands stay paused, then restore it
and verify that the human turn resumes without duplicate commands.
The AI settings cases enable battery saver through Settings before one AI turn,
then disable it before the next turn. Both turn modes must send the selected
Client API profile while retaining the complete-turn command budget.

## Documentation

Release qualification and privacy behavior are defined in
[`docs/release.md`](docs/release.md) and [`docs/privacy.md`](docs/privacy.md).
Client and engine ownership is defined in the
[engine guide](../../engine/README.md) and the
[multiplayer protocol](../../docs/multiplayer-protocol.md).

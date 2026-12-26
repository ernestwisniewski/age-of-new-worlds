# Flutter and Flame

![A route crosses a hex map from a mounted unit to a walled city.](../../docs/images/hexes.jpg)

Follow [local setup](../../docs/README.md#run-the-game) first. Use
`make flutter-client-run` for native play, `make run-web` for
[browser play](../../docs/web.md) or `make local` for
[local multiplayer](../../docs/README.md#local-multiplayer).

## Where to make a change

[AppComposition.production()](lib/app/composition/app_composition.dart)
connects screens to services. Start in [`lib/features/`](lib/features/) for
a specific feature. For example, a research panel uses the
[research feature](lib/features/research/) for the list and the
[map feature](lib/features/map/) for the current player and session.

| Location | Responsibility |
| --- | --- |
| [`lib/app/`](lib/app/) | Startup, navigation, lifecycle and error handling |
| [`lib/design_system/`](lib/design_system/) | Shared widgets, colors and spacing |
| [`lib/features/map/`](lib/features/map/) | Session, selection, map screen and HUD |
| [`lib/features/multiplayer/`](lib/features/multiplayer/) | Sign-in, lobby, online play and reconnect |
| [`lib/features/turns/`](lib/features/turns/) | Action focus, automation and turn playback |
| [`lib/game/`](lib/game/) | Flame viewport, camera, inputs, layers and animation |
| [`lib/l10n/`](lib/l10n/) | Translations and generated accessors |

Keep one [engine session](../../packages/aonw_engine_client/README.md) per
local game. Online play uses the [Serverpod protocol](../../docs/multiplayer-protocol.md).
Map responses to immutable view models before passing them to widgets.

For a first debugging session, [trace a move](../../docs/README.md#how-a-move-works).
Set a breakpoint in [`EngineMovementGateway.moveUnit`](lib/features/map/infrastructure/engine_movement_gateway.dart)
and compare the requested target with the execution returned for this turn.
If the position is correct but the animation is missing, check the
[movement evidence](lib/features/map/infrastructure/map_movement_evidence_index.dart)
and [visibility rules](../../docs/game-design/movement-and-route-preview.md#animation).

## Change a translation

Edit [`app_en.arb`](lib/l10n/app_en.arb) and the corresponding locale files.
Preserve placeholders and [regenerate localization code](../../CONTRIBUTING.md#generated-files).
Check long labels at 200% text size and in landscape.

## Test a change

- Run `make flutter-client-check` for formatting, analysis, tests and module boundaries.
- Run `make flutter-client-map-contract-test` for packaged maps. It leaves visual expectations unchanged.
- See [device tests](../../docs/critical-e2e.md), [performance](../../docs/performance-benchmarks.md),
  [macOS release](docs/release.md) and [privacy](docs/privacy.md) for platform checks.

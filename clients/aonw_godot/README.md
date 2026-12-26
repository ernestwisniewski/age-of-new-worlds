# Godot and Map Workbench

![Two scouts overlook a mountain valley, a river and a village at sunrise.](../../docs/images/expedition.jpg)

Use the Godot build pinned in [`.godot-version`](../../.godot-version).
The project includes [Terrain3D](../../docs/adr/0010-terrain-backend-for-godot-authoring.md)
for sculpting and painting terrain.

## Two paths into Rust

The Map Workbench edits terrain today. The planned 3D client will use
the [same local runtime as Flutter](../../README.md#repository). The dashed
arrow marks the step that currently blocks native play.

```mermaid
flowchart TD
  accTitle: Godot editor and gameplay APIs
  accDescr: Map Workbench uses the editor bridge. The game client cannot start its local session until the GDScript and Rust gameplay APIs match.
  Godot["Godot"] --> Editor["Map Workbench"]
  Godot --> Game["3D client"]
  Editor --> Bridge["AonwMapWorkbenchBridge"]
  Game -. API mismatch .-> Session["AonwLocalSession"]
  Bridge --> Maps{{"Rust map tools"}}
  Session --> Local{{"Rust local runtime"}}
  classDef default fill:#F7EDD6,stroke:#B58A45,color:#132D42
  classDef rust fill:#122B42,stroke:#D6A652,color:#FFF1CF,stroke-width:2px
  class Maps,Local rust
```

- **Map editing.** The [editor bridge](../../engine/crates/aonw_godot/src/map_workbench/mod.rs)
  uses a [separate workbench API](../../engine/crates/aonw_map_workbench/src/protocol.rs).
  Build the extension with [`editor-tools`](../../engine/crates/aonw_godot/Cargo.toml)
  to expose this bridge.
- **Local play.** The [session check](game/infrastructure/engine/native_local_session.gd)
  returns `unsupported_client_api` because [GDScript's `API_VERSION`](game/infrastructure/engine/client_protocol.gd)
  differs from [`CLIENT_API_VERSION`](../../engine/crates/aonw_contracts/src/client/mod.rs)
  reported by the [Rust extension](../../engine/crates/aonw_godot/src/local_session/mod.rs).

## Open the editor

Run from the repository root on macOS with Godot in Applications.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --editor --path clients/aonw_godot
```

The [extension manifest](aonw_engine.gdextension) lists the required native
libraries by platform and profile. The gameplay session checks the packaged
`aonw_native_build_identity.txt` beside the library. Opening the editor alone
does not verify a playable match.

## Where to work

| Location | Responsibility |
| --- | --- |
| [`editor/map_authoring/`](editor/map_authoring/) | Workbench UI and map editing |
| [`addons/aonw_map_workbench/`](addons/aonw_map_workbench/) | Editor plugin entry point |
| [`game/application/`](game/application/) | Session and map coordination |
| [`game/infrastructure/`](game/infrastructure/) | Native transport, protocol and terrain loading |
| [`game/presentation/`](game/presentation/) | Terrain, overlays, camera and controls |

Rust validates [logical maps](../../content/README.md). Generated decoration
and manual Terrain3D edits belong to the presentation layer.
See [map authoring](../../docs/adr/0011-logical-map-workbench-and-generation.md).

Run `make godot-check` for the Rust adapter, packaged assets, map pipeline
and headless runtime suites. Use `GODOT_BIN` to select a different executable.

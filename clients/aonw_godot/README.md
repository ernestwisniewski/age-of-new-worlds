# Godot and Map Workbench

Use the Godot build pinned in [`.godot-version`](../../.godot-version).
The project includes [Terrain3D](../../docs/adr/0010-terrain-backend-for-godot-authoring.md)
for sculpting and painting terrain.

**Native gameplay is currently blocked.** [GDScript](game/infrastructure/engine/client_protocol.gd)
expects client API 7. The [Rust extension](../../engine/crates/aonw_godot/src/local_session/mod.rs)
reports [API 54](../../engine/crates/aonw_contracts/src/client/mod.rs).
The session rejects the mismatch with `unsupported_client_api`. The editor
uses a [separate workbench API](../../engine/crates/aonw_map_workbench/src/protocol.rs).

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

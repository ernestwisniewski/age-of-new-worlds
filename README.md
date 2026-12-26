# Age of New Worlds

![Ships approach a walled port beneath a blue flag bearing a golden flame.](docs/images/landfall.jpg)

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Made with Rust](https://img.shields.io/badge/Made%20with-Rust-DEA584.svg?logo=rust&logoColor=black)](https://www.rust-lang.org/)
[![Made with Flutter](https://img.shields.io/badge/Made%20with-Flutter-02569B.svg?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Made with Godot](https://img.shields.io/badge/Made%20with-Godot-478CBF.svg?logo=godotengine&logoColor=white)](https://godotengine.org/)

Age of New Worlds is an open-source, turn-based 4X strategy game on a hex map.
The same Rust engine runs local and online matches.

[Run the game](docs/README.md#run-the-game) · [Trace a move](docs/README.md#how-a-move-works) · [Developer guides](docs/README.md#find-a-guide) · [Contributing](CONTRIBUTING.md) · [MIT license](LICENSE) · [Third-party notices](THIRD_PARTY_NOTICES.md)

## Public Links

| Destination | Link |
| --- | --- |
| Website | [aonw.net](https://aonw.net/) |
| Architecture | [Interactive Rust engine map](https://engine.aonw.net/architecture) |
| Rust engine | [4X engine and API documentation](https://engine.aonw.net/) |
| Devlog | [ernest.dev](https://ernest.dev) |
| GitHub | [ernestwisniewski/age-of-new-worlds](https://github.com/ernestwisniewski/age-of-new-worlds) |
| iOS | [App Store](https://apps.apple.com/pl/app/age-of-new-worlds/id6781790591) |
| Windows/Linux/macOS | [Steam](https://store.steampowered.com/app/4833240/Age_of_New_Worlds/), [itch.io](https://ernest-dev.itch.io/aonw) |
| Android | [Google Play](https://play.google.com/store/apps/details?id=aonw.net.game), [itch.io](https://ernest-dev.itch.io/aonw) |

## Repository

For a local match, Flutter runs Rust on the player's device. In an online
match, Serverpod runs the same rules inside a database transaction.
The [Godot Map Workbench](clients/aonw_godot/README.md) already supports
terrain editing. The dashed path shows how the planned **Godot 3D client**
will use the same local runtime once its gameplay API matches Rust.

```mermaid
flowchart TD
  accTitle: How Flutter and the planned Godot client share Rust game rules
  accDescr: Flutter uses the local runtime or Serverpod. Godot will use the local runtime through GDExtension once the gameplay APIs match.
  Browser["Flutter web"] --> Worker["Wasm worker"]
  Godot["Godot 3D"] -. Planned .-> Extension["GDExtension"]
  Native["Native Flutter"] -->|Local| Library["Native library"]
  Native -->|Online| API["Serverpod"]
  Worker --> Local["Local runtime"]
  Extension --> Local
  Library --> Local
  API --> Host["Server runtime"]
  Local --> Rules{{"Rust game rules"}}
  Host --> Rules
  classDef default fill:#F7EDD6,stroke:#B58A45,color:#132D42
  style Rules fill:#122B42,stroke:#D6A652,color:#FFF1CF,stroke-width:2px
```

| Area | Purpose |
| --- | --- |
| [`engine/`](engine/README.md) | Deterministic Rust engine, contracts, runtimes, projections, native adapters and map tooling. |
| [`clients/aonw_flutter/`](clients/aonw_flutter/README.md) | Flutter and Flame client for local and online play. |
| [`clients/aonw_godot/`](clients/aonw_godot/README.md) | Terrain3D map editor and the future 3D game client. |
| [`packages/aonw_engine_client/`](packages/aonw_engine_client/README.md) | Dart binding to the Rust local runtime. |
| [`packages/aonw_server_native/`](packages/aonw_server_native/README.md) | Native Rust boundary used by the Serverpod host. |
| [`packages/aonw_server_client/`](packages/aonw_server_client/) | Generated Serverpod auth and game client. |
| [`server/`](server/) | Serverpod authentication, [game transactions](docs/multiplayer-protocol.md#command-flow), delivery, persistence and public status. |
| [`content/`](content/README.md) | Versioned maps and scenarios. |
| [`docs/`](docs/README.md) | Architecture, gameplay contracts, quality policy and runbooks. |

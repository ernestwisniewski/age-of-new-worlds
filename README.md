# Age of New Worlds

![Ships approach a walled port beneath a blue flag bearing a golden flame.](docs/images/landfall.jpg)

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Made with Rust](https://img.shields.io/badge/Made%20with-Rust-DEA584.svg?logo=rust&logoColor=black)](https://www.rust-lang.org/)
[![Made with Flutter](https://img.shields.io/badge/Made%20with-Flutter-02569B.svg?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Made with Godot](https://img.shields.io/badge/Made%20with-Godot-478CBF.svg?logo=godotengine&logoColor=white)](https://godotengine.org/)

Age of New Worlds is an open-source, turn-based 4X strategy game on a hex map.
The same Rust engine runs local and online matches.

[Run the game](docs/README.md#run-the-game) · [Developer guides](docs/README.md#find-a-guide) · [Contributing](CONTRIBUTING.md) · [MIT license](LICENSE) · [Third-party notices](THIRD_PARTY_NOTICES.md)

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

| Area | Purpose |
| --- | --- |
| `engine/` | Deterministic Rust engine, contracts, runtimes, projections, native adapters, and map tooling. |
| `clients/aonw_flutter/` | Flutter and Flame client for local and online play. |
| `clients/aonw_godot/` | Godot presentation client and Terrain3D map workbench. |
| `packages/aonw_engine_client/` | Dart binding to the Rust local runtime. |
| `packages/aonw_server_native/` | Native Rust boundary used by the Serverpod host. |
| `packages/aonw_server_client/` | Generated Serverpod auth and game client. |
| `server/` | Serverpod authentication, game transactions, recipient delivery, persistence, and public status. |
| `content/` | Versioned logical maps and scenarios shared with Rust and Godot. |
| `docs/` | Architecture, gameplay contracts, quality policy, and runbooks. |

# Changelog

## 0.1.0 - Unreleased

- Cities retain building bonuses as they grow. The city panel includes
  automatically worked fields, and residents account for improvements.
- Unit supply accounts for food upkeep. Imported horses and iron unlock
  eligible units. A stored Hero Sword grants two starting experience points.
- Fixed conquest costs and wonder bonuses after a city changes hands or is
  destroyed. These rules require [engine behavior 6](docs/engine-persistence.md#behavior-6).
  Behavior 5 matches, saves and replays require their original engine.

- Added the deterministic Rust engine, canonical content, save and replay
  contracts, AI, projections, local runtime, and Serverpod host boundary.
- Added the Flutter and Flame client with a sprite atlas, map textures, camera controls, gamepad support, local play, and online
  multiplayer flows.
- Added the Godot client and Terrain3D map workbench with canonical map loading,
  reference textures, editor tooling, and the shared engine extension.
- Added the Serverpod authentication and multiplayer host with PostgreSQL,
  recipient-safe snapshots, command idempotency, resynchronization, health
  probes, and Compose profiles.
- Added repository-wide architecture, formatting, analysis, deterministic
  performance, generated-code, map-contract, native-boundary, and integration
  gates.

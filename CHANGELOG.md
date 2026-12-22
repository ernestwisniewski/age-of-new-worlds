# Changelog

## 0.1.0 - Unreleased

- Sequential matches now retain domination and cultural victory progress
  across player turns. [Engine behavior 7](docs/engine-persistence.md#behavior-7)
  requires a new match. Finish or replay behavior 6 games on their original build.
- AI players reserve defenders, coordinate attacks and let wounded units
  recover. They protect territory and stored artifacts during victory holds.
- The AI guards its first city during founding and can extend narrow
  founding sites to connected tiles in the second ring.
- AI capitals favor productive land to train workers and settlers sooner.
  Founding suggestions ignore resources hidden by research requirements.
- Settlers avoid visible patrols when approaching a new city site. If they
  cannot safely advance toward the nearest site, they consider alternatives.
- Settlers prefer sites with six free neighbors. If none are approachable,
  they can choose a site with five free neighbors and arrive this turn.
- Scouts and spare soldiers collect missing artifact types and bring them to
  available city storage.
- Cities account for units already in production. Merchants prefer new links,
  and AI players can exchange or buy iron and horses to equip reinforcements.
- Combat retreats clear displaced movement paths. Merchants keep their orders
  when an enemy blocks their arrival during turn settlement.
- Cities retain building bonuses as they grow. The city panel includes
  automatically worked fields, and residents account for improvements.
- Unit supply accounts for food upkeep. Imported horses and iron unlock
  eligible units. A stored Hero Sword grants two starting experience points.
- Fixed conquest costs and wonder bonuses after a city changes hands or is
  destroyed. See [engine behavior 6](docs/engine-persistence.md#behavior-6).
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

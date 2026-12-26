# Maps and scenarios

![A brass compass, quill and ink rest on a chart of the islands.](../docs/images/chart.jpg)

## Map files

This directory contains versioned logical content consumed by Rust and client
presentation adapters. It is the source of truth for map topology, terrain,
resources, elevation, and objectives. Renderer meshes, textures, materials,
audio, and localization remain client-owned assets.

Map schema version 1 uses a complete odd-q, flat-top grid. Tiles are stored in
row-major order by the canonical serializer. The ordered `terrainTags` list is
the logical terrain source of truth. Its first value is the authored visual
identity, and its first non-river value owns the base economic yield. Movement
is normalized from the same profile. Authored JSON stores no duplicate
movement, display, or yield projections. Runtime domain code exposes those
named views from `TerrainProfile`, and client read models receive the derived
values without interpreting tag order themselves. Resource and objective order
is normalized by `aonw_content`, so content hashes remain deterministic.
`defaultZoom` is kept in the versioned document but excluded from logical
identity.

Maps under `content/maps/` are the only logical maps consumed by Rust, Flutter,
the server, and Godot. Final client-owned artwork is generated separately under
`assets/runtime/maps/`; private source artwork and unversioned map JSON are not
runtime inputs. All shared maps must use the schema in
`schemas/map-v1.schema.json`.

## Editing terrain

Every map directory also owns a required `terrain_authoring.json`. Its
`maxTerrainHeightMeters` maps logical height `5` to a map-specific metric
ceiling without changing gameplay rules or the logical map content hash.
Logical tile authoring is performed through Rust workbench commands. Each edit
replaces the canonical map/profile pair from validated Rust output, changes
`contentHash`, and refreshes the authoring profile identity; clients do not
construct these documents themselves.

Maps created by the Godot Workbench additionally retain
`map_generation.json` and `generated_decorations.json`. The former binds
the exact generation specification and seed to the hashes of the
generated documents. `blank` emits an empty presentation plan;
`continental` deterministically generates logical terrain, resources,
height, and concrete tree, rock, water, and detail placements. Godot batches
those placements under `GeneratedWorld`, independently of `ManualWorld` and
the manually sculpted Terrain3D final.

## Starting a match

The [Godot Starter preview](../clients/aonw_godot/assets/scenarios/aonw2_starter.json)
and Flutter's Starter duel use the same map with different rosters. The
[Godot scenario](scenarios/aonw2_starter/) uses [schema v1](schemas/scenario-v1.schema.json)
and places a single commander at the authored position. This is preview
data for the [future 3D client](../clients/aonw_godot/README.md#two-paths-into-rust).

The [Flutter catalog](../clients/aonw_flutter/lib/features/local_game/application/local_game_catalog.dart)
selects [packaged scenarios](../clients/aonw_flutter/assets/scenarios/) for
Starter, Dravonia, Myranth, Terenos and Verdantia. To change where a unit
starts in a Flutter duel, open the [Starter scenario](../clients/aonw_flutter/assets/scenarios/aonw2_local_duel.json).
To change the terrain, start with the [base map](maps/aonw2_starter/map.json).

```mermaid
flowchart TD
  accTitle: One Starter map, two scenario formats
  accDescr: Rust uses authored units for the Godot v1 preview and seeded placements for Flutter v2. A save restores existing placements.
  Map["Packaged Starter map"] --> Godot["Godot preview v1"]
  Map --> Flutter["Flutter duel v2"]
  Godot --> Units["Use authored units"]
  Flutter --> Check["Check starting positions"]
  Check -->|Scenario seed| Place["Place resources and artifacts"]
  Units --> World{{"Match state"}}
  Place --> World
  Save["Validated save"] -->|Resume| World
  classDef default fill:#F7EDD6,stroke:#B58A45,color:#132D42
  style World fill:#122B42,stroke:#D6A652,color:#FFF1CF,stroke-width:2px
```

For [v2 starts](../engine/crates/aonw_content/src/scenario/bootstrap.rs),
Rust [checks the roster](../engine/crates/aonw_content/src/scenario/roster.rs)
and starts each occupied seat with a warrior next to a settler.
[Generated placements](../engine/crates/aonw_content/src/scenario/standard.rs)
leave the base map hash unchanged. Start a **new game** to test a seed change.
[Loading a save](../docs/engine-persistence.md) restores the original placements.

[Match rules](../engine/crates/aonw_domain/src/match_lifecycle/rules.rs) define
the pace presets. `standard60`, `normal90` and `long120` are target durations
in minutes, not wall-clock deadlines. Single player defaults to `normal90`.
Hotseat defaults to `unlimited`, with no score deadline.
[Preset tests](../engine/crates/aonw_domain/tests/pace_presets.rs) keep the
Dart values in sync.

## Check a map

Flutter reads a [packaged copy](../clients/aonw_flutter/assets/maps/aonw2_starter/map.json)
of the Starter map. After changing terrain, keep the [reference tiles](maps/aonw2_starter/reference_tiles.json)
in sync and [rebuild the bundles](../tool/assets/compile/packaged_map_bundles.dart).
Run from the repository root after `make bootstrap` with Dart on your path.
This refreshes all five maps in both clients.

```sh
dart --packages=clients/aonw_flutter/.dart_tool/package_config.json \
  tool/assets/compile/packaged_map_bundles.dart compile
```

Review the changed assets. Run `make start-assets-test` to check the packaged
maps and opening positions. Run `make test-start` for the
[menu journey](../clients/aonw_flutter/test/features/local_game/presentation/packaged_opening_test.dart)
and [Rust opening scenarios](../engine/crates/aonw_local_runtime/tests/packaged_start.rs).
Verify that each player can found a city and produce a worker.

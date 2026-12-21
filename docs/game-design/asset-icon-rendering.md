# Sprites and icons

Use [shared sprite assets](../../clients/aonw_flutter/lib/design_system/assets/)
and [AonwSpriteThumbnail](../../clients/aonw_flutter/lib/design_system/widgets/aonw_sprite_thumbnail.dart)
in widgets. The [map catalog](../../clients/aonw_flutter/lib/game/map/map_sprite_catalog.dart)
selects frames for Flame. Both use the logical frame size, trim offsets
and authored adjustments. Avoid hard-coded crops in individual widgets.

City pages are grouped by style and level. Improvement pages are grouped
by era. A research change alone can change a sprite. Re-evaluate the
[appearance](../../clients/aonw_flutter/lib/features/map/read_model/research_map_appearance.dart)
from information disclosed to the player and release unused pages.
Use neutral artwork for foreign improvements.

## Repacking

Run the appropriate [asset tool](../../tool/assets/compile/) with Flutter
dependencies available, `cwebp` and `dwebp` 1.6.0. Use a fresh output directory
outside the source. The static tool expects the five source atlases.

```sh
dart --packages=clients/aonw_flutter/.dart_tool/package_config.json \
  tool/assets/compile/partition_static_sprites.dart SOURCE_DIRECTORY OUTPUT_DIRECTORY
dart --packages=clients/aonw_flutter/.dart_tool/package_config.json \
  tool/assets/compile/trim_unit_sprites.dart SOURCE_DIRECTORY OUTPUT_DIRECTORY
```

Preserve lossless pixels, transparent margins used for sampling and the
two-pixel extrusion. Align unit crops and positions to 32 pixels for mipmap
sampling. Keep the Flutter copy, runtime manifest and asset declarations in sync.

Run the [pixel and lifetime tests](../../clients/aonw_flutter/test/design_system/assets/)
and check rendered images at several zoom levels. Exact source pixels alone
cannot detect scaled edge artifacts. Review any visual difference before
updating expectations. See [performance checks](../performance-benchmarks.md)
for atlas memory during camera movement.

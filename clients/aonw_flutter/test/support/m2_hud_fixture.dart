import 'dart:ui';

/// Shared by the native capture and the pinned client. Keep phone filenames
/// stable so earlier runs and the checked-in pairs stay comparable.
enum HudViewport {
  phone(Size(390, 844)),
  tablet(Size(1024, 768)),
  desktop(Size(1440, 900));

  const HudViewport(this.size);
  final Size size;

  static Iterable<HudViewport> get requested {
    const filter = String.fromEnvironment('AONW_HUD_VIEWPORT');
    return filter.isEmpty ? values : [values.byName(filter)];
  }

  double get railLeft => this == phone ? 8 : 10;
  double get railTop => this == phone ? 84 : 68;
  double get hintsTop => railTop + 64;

  String id(String map) => this == phone ? map : '${map}_$name';
}

const _maps = ['starter', 'dravonia', 'myranth', 'terenos', 'verdantia'];

List<String> get hudMaps {
  const filter = String.fromEnvironment('AONW_HUD_MAP');
  if (filter.isEmpty) return _maps;
  if (!_maps.contains(filter)) {
    throw ArgumentError.value(filter, 'AONW_HUD_MAP');
  }
  return [filter];
}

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

  String id(String map, int turn) {
    final base = this == phone ? map : '${map}_$name';
    return turn == 1 ? base : '${base}_t$turn';
  }
}

const _maps = ['starter', 'dravonia', 'myranth', 'terenos', 'verdantia'];

List<String> get hudMaps {
  const filter = String.fromEnvironment('AONW_HUD_MAP');
  if (filter.isEmpty) return _maps;
  if (!_maps.contains(filter) ||
      (HudPhase.requested == HudPhase.later && !laterMaps.contains(filter))) {
    throw ArgumentError.value(filter, 'AONW_HUD_MAP');
  }
  return [filter];
}

enum HudPhase {
  all,
  opening,
  later;

  static HudPhase get requested => values.byName(
    const String.fromEnvironment('AONW_HUD_TURNS', defaultValue: 'all'),
  );
}

const laterMaps = ['starter', 'dravonia'];
const laterTurns = [5, 15];

Iterable<int> hudTurns(String map) sync* {
  final phase = HudPhase.requested;
  if (phase != HudPhase.later) yield 1;
  if (phase != HudPhase.opening && laterMaps.contains(map)) yield* laterTurns;
}

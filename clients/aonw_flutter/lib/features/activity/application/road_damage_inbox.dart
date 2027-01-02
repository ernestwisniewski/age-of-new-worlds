import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../turns/read_model/recipient_turn_view.dart';

/// Acknowledgements last only while an owner's site stays damaged. Reconcile
/// even behind turn banners, so a repair allows a new alert at the same hex.
final class RoadDamageInbox {
  final _dismissedImprovements = <String, Set<MapHexCoordinate>>{};
  final _dismissed = <String, Set<MapHexCoordinate>>{};
  final _stops = <String, Map<MapHexCoordinate, BypassStopReasonView>>{};
  Object? _session;
  PlayerMapView? _player;
  List<MapHexCoordinate> _pending = const [];

  List<MapHexCoordinate> _improvements = const [];
  List<MapHexCoordinate> get pending => _pending;
  List<MapHexCoordinate> get improvements => _improvements;
  bool get isEmpty => _pending.isEmpty && _improvements.isEmpty;

  void observe(Object session, PlayerMapView player) {
    final previous = _player;
    if (_session == session && identical(previous, player)) return;
    if (_session != session || _reloaded(player.stamp)) {
      _dismissed.clear();
      _dismissedImprovements.clear();
      _stops.clear();
    }
    _session = session;
    _player = player;
    final seen = _dismissed.putIfAbsent(player.actorPlayerId, () => {});
    _reconcile(player, seen);
    final turn = player.turnView;
    final sites = player.damagedImprovements.keys;
    final seenImprovements = _dismissedImprovements.putIfAbsent(
      player.actorPlayerId,
      () => {},
    )..retainAll(sites);
    if (turn.ownState != RecipientTurnStateView.active ||
        turn.ownSubmitted ||
        turn.outcome.isTerminal) {
      _pending = _improvements = const [];
      return;
    }
    _improvements = List.unmodifiable(
      sites.where((hex) => !seenImprovements.contains(hex)),
    );
    _pending = List.unmodifiable(
      player.damagedRoads.where(
        (hex) => !seen.contains(hex) && !player.repairWorkers.containsKey(hex),
      ),
    );
  }

  void _reconcile(PlayerMapView player, Set<MapHexCoordinate> seen) {
    // When a repair stops, re-open its alert even if the damage was
    // previously dismissed or the first step itself revealed a threat.
    seen.retainAll(player.damagedRoads);
    seen.removeAll(player.repairWorkers.keys);
    final stops = player.repairStops.map(
      (hex, stop) => MapEntry(hex, stop.reason),
    );
    final prior = _stops[player.actorPlayerId];
    for (final entry in stops.entries) {
      if (prior?[entry.key] != entry.value) seen.remove(entry.key);
    }
    _stops[player.actorPlayerId] = stops;
  }

  bool _reloaded(SessionStampView stamp) {
    final previous = _player?.stamp;
    return previous == null ||
        stamp.mapHash != previous.mapHash ||
        stamp.rulesetHash != previous.rulesetHash ||
        stamp.revision < previous.revision;
  }

  // A road and a field may share a hex. Acknowledging one must not hide the other.
  void dismiss(List<MapHexCoordinate> pending, MapHexCoordinate? hex) {
    if (pending.isEmpty || hex != null && !pending.contains(hex)) return;
    final actor = _player!.actorPlayerId;
    if (identical(pending, _improvements)) {
      _improvements = _acknowledge(
        pending,
        _dismissedImprovements[actor]!,
        hex,
      );
    } else if (identical(pending, _pending)) {
      _pending = _acknowledge(pending, _dismissed[actor]!, hex);
    }
  }

  List<MapHexCoordinate> _acknowledge(
    List<MapHexCoordinate> pending,
    Set<MapHexCoordinate> seen,
    MapHexCoordinate? hex,
  ) {
    if (hex == null) {
      seen.addAll(pending);
      return const [];
    }
    seen.add(hex);
    return List.unmodifiable(pending.where((item) => item != hex));
  }
}

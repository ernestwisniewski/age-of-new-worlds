import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../turns/read_model/recipient_turn_view.dart';

/// Acknowledgements last only while an owner's road stays damaged. Reconcile
/// even behind turn banners, so a repair allows a new alert at the same hex.
final class RoadDamageInbox {
  final _dismissed = <String, Set<MapHexCoordinate>>{};
  final _stops = <String, Map<MapHexCoordinate, BypassStopReasonView>>{};
  Object? _session;
  PlayerMapView? _player;
  List<MapHexCoordinate> _pending = const [];

  List<MapHexCoordinate> get pending => _pending;

  void observe(Object session, PlayerMapView player) {
    final previous = _player;
    if (_session == session && identical(previous, player)) return;
    if (_session != session || _reloaded(player.stamp)) {
      _dismissed.clear();
      _stops.clear();
    }
    _session = session;
    _player = player;
    final seen = _dismissed.putIfAbsent(player.actorPlayerId, () => {});
    _reconcile(player, seen);
    final turn = player.turnView;
    _pending =
        turn.ownState == RecipientTurnStateView.active &&
            !turn.ownSubmitted &&
            !turn.outcome.isTerminal
        ? List.unmodifiable(
            player.damagedRoads.where(
              (hex) =>
                  !seen.contains(hex) && !player.repairWorkers.containsKey(hex),
            ),
          )
        : const [];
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

  void dismiss(MapHexCoordinate? hex) {
    if (_pending.isEmpty) return;
    final seen = _dismissed[_player!.actorPlayerId]!;
    if (hex == null) {
      seen.addAll(_pending);
      _pending = const [];
    } else if (_pending.contains(hex)) {
      seen.add(hex);
      _pending = List.unmodifiable(_pending.where((item) => item != hex));
    }
  }
}

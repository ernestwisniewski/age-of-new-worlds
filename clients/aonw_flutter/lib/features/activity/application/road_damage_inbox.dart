import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../turns/read_model/recipient_turn_view.dart';

/// Acknowledgements last only while an owner's road stays damaged. Reconcile
/// even behind turn banners, so a repair allows a new alert at the same hex.
final class RoadDamageInbox {
  final _dismissed = <String, Set<MapHexCoordinate>>{};
  Object? _session;
  PlayerMapView? _player;
  List<MapHexCoordinate> _pending = const [];

  List<MapHexCoordinate> get pending => _pending;

  void observe(Object session, PlayerMapView player) {
    final previous = _player;
    if (_session == session && identical(previous, player)) return;
    if (_session != session || _reloaded(player.stamp)) {
      _dismissed.clear();
    }
    _session = session;
    _player = player;
    final seen = _dismissed.putIfAbsent(player.actorPlayerId, () => {});
    seen.retainAll(player.damagedRoads);
    final turn = player.turnView;
    _pending =
        turn.ownState == RecipientTurnStateView.active &&
            !turn.ownSubmitted &&
            !turn.outcome.isTerminal
        ? List.unmodifiable(
            player.damagedRoads.where((hex) => !seen.contains(hex)),
          )
        : const [];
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

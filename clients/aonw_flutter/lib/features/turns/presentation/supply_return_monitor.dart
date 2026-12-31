import '../../map/presentation/map_supply.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/recipient_turn_view.dart';

/// The owner's current snapshot contains the stop, including after a reload.
/// Remember only which units have already appeared in this turn's dialog.
final class SupplyReturnMonitor {
  Object? _session;
  final _shown = <String, ({int turn, Set<String> units})>{};

  List<VisibleUnitView> review(
    PlayerMapView player, {
    required Object session,
    Map<String, MapHexCoordinate> resume = const {},
  }) {
    if (!identical(_session, session)) {
      _session = session;
      _shown.clear();
    }
    final seen = _shownThisTurn(player);
    if (seen == null) return const [];
    final result = <VisibleUnitView>[];
    for (final unit in player.units) {
      if (visibleSupplyReturnStop(player, unit) == null) continue;
      // Changing another order can resume the same review. Never resume a
      // warning for a unit that has moved or whose stop was cleared.
      if (seen.add(unit.id) || resume[unit.id] == unit.coordinate) {
        result.add(unit);
      }
    }
    return List.unmodifiable(result);
  }

  Set<String>? _shownThisTurn(PlayerMapView player) {
    final turn = player.turnView;
    if (turn.ownState != RecipientTurnStateView.active ||
        !turn.canEndTurn ||
        turn.ownSubmitted ||
        turn.outcome.isTerminal) {
      return null;
    }
    final actor = player.actorPlayerId;
    final previous = _shown[actor];
    if (previous != null) {
      if (previous.turn > player.turn) return null;
      if (previous.turn == player.turn) return previous.units;
    }
    final seen = <String>{};
    _shown[actor] = (turn: player.turn, units: seen);
    return seen;
  }
}

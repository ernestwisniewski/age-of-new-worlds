import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/recipient_turn_view.dart';

typedef _Orders = ({
  int turn,
  int revision,
  Map<String, MapHexCoordinate> starts,
  Map<String, MapHexCoordinate> pending,
});

/// Remember only owner-projected return orders. The engine already decided
/// whether to move. A disappearing manual order is never a supply alert.
final class SupplyReturnMonitor {
  Object? _session;
  final _orders = <String, _Orders>{};

  void observe(PlayerMapView player, {required Object session}) {
    if (!identical(_session, session)) {
      _session = session;
      _orders.clear();
    }
    final actor = player.actorPlayerId;
    final previous = _orders[actor];
    final revision = player.stamp.revision;
    if (previous?.revision == revision && previous?.turn == player.turn) return;

    _orders[actor] = (
      turn: player.turn,
      revision: revision,
      starts: {
        for (final unit in player.units)
          if (unit.ownerPlayerId == actor &&
              unit.queuedRoute?.supplyRecovery == true)
            unit.id: unit.coordinate,
      },
      pending: _pending(previous, player),
    );
  }

  Map<String, MapHexCoordinate> _pending(
    _Orders? previous,
    PlayerMapView player,
  ) {
    if (previous == null || previous.revision >= player.stamp.revision) {
      return {};
    }
    final candidates = switch (player.turn - previous.turn) {
      0 => previous.pending,
      1 => previous.starts,
      _ => const <String, MapHexCoordinate>{},
    };
    return {
      for (final entry in candidates.entries)
        if (player.controlledUnitById(entry.key)?.coordinate == entry.value)
          entry.key: entry.value,
    };
  }

  bool _needsReturn(VisibleUnitView unit, PlayerMapView player) =>
      unit.needsArmySupply &&
      !unit.hasArmySupply &&
      unit.queuedTarget == null &&
      unit.merchantRoute == null &&
      player.fog.visibilityAt(unit.coordinate) == MapFogVisibilityView.visible;

  /// Consume only after handoff and playback, once this owner can act.
  List<VisibleUnitView> review(
    PlayerMapView player, {
    required Object session,
    Map<String, MapHexCoordinate> resume = const {},
  }) {
    observe(player, session: session);
    final turn = player.turnView;
    if (turn.ownState != RecipientTurnStateView.active ||
        !turn.canEndTurn ||
        turn.ownSubmitted ||
        turn.outcome.isTerminal) {
      return const [];
    }
    final orders = _orders[player.actorPlayerId]!;
    final result = <VisibleUnitView>[];
    for (final entry in {...resume, ...orders.pending}.entries) {
      final unit = player.controlledUnitById(entry.key);
      if (unit != null &&
          unit.coordinate == entry.value &&
          _needsReturn(unit, player)) {
        result.add(unit);
      }
    }
    // A sequential round can start before this seat's movement reset.
    // Keep an unchanged return until the engine advances or cancels it.
    orders.pending.removeWhere(
      (id, _) =>
          player.turnMode != MatchTurnModeView.sequential ||
          !orders.starts.containsKey(id),
    );
    return List.unmodifiable(result);
  }
}

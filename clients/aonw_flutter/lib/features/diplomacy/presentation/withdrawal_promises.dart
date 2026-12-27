import 'package:flutter/foundation.dart' show mergeSort;

import '../../map/presentation/geometry/odd_q_flat_top_geometry.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/diplomacy_view.dart';

typedef WithdrawalCity = ({int due, String name});

/// The recipient of a request promises to stay away from the sender's cities.
/// The reply window can close long before a promise is checked.
final class WithdrawalPromises {
  WithdrawalPromises._(this._player, this._pending);

  final PlayerMapView _player;
  final Map<String, List<DiplomaticMessageView>> _pending;

  bool get isEmpty => _pending.isEmpty;

  List<DiplomaticMessageView> forPartner(String id) =>
      List.unmodifiable(_pending[id] ?? const []);

  factory WithdrawalPromises.forPlayer(PlayerMapView player) {
    final pending = <String, List<DiplomaticMessageView>>{};
    for (final message in player.diplomacy.messages) {
      if (message.toPlayerId != player.actorPlayerId ||
          message.response != DiplomaticMessageResponseView.conciliatory ||
          !message.topic.involvesWithdrawal ||
          message.promiseDueTurn == null ||
          message.promiseBroken) {
        continue;
      }
      (pending[message.fromPlayerId] ??= []).add(message);
    }

    final actor = player.actorPlayerId;
    pending.removeWhere(
      (id, _) => id == actor || player.diplomacy.relationWith(id) == null,
    );
    for (final promises in pending.values) {
      mergeSort(
        promises,
        compare: (a, b) => a.promiseDueTurn!.compareTo(b.promiseDueTurn!),
      );
    }
    return WithdrawalPromises._(player, pending);
  }

  /// Only use city centers the recipient can see. A planned stop can be
  /// empty, unlike a position occupied by a unit in the Empire report.
  Map<MapHexCoordinate, List<WithdrawalCity>> near(
    bool Function(MapHexCoordinate) include,
  ) {
    if (_pending.isEmpty) return const {};
    final nearby = <MapHexCoordinate, List<WithdrawalCity>>{};
    for (final city in _player.cities) {
      final due = _pending[city.ownerPlayerId]?.first.promiseDueTurn;
      if (due == null ||
          _player.fog.visibilityAt(city.center) !=
              MapFogVisibilityView.visible) {
        continue;
      }
      for (final hex in _area(city.center)) {
        if (!include(hex)) continue;
        (nearby[hex] ??= []).add((due: due, name: city.name));
      }
    }
    for (final cities in nearby.values) {
      mergeSort(cities, compare: (a, b) => a.due.compareTo(b.due));
    }
    return nearby;
  }

  // Include the center and both rings. Index each city once per hex, so a
  // stack or overlapping areas never duplicate a unit in the report.
  static Set<MapHexCoordinate> _area(MapHexCoordinate center) {
    final ring = AonwOddQFlatTopGeometry.adjacent(center);
    return {
      center,
      ...ring,
      for (final hex in ring) ...AonwOddQFlatTopGeometry.adjacent(hex),
    };
  }
}

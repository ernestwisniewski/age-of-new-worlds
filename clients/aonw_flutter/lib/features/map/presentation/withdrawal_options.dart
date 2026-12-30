import '../../diplomacy/read_model/withdrawal_promises.dart';
import '../application/map_interaction_state.dart';
import '../read_model/map_view.dart';
import '../read_model/player_map_view.dart';
import '../read_model/visible_hostile_threats.dart';
import 'geometry/odd_q_flat_top_geometry.dart';
import 'map_target_feedback.dart';

enum WithdrawalBlock { noVisibleMove, promise, threat, mixed }

/// Visible information for a unit with no safe stop this turn. Only the
/// engine can verify whether a proposed destination has a legal route.
final class WithdrawalOptions {
  WithdrawalOptions._(this._map, this._player, this._interaction, this._origin);

  final MapView _map;
  final PlayerMapView _player;
  final MapInteractionState _interaction;
  final MapHexCoordinate _origin;

  late final zones = WithdrawalPromises.forPlayer(_player).near(_map.contains);
  late final threats = visibleHostileThreats(_player);
  late final WithdrawalCity city = zones[_origin]!.first;
  late final WithdrawalBlock block = _block();
  late final List<MapHexCoordinate> targets = _targets();

  /// Set [knownBlocked] only when the current preview cycle already reported
  /// zero exits for this exact selection.
  static WithdrawalOptions? forSelection({
    required MapView map,
    required PlayerMapView player,
    required MapInteractionState interaction,
    bool knownBlocked = false,
  }) {
    if (!knownBlocked) {
      final cycle = projectWithdrawalPreviewCycle(
        map: map,
        player: player,
        interaction: interaction,
      );
      if (cycle?.count != 0) return null;
    }
    final id = interaction.selectedUnitId;
    if (id == null || interaction.reachable == null) return null;
    final unit = player.controlledUnitById(id);
    if (unit == null) return null;
    final options = WithdrawalOptions._(
      map,
      player,
      interaction,
      unit.coordinate,
    );
    return options.zones.containsKey(unit.coordinate) ? options : null;
  }

  bool _open(MapHexCoordinate hex) =>
      hex != _origin &&
      (_interaction.movementError == null || hex != _interaction.selected) &&
      _player.controlledUnitAt(hex) == null &&
      !_player.hasVisibleForeignTargetAt(hex);

  bool _visible(MapHexCoordinate hex) =>
      _map.contains(hex) &&
      _player.fog.visibilityAt(hex) == MapFogVisibilityView.visible;

  // Keep the manual preview in the explanation even when its marker is hidden.
  late final _moves = {
    for (final tile in _interaction.reachable!.tiles)
      if (_visible(tile.coordinate) && _open(tile.coordinate)) tile.coordinate,
  };

  WithdrawalBlock _block() {
    if (_moves.isEmpty) return WithdrawalBlock.noVisibleMove;
    if (_moves.every(zones.containsKey)) return WithdrawalBlock.promise;
    if (_moves.any(zones.containsKey)) return WithdrawalBlock.mixed;
    return WithdrawalBlock.threat;
  }

  // Inspect successive rings around this turn's actual movement range.
  // Stop at fog and bound the work even on a fully revealed map.
  Iterable<Set<MapHexCoordinate>> _rings() sync* {
    final seen = {_origin, ..._moves};
    var ring = _moves;
    for (var depth = 0; depth < 8 && ring.isNotEmpty; depth++) {
      ring = ring
          .expand(AonwOddQFlatTopGeometry.adjacent)
          .where(seen.add)
          .where(_visible)
          .toSet();
      yield ring;
    }
  }

  bool _candidate(MapHexCoordinate hex) =>
      _open(hex) &&
      _interaction.reachable!.tileAt(hex) == null &&
      !zones.containsKey(hex) &&
      !threats.contains(hex);

  List<MapHexCoordinate> _targets() {
    const limit = 8;
    final nearest = <MapHexCoordinate>[];
    final terrainSamples = <MapTerrain, MapHexCoordinate>{};
    // Sample different terrain before filling the remaining slots by
    // proximity. An entire first ring can be water or mountains.
    var inspected = 0;
    for (final ring in _rings()) {
      for (final hex in ring.where(_candidate)) {
        terrainSamples.putIfAbsent(_map.tileAt(hex)!.displayTerrain, () => hex);
        if (nearest.length < limit) nearest.add(hex);
      }
      inspected++;
      if (inspected >= 3 && nearest.length >= limit) break;
    }
    return List.unmodifiable(
      {...terrainSamples.values, ...nearest}.take(limit),
    );
  }
}

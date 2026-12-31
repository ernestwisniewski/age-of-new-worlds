import '../../unit_actions/read_model/unit_action_options_view.dart';
import '../application/map_interaction_state.dart';
import '../read_model/map_view.dart';
import '../read_model/player_map_view.dart';

/// Share the same owner-only stop with the review and the unit sheet.
SupplyReturnStopView? visibleSupplyReturnStop(
  PlayerMapView player,
  VisibleUnitView unit,
) {
  if (unit.supplyReturnStop == null ||
      unit.ownerPlayerId != player.actorPlayerId ||
      !unit.needsArmySupply ||
      unit.hasArmySupply ||
      unit.queuedTarget != null ||
      unit.merchantRoute != null ||
      player.fog.visibilityAt(unit.coordinate) !=
          MapFogVisibilityView.visible) {
    return null;
  }
  return unit.supplyReturnStop;
}

/// Use one recipient check for the network count, unit list and map badges.
/// An incomplete snapshot can include an owned unit outside current sight.
Iterable<VisibleUnitView> visibleCutUnits(
  ArmySupplyMapView map,
  PlayerMapView player,
) sync* {
  for (final id in map.cutUnitIds) {
    final unit = player.controlledUnitById(id);
    if (unit != null &&
        unit.needsArmySupply &&
        !unit.hasArmySupply &&
        player.fog.visibilityAt(unit.coordinate) ==
            MapFogVisibilityView.visible) {
      yield unit;
    }
  }
}

/// Supply at a possible destination, using only the owner's current report.
enum SupplyCoverage { city, road, none, unknown }

SupplyCoverage supplyAt(
  ArmySupplyMapView supply,
  PlayerMapView player,
  MapHexCoordinate hex,
) {
  if (player.fog.visibilityAt(hex) == MapFogVisibilityView.hidden) {
    return SupplyCoverage.unknown;
  }
  if (supply.city.contains(hex)) return SupplyCoverage.city;
  if (supply.road.contains(hex)) return SupplyCoverage.road;
  return SupplyCoverage.none;
}

/// A route preview may change the selected hex, but never the unit or report.
ArmySupplyMapView? selectedSupplyMap(
  MapInteractionState interaction,
  PlayerMapView player,
) {
  final id = interaction.selectedUnitId;
  final deck = interaction.actionDeck;
  final options = deck?.options;
  if (id == null ||
      deck?.unitId != id ||
      options == null ||
      options.unitId != id ||
      options.supply == null ||
      !options.stamp.matches(player.stamp) ||
      player.controlledUnitById(id) == null) {
    return null;
  }
  return _allowsSupply(interaction, player) ? options.supplyMap : null;
}

/// A preview takes priority over a suggested path on the supply layer.
ArmySupplyRecoveryView? suggestedSupplyRoute(
  MapInteractionState interaction,
  PlayerMapView player,
) => interaction.route == null ? interaction.supplyRecoveryFor(player) : null;

bool _allowsSupply(MapInteractionState interaction, PlayerMapView player) =>
    interaction.selectionCommandsReady &&
    interaction.actionDeck?.queryFailure == null &&
    interaction.combat?.commandPending != true &&
    !interaction.hasOtherTargetingMode(player) &&
    !interaction.researchFocused &&
    !interaction.withdrawalSuggested &&
    interaction.movementError == null &&
    (interaction.route == null || interaction.currentRouteFor(player) != null);

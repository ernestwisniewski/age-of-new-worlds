part of 'map_target_feedback.dart';

/// A null withdrawal set means the unit is not choosing a withdrawal.
/// An empty one means no visible destination clears every known risk.
typedef MoveTargets = ({
  List<MapHexCoordinate> coordinates,
  Set<MapHexCoordinate>? withdrawal,
});

/// Persistent, current-turn hints for touch and keyboard. A tile absent from
/// the engine's reachable set may still be a valid multi-turn destination.
MoveTargets projectMoveTargets({
  required MapView map,
  required PlayerMapView player,
  required MapInteractionState interaction,
}) {
  const empty = (coordinates: <MapHexCoordinate>[], withdrawal: null);
  final unitId = interaction.selectedUnitId;
  final selected = interaction.selected;
  if (unitId == null || selected == null) return empty;
  final context = _TargetFeedbackContext(player, interaction, selected);
  final reachable = context._currentReachable(unitId);
  if (reachable == null) return empty;
  final coordinates = List<MapHexCoordinate>.unmodifiable({
    for (final tile in reachable.tiles)
      if (context._showMoveHint(map, tile.coordinate)) tile.coordinate,
  });
  return (
    coordinates: coordinates,
    withdrawal: _withdrawalTargets(player, reachable, coordinates),
  );
}

Set<MapHexCoordinate>? _withdrawalTargets(
  PlayerMapView player,
  ReachableView reachable,
  List<MapHexCoordinate> coordinates,
) {
  if (player.diplomacy.messages.isEmpty ||
      reachable.availableMovementUnits <= 0) {
    return null;
  }
  final unit = player.controlledUnitById(reachable.unitId);
  if (unit == null || !_canWithdraw(player, unit)) return null;

  // Anchor the risk at the unit, not at a tile selected for preview.
  // Match every promise in Empire, including those due in a later turn.
  final promises = WithdrawalPromises.forPlayer(player);
  final zones = promises.near(
    (hex) => hex == unit.coordinate || reachable.tileAt(hex) != null,
  );
  if (!zones.containsKey(unit.coordinate)) return null;
  final threats = visibleHostileThreats(player);
  return Set.unmodifiable(
    coordinates.where(
      (hex) => !zones.containsKey(hex) && !threats.contains(hex),
    ),
  );
}

bool _canWithdraw(PlayerMapView player, VisibleUnitView unit) =>
    player.turnView.ownState == RecipientTurnStateView.active &&
    !player.turnView.ownSubmitted &&
    !player.turnView.outcome.isTerminal &&
    player.fog.visibilityAt(unit.coordinate) == MapFogVisibilityView.visible &&
    unit.queuedTarget == null &&
    unit.merchantRoute == null;

extension _MoveTargetFeedback on _TargetFeedbackContext {
  ReachableView? _currentReachable(String unitId) {
    final reachable = interaction.reachable;
    if (reachable == null || reachable.unitId != unitId) return null;
    if (!_choosingMove || !current(reachable.stamp)) return null;
    return reachable.canRetainTargeting(player) ? reachable : null;
  }

  bool get _choosingMove =>
      interaction.moveTargeting &&
      !interaction.selectionCommandPending &&
      !interaction.researchFocused &&
      !interaction.hasOtherTargetingMode(player);

  bool _showMoveHint(MapView map, MapHexCoordinate target) {
    // The preview or its failure already owns that tile. A stale positive
    // hint must never sit underneath a rejection or an unverified result.
    if (target == interaction.route?.target ||
        (target == interaction.selected && interaction.movementError != null)) {
      return false;
    }
    return map.contains(target) &&
        player.fog.visibilityAt(target) == MapFogVisibilityView.visible &&
        player.controlledUnitAt(target) == null &&
        !player.hasVisibleForeignTargetAt(target);
  }
}

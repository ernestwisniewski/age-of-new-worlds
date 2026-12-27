part of 'map_target_feedback.dart';

/// A null withdrawal set means the unit is not choosing a withdrawal.
/// An empty one means no visible destination clears every known risk.
typedef MoveTargets = ({
  List<MapHexCoordinate> coordinates,
  Set<MapHexCoordinate>? withdrawal,
});

/// `current` is one-based and absent until a safe exit is previewed.
typedef WithdrawalPreviewCycle = ({
  int count,
  int? current,
  MapHexCoordinate? next,
});

WithdrawalPreviewCycle? projectWithdrawalPreviewCycle({
  required MapView map,
  required PlayerMapView player,
  required MapInteractionState interaction,
}) {
  final reachable = interaction.reachable;
  if (reachable == null ||
      player.diplomacy.messages.isEmpty ||
      !interaction.selectionCommandsReady ||
      interaction.hasExclusiveOrder) {
    return null;
  }
  final preview = interaction.currentRouteFor(player);
  if (interaction.route != null &&
      preview == null &&
      interaction.movementError == null) {
    return null;
  }

  final exits = projectMoveTargets(
    map: map,
    player: player,
    interaction: _includePreviewTile(interaction, preview),
  ).withdrawal;
  if (exits == null) return null;
  return _cycleExits(reachable, exits, preview?.target);
}

// Only the renderer hides the marker under a valid one-turn preview.
// Recheck its safety with all other tiles, keeping failed targets excluded.
MapInteractionState _includePreviewTile(
  MapInteractionState interaction,
  RoutePlanView? preview,
) {
  if (preview == null ||
      preview.estimatedTurns != 1 ||
      preview.destination != preview.target) {
    return interaction;
  }
  return interaction.copyWith(clearRoute: true);
}

WithdrawalPreviewCycle _cycleExits(
  ReachableView reachable,
  Set<MapHexCoordinate> exits,
  MapHexCoordinate? preview,
) {
  final ordered = [for (final hex in exits) reachable.tileAt(hex)!]
    ..sort(_compareWithdrawalTiles);
  final count = ordered.length;
  final index = ordered.indexWhere((tile) => tile.coordinate == preview);
  return (
    count: count,
    current: index < 0 ? null : index + 1,
    next: count == 0 || (count == 1 && index == 0)
        ? null
        : ordered[(index + 1) % count].coordinate,
  );
}

int _compareWithdrawalTiles(ReachableTileView a, ReachableTileView b) {
  final cost = a.costUnits.compareTo(b.costUnits);
  if (cost != 0) return cost;
  final column = a.coordinate.col.compareTo(b.coordinate.col);
  if (column != 0) return column;
  return a.coordinate.row.compareTo(b.coordinate.row);
}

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

/// A spent unit opened from the turn review has no movement targeting.
bool withdrawalOutOfMoves(
  PlayerMapView player,
  MapInteractionState interaction,
) {
  final reach = interaction.reachable;
  if (reach == null ||
      reach.availableMovementUnits != 0 ||
      reach.unitId != interaction.selectedUnitId ||
      player.diplomacy.messages.isEmpty ||
      !reach.stamp.matches(player.stamp) ||
      !reach.canRetainTargeting(player)) {
    return false;
  }
  final unit = player.controlledUnitById(reach.unitId)!;
  if (interaction.selected != unit.coordinate ||
      !_canWithdraw(player, unit) ||
      !_idleSelection(interaction, player)) {
    return false;
  }
  return WithdrawalPromises.forPlayer(
    player,
  ).near((hex) => hex == unit.coordinate).isNotEmpty;
}

bool _idleSelection(MapInteractionState state, PlayerMapView player) =>
    state.selectionCommandsReady &&
    !state.hasExclusiveOrder &&
    !state.hasOtherTargetingMode(player) &&
    !state.researchFocused &&
    state.movementError == null &&
    state.route == null;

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

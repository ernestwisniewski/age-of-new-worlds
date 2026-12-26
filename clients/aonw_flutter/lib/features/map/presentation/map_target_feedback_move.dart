part of 'map_target_feedback.dart';

/// Persistent, current-turn hints for touch and keyboard. A tile absent from
/// the engine's reachable set may still be a valid multi-turn destination.
List<MapHexCoordinate> projectMoveTargetCoordinates({
  required MapView map,
  required PlayerMapView player,
  required MapInteractionState interaction,
}) {
  final unitId = interaction.selectedUnitId;
  final selected = interaction.selected;
  if (unitId == null || selected == null) return const [];
  final context = _TargetFeedbackContext(player, interaction, selected);
  final reachable = context._currentReachable(unitId);
  if (reachable == null) return const [];
  return List.unmodifiable({
    for (final tile in reachable.tiles)
      if (context._showMoveHint(map, tile.coordinate)) tile.coordinate,
  });
}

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

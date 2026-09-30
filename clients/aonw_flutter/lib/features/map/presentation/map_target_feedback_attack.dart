part of 'map_target_feedback.dart';

/// Copies only current, disclosed targets supplied by the selected-unit query.
List<MapHexCoordinate> projectAttackTargetCoordinates({
  required MapView map,
  required PlayerMapView player,
  required MapInteractionState interaction,
}) {
  final intent = interaction.attackTargeting;
  final state = interaction.actionDeck;
  final options = state?.options;
  if (intent == null || state == null || options == null) {
    return const [];
  }
  if (_attackQueryUnavailable(interaction) ||
      !_attackSelectionMatches(interaction, player)) {
    return const [];
  }
  final context = _TargetFeedbackContext(
    player,
    interaction,
    interaction.selected ?? const (col: 0, row: 0),
  );
  if (!context.current(intent.stamp) || !context.current(options.stamp)) {
    return const [];
  }
  return _disclosedAttackCoordinates(options.attack.targets, map, player);
}

List<MapHexCoordinate> _disclosedAttackCoordinates(
  List<UnitAttackTargetView> targets,
  MapView map,
  PlayerMapView player,
) => List.unmodifiable({
  for (final target in targets)
    if (map.contains(target.coordinate) &&
        player.fog.visibilityAt(target.coordinate) ==
            MapFogVisibilityView.visible &&
        combatTargetIsDisclosed(player, target.target, target.coordinate))
      target.coordinate,
});

bool _attackQueryUnavailable(MapInteractionState interaction) {
  final state = interaction.actionDeck!;
  return state.loading ||
      state.queryFailure != null ||
      state.commandPending ||
      !state.options!.attack.canStartTargeting;
}

bool _attackSelectionMatches(
  MapInteractionState interaction,
  PlayerMapView player,
) {
  final intent = interaction.attackTargeting!;
  final state = interaction.actionDeck!;
  return intent.unitId == interaction.selectedUnitId &&
      state.unitId == intent.unitId &&
      state.options!.unitId == intent.unitId &&
      player.controlledUnitById(intent.unitId) != null;
}

extension _AttackSelectionFeedback on _TargetFeedbackContext {
  MapTargetFeedbackView? attackSelectionFeedback(MapView map) {
    if (interaction.attackTargeting == null) {
      return null;
    }
    final targets = projectAttackTargetCoordinates(
      map: map,
      player: player,
      interaction: interaction,
    );
    if (!targets.contains(coordinate)) {
      return feedback(MapTargetFeedbackKind.attack);
    }
    final combat = interaction.combat;
    if (combat?.defenderCoordinate == coordinate) {
      return _attack(combat);
    }
    return feedback(
      MapTargetFeedbackKind.attack,
      status: MapTargetFeedbackStatus.available,
    );
  }
}

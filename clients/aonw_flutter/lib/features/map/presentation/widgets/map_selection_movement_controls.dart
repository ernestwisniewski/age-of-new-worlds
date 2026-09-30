part of 'map_selection_overlay.dart';

final class _SelectedUnitMovement extends StatelessWidget {
  const _SelectedUnitMovement({
    required this.interaction,
    required this.foundingActive,
  });

  final MapInteractionState interaction;
  final bool foundingActive;

  @override
  Widget build(BuildContext context) =>
      foundingActive ||
          interaction.combat != null ||
          interaction.attackTargeting != null
      ? const SizedBox.shrink()
      : _MovementControls(interaction: interaction);
}

final class _MovementControls extends StatelessWidget {
  const _MovementControls({required this.interaction});

  final MapInteractionState interaction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final route = interaction.route;
    if (route == null) {
      return interaction.moveTargeting && !interaction.movementPending
          ? Text(l10n.chooseHighlightedDestination)
          : const SizedBox.shrink();
    }
    return Text(
      l10n.routeSummary(route.totalCostUnits, route.remainingMovementUnits),
    );
  }
}

final class _MoveTargetingToggle extends StatelessWidget {
  const _MoveTargetingToggle({required this.active, required this.onToggle});
  final bool active;
  final VoidCallback? onToggle;
  @override
  Widget build(BuildContext context) => AonwToolbarButton(
    key: const ValueKey('unit-move-targeting'),
    selected: active,
    tooltip: context.aonwL10n.moveTargeting,
    icon: AonwToolbarIconData.move,
    onPressed: onToggle,
  );
}

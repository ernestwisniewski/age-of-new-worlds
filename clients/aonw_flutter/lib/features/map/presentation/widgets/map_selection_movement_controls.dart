part of 'map_selection_overlay.dart';

String Function(int) _movementFormatter(
  AonwLocalizations l10n,
  UnitActionOptionsView options,
) {
  final format = NumberFormat('0.#', l10n.localeName);
  return (units) => format.format(units / options.movementUnitsPerPoint);
}

final class _SelectedUnitMovement extends StatelessWidget {
  const _SelectedUnitMovement({
    required this.interaction,
    required this.foundingActive,
    required this.options,
  });

  final MapInteractionState interaction;
  final bool foundingActive;
  final UnitActionOptionsView? options;

  @override
  Widget build(BuildContext context) {
    if (foundingActive ||
        interaction.combat != null ||
        interaction.attackTargeting != null) {
      return const SizedBox.shrink();
    }
    final l10n = context.aonwL10n;
    final route = interaction.route;
    if (route == null) {
      return interaction.moveTargeting && !interaction.movementPending
          ? Text(l10n.chooseHighlightedDestination)
          : const SizedBox.shrink();
    }
    final current = options;
    if (current == null) return const SizedBox.shrink();
    final points = _movementFormatter(l10n, current);
    return Text(
      l10n.routeSummary(
        points(route.totalCostUnits),
        points(route.remainingMovementUnits),
      ),
    );
  }
}

final class _MoveTargetingToggle extends StatelessWidget {
  const _MoveTargetingToggle({
    required this.active,
    required this.onToggle,
    required this.queuedMove,
    required this.canCancelOrder,
    required this.onCancelOrder,
  });
  final bool active;
  final VoidCallback? onToggle;
  final QueuedUnitMoveView? queuedMove;
  final bool canCancelOrder;
  final VoidCallback onCancelOrder;
  @override
  Widget build(BuildContext context) {
    final cancelsOrder = queuedMove != null && !active;
    return AonwToolbarButton(
      key: const ValueKey('unit-move-targeting'),
      selected: active || queuedMove != null,
      danger: cancelsOrder,
      prominent: !active && queuedMove == null && onToggle != null,
      tooltip: cancelsOrder
          ? context.aonwL10n.unitActionLabel('cancelMove')
          : context.aonwL10n.moveTargeting,
      icon: AonwToolbarIconData.move,
      badgeLabel: queuedMove?.futureTurns?.toString(),
      onPressed: cancelsOrder
          ? canCancelOrder
                ? onCancelOrder
                : null
          : onToggle,
    );
  }
}

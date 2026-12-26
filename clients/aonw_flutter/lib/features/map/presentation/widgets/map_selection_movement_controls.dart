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
        interaction.movementError != null ||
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
    final cost = l10n.routeSummary(
      points(route.totalCostUnits),
      points(route.remainingMovementUnits),
    );
    if (!AonwHudFrame.reservesMenu(context)) return Text(cost);
    return _routeDetails(l10n.moveTurnCost(route.estimatedTurns), cost);
  }

  Widget _routeDetails(String turns, String cost) => Semantics(
    liveRegion: true,
    container: true,
    child: Wrap(
      spacing: AonwSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AonwSpacing.xs,
          children: [
            const AonwToolbarIcon(
              AonwToolbarIconData.hourglass,
              size: 16,
              color: AonwMapStyle.gold,
            ),
            Flexible(
              child: Text(
                turns,
                key: const ValueKey('route-turns'),
                style: AonwTextStyles.commandLabel.copyWith(
                  color: AonwMapStyle.gold,
                ),
              ),
            ),
          ],
        ),
        Text(
          cost,
          style: AonwTextStyles.commandLabel.copyWith(
            color: AonwColorTokens.textSecondary,
          ),
        ),
      ],
    ),
  );
}

AonwToolbarButton _moveTargetingButton(
  BuildContext context, {
  required bool active,
  required VoidCallback? onToggle,
  required QueuedUnitMoveView? queuedMove,
  required bool canCancelOrder,
  required VoidCallback onCancelOrder,
}) {
  final cancelsOrder = queuedMove != null && !active;
  return AonwToolbarButton(
    key: const ValueKey('unit-move-targeting'),
    selected: active || queuedMove != null,
    danger: cancelsOrder,
    prominent: !active && queuedMove == null && onToggle != null,
    tooltip: cancelsOrder
        ? context.aonwL10n.unitActionLabel('cancelMove')
        : context.aonwL10n.moveTargeting,
    icon: cancelsOrder ? AonwToolbarIconData.close : AonwToolbarIconData.move,
    showLabel: cancelsOrder,
    labelStyle: AonwTextStyles.commandLabel,
    badgeLabel: queuedMove?.futureTurns?.toString(),
    onPressed: cancelsOrder
        ? canCancelOrder
              ? onCancelOrder
              : null
        : onToggle,
  );
}

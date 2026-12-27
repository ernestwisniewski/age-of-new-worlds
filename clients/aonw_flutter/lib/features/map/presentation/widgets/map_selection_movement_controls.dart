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

final class _RouteWithdrawalWarning extends StatelessWidget {
  const _RouteWithdrawalWarning(this.risk);

  final RouteWithdrawalRisk risk;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final location = switch (risk.stopTurn) {
      final turn? => l10n.routeWithdrawalStop(risk.city, turn),
      null => l10n.routeWithdrawalDestination(risk.city),
    };
    return Semantics(
      key: const ValueKey('route-withdrawal-warning'),
      container: true,
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AonwSpacing.sm,
          children: [
            const AonwToolbarIcon(
              AonwToolbarIconData.warning,
              size: 18,
              color: AonwColorTokens.warning,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AonwSpacing.xs,
                children: [
                  Text(
                    l10n.empireWithdrawalRisk,
                    style: AonwTextStyles.bodyStrong.copyWith(
                      color: AonwColorTokens.warning,
                    ),
                  ),
                  Text(
                    '$location. ${l10n.routeWithdrawalDistance(risk.due)}',
                    style: AonwTextStyles.body,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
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

extension _WithdrawalHint on _MapSelectionPanel {
  _WithdrawalTileHint? _withdrawalHint() {
    if (readOnly ||
        !interaction.moveTargeting ||
        interaction.movementError != null ||
        interaction.route != null ||
        player.diplomacy.messages.isEmpty) {
      return null;
    }
    final targets = projectMoveTargets(
      map: scene.map,
      player: player,
      interaction: interaction,
    ).withdrawal;
    return targets == null ? null : _WithdrawalTileHint(targets.length);
  }
}

final class _WithdrawalTileHint extends StatelessWidget {
  const _WithdrawalTileHint(this.count);

  final int count;

  // Leave the map and side controls clear at large text sizes. The same
  // legend remains in the scrollable unit details on compact screens.
  Widget? aboveToolbar(BuildContext context) {
    final height =
        MediaQuery.sizeOf(context).height -
        MediaQuery.paddingOf(context).vertical;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return height >= 540 && height >= 500 * scale ? this : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final color = count == 0
        ? AonwColorTokens.warning
        : MapPalette.withdrawalTarget;
    final label = count == 0
        ? l10n.withdrawalNoTile
        : l10n.withdrawalTileCount(count);
    return Padding(
      padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
      child: Tooltip(
        message: l10n.withdrawalTileHelp,
        child: AonwHudSurface(
          key: const ValueKey('withdrawal-tile-hint'),
          elevation: AonwHudElevation.flat,
          liveRegion: true,
          accent: color,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AonwSpacing.sm,
            children: [
              Icon(
                count == 0 ? Icons.info_outline : Icons.check_rounded,
                color: color,
                size: 20,
              ),
              Flexible(
                child: Text(
                  label,
                  style: AonwTextStyles.bodyStrong.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

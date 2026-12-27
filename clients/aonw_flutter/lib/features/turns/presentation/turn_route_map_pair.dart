part of 'turn_route_map_overlay.dart';

/// The left route is always the one the order button will confirm. Changing
/// the right route or inspecting a blue badge never changes this choice.
final class _RoutePair extends StatelessWidget {
  const _RoutePair(this.overlay, this.other);

  final TurnRouteMapOverlay overlay;
  final RouteMapComparison other;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final cycle = overlay.onCycle;
    final swap = IconButton(
      key: const ValueKey('turn-route-map-swap'),
      tooltip: l10n.routeMapSwap(other.number),
      icon: const Icon(
        Icons.swap_horiz_rounded,
        color: AonwColorTokens.brandLight,
      ),
      onPressed: other.swap,
    );
    final remove = IconButton(
      key: const ValueKey('turn-route-map-remove'),
      tooltip: l10n.routeMapRemove,
      icon: const Icon(Icons.close, color: AonwColorTokens.brandLight),
      onPressed: other.remove,
    );
    final previous = cycle == null
        ? null
        : _arrow('previous-route', l10n.routeMapPreviousComparison, -1, cycle);
    final next = cycle == null
        ? null
        : _arrow('next-route', l10n.routeMapNextComparison, 1, cycle);
    return Semantics(
      liveRegion: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 435;
          final first = Expanded(child: _label(l10n, true));
          final delta = _difference(l10n);
          if (compact) {
            return Column(
              spacing: AonwSpacing.xs,
              children: [
                Row(
                  spacing: AonwSpacing.xs,
                  children: [
                    first,
                    swap,
                    Expanded(child: _label(l10n, false)),
                  ],
                ),
                Row(
                  children: [
                    ?previous,
                    Expanded(child: delta),
                    ?next,
                    const SizedBox(width: AonwSpacing.sm),
                    remove,
                  ],
                ),
              ],
            );
          }
          return Row(
            children: [
              first,
              swap,
              const SizedBox(width: AonwSpacing.sm),
              ?previous,
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [_label(l10n, false), delta],
                ),
              ),
              ?next,
              const SizedBox(width: AonwSpacing.sm),
              remove,
            ],
          );
        },
      ),
    );
  }

  Widget _label(AonwLocalizations l10n, bool selected) {
    final color = selected
        ? MapPalette.withdrawalTarget
        : MapPalette.routeSecondary;
    final plan = selected ? overlay.plan : other.plan;
    final number = selected ? overlay.number : other.number;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AonwSpacing.sm,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AonwSpacing.xs,
          children: [
            Icon(
              selected ? Icons.check_circle : Icons.square_rounded,
              color: color,
              size: 15,
            ),
            Flexible(
              child: Text(
                l10n.routeMapNumber(number),
                semanticsLabel: selected ? l10n.routeSelected(number) : null,
                textAlign: TextAlign.center,
                style: AonwTextStyles.bodyStrong.copyWith(color: color),
              ),
            ),
          ],
        ),
        Text(
          l10n.moveTurnCost(plan.proposedTurns),
          style: AonwTextStyles.bodyStrong,
          textAlign: TextAlign.center,
        ),
        if (plan.nearDangerStops > 0)
          Tooltip(
            message: l10n.routeNearDanger(plan.nearDangerStops),
            child: Text(
              '! ${plan.nearDangerStops}',
              semanticsLabel: l10n.routeNearDanger(plan.nearDangerStops),
              style: AonwTextStyles.bodyStrong.copyWith(
                color: AonwColorTokens.warning,
              ),
            ),
          ),
      ],
    );
  }

  Widget _difference(AonwLocalizations l10n) {
    final diff = other.plan.proposedTurns - overlay.plan.proposedTurns;
    final label = diff == 0
        ? l10n.routeMapEqual
        : '${diff > 0 ? '+' : '−'}${l10n.moveTurnCost(diff.abs())}';
    return Text(
      label,
      key: const ValueKey('turn-route-map-difference'),
      textAlign: TextAlign.center,
      style: AonwTextStyles.bodyStrong.copyWith(
        color: MapPalette.routeSecondary,
      ),
    );
  }
}

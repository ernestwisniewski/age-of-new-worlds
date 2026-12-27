part of 'turn_route_map_overlay.dart';

final class _RouteMapHeader extends StatelessWidget {
  const _RouteMapHeader(this.overlay);

  final TurnRouteMapOverlay overlay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final cycle = overlay.onCycle;
    final plan = overlay.plan;
    final points = NumberFormat(
      '0.#',
      l10n.localeName,
    ).format(plan.proposedCostUnits / overlay.unitsPerPoint);
    return Column(
      spacing: AonwSpacing.xs,
      children: [
        Row(
          children: [
            if (cycle != null)
              _arrow('previous-route', l10n.routeMapPreviousRoute, -1, cycle),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AonwSpacing.sm,
                  children: [
                    Text(
                      cycle == null
                          ? overlay.unitName
                          : l10n.routeSelected(overlay.number),
                      style: AonwTextStyles.bodyStrong.copyWith(
                        color: MapPalette.withdrawalTarget,
                      ),
                    ),
                    Text(
                      l10n.moveTurnCost(plan.proposedTurns),
                      style: AonwTextStyles.bodyStrong,
                    ),
                    Text(
                      l10n.merchantDestinationCost(points),
                      style: AonwTextStyles.bodyStrong,
                    ),
                  ],
                ),
              ),
            ),
            if (cycle != null)
              _arrow('next-route', l10n.routeMapNextRoute, 1, cycle),
          ],
        ),
        _legend(l10n),
      ],
    );
  }

  Widget _legend(AonwLocalizations l10n) => Wrap(
    alignment: WrapAlignment.center,
    spacing: AonwSpacing.md,
    runSpacing: AonwSpacing.xs,
    children: [
      if (overlay.preview.threats.isNotEmpty)
        _key(
          l10n.routeMapThreat,
          Icons.warning_amber_rounded,
          const Color(0xFFFF9696),
        ),
      if (overlay.preview.withdrawal.isNotEmpty)
        _key(
          l10n.routeMapWithdrawal,
          Icons.hexagon_outlined,
          AonwColorTokens.warning,
        ),
      if (overlay.plan.nearDangerStops > 0)
        _key(
          l10n.routeNearDanger(overlay.plan.nearDangerStops),
          Icons.near_me_outlined,
          AonwColorTokens.warning,
        ),
      Text(
        overlay.preview.route == null
            ? l10n.routeMapMerchant
            : l10n.routeMapTurns,
        textAlign: TextAlign.center,
        style: AonwTextStyles.bodySmall,
      ),
    ],
  );

  Widget _key(String label, IconData icon, Color color) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: AonwSpacing.xs,
    children: [
      Icon(icon, size: 15, color: color),
      Flexible(
        child: Text(
          label,
          style: AonwTextStyles.bodySmall.copyWith(color: color),
        ),
      ),
    ],
  );
}

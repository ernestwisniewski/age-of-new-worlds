part of 'turn_route_map_overlay.dart';

final class _RouteMapHeader extends StatelessWidget {
  const _RouteMapHeader(this.overlay);

  final TurnRouteMapOverlay overlay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final plan = overlay.plan;
    final points = NumberFormat(
      '0.#',
      l10n.localeName,
    ).format(plan.proposedCostUnits / overlay.unitsPerPoint);
    final narrow =
        MediaQuery.sizeOf(context).width < 415 &&
        MediaQuery.textScalerOf(context).scale(12) > 15;
    final cost = Text(
      l10n.merchantDestinationCost(points),
      style: AonwTextStyles.bodyStrong,
    );
    return Column(
      spacing: AonwSpacing.xs,
      children: [
        if (overlay.comparison case final comparison?)
          _RoutePair(overlay, comparison)
        else
          _single(context, l10n, narrow ? null : cost),
        // Long localized legends must not scroll the route controls out of view.
        if (MediaQuery.textScalerOf(context).scale(12) > 15 ||
            MediaQuery.sizeOf(context).height < 400)
          SingleChildScrollView(
            primary: false,
            scrollDirection: Axis.horizontal,
            child: _legend(
              l10n,
              cost: narrow && overlay.comparison == null ? cost : null,
            ),
          )
        else
          _legend(l10n),
      ],
    );
  }

  Widget _single(BuildContext context, AonwLocalizations l10n, Widget? cost) {
    final cycle = overlay.onCycle;
    final label = cost == null
        ? l10n.routeMapNumber(overlay.number)
        : l10n.routeSelected(overlay.number);
    return Row(
      spacing: AonwSpacing.xs,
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
                  cycle == null ? overlay.unitName : label,
                  textAlign: TextAlign.center,
                  style: AonwTextStyles.bodyStrong.copyWith(
                    color: MapPalette.withdrawalTarget,
                  ),
                ),
                Text(
                  l10n.moveTurnCost(overlay.plan.proposedTurns),
                  style: AonwTextStyles.bodyStrong,
                ),
                ?cost,
              ],
            ),
          ),
        ),
        if (cycle != null)
          _arrow('next-route', l10n.routeMapNextRoute, 1, cycle),
        if (overlay.onAdd case final add?) _add(context, l10n, add),
      ],
    );
  }

  Widget _add(BuildContext context, AonwLocalizations l10n, VoidCallback add) {
    const key = ValueKey('turn-route-map-add');
    if (MediaQuery.sizeOf(context).width < 560 ||
        MediaQuery.textScalerOf(context).scale(12) > 15) {
      return IconButton(
        key: key,
        tooltip: l10n.routeMapAdd,
        icon: const Icon(Icons.add_rounded, color: AonwColorTokens.brandLight),
        onPressed: add,
      );
    }
    return AonwButton(
      key: key,
      label: l10n.routeMapAdd,
      icon: const Icon(Icons.add_rounded, size: 18),
      variant: AonwButtonVariant.secondary,
      onPressed: add,
    );
  }

  Widget _legend(AonwLocalizations l10n, {Widget? cost}) => Wrap(
    alignment: WrapAlignment.center,
    spacing: AonwSpacing.md,
    runSpacing: AonwSpacing.xs,
    children: [
      ?cost,
      if (overlay.preview.hasSharedEdges)
        _key(
          l10n.routeMapShared,
          Icons.horizontal_rule_rounded,
          MapPalette.route,
        ),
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
      if (overlay.comparison != null &&
          (overlay.plan.nearDangerStops > 0 ||
              overlay.comparison!.plan.nearDangerStops > 0))
        _key(
          l10n.routeMapNearby,
          Icons.priority_high_rounded,
          AonwColorTokens.warning,
        ),
      if (overlay.comparison == null && overlay.plan.nearDangerStops > 0)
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

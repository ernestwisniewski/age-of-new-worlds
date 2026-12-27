part of 'turn_route_map_overlay.dart';

typedef _ScheduledStop = ({int turn, int index, bool secondary});

// Step through both itineraries chronologically. Keep simultaneous stops
// separate so the player can inspect each location and its exposure.
List<_ScheduledStop> _timeline(MapRouteReview review) {
  final other = review.secondary;
  final entries = [
    for (final (i, stop) in review.stops.indexed)
      (turn: stop.turn, index: i, secondary: false),
    if (other != null)
      for (final (i, stop) in other.stops.indexed)
        (turn: stop.turn, index: i, secondary: true),
  ];
  if (other != null) {
    entries.sort((a, b) {
      final order = a.turn.compareTo(b.turn);
      if (order != 0 || a.secondary == b.secondary) return order;
      return a.secondary ? 1 : -1;
    });
  }
  return entries;
}

final class _StopDetail extends StatelessWidget {
  const _StopDetail(this.overlay, this.entry);

  final TurnRouteMapOverlay overlay;
  final _ScheduledStop entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final route = entry.secondary
        ? overlay.preview.secondary!
        : overlay.preview;
    final number = entry.secondary
        ? overlay.comparison!.number
        : overlay.number;
    final color = entry.secondary
        ? MapPalette.routeSecondary
        : MapPalette.withdrawalTarget;
    final label = entry.index == route.stops.length - 1
        ? l10n.routeMapDestination
        : l10n.routeMapStop(entry.index + 1, route.stops.length);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AonwSpacing.sm,
          children: [
            if (overlay.comparison == null)
              const Icon(
                Icons.fit_screen_rounded,
                size: 18,
                color: AonwColorTokens.brandLight,
              )
            else
              Text(
                l10n.routeMapNumber(number),
                style: AonwTextStyles.bodyStrong.copyWith(color: color),
              ),
            Text(label, style: AonwTextStyles.bodyStrong),
            Text(
              l10n.activityTurn(entry.turn),
              style: AonwTextStyles.bodyStrong.copyWith(color: color),
            ),
          ],
        ),
        _risk(l10n, route.riskAt(route.stops[entry.index])),
      ],
    );
  }

  Widget _risk(AonwLocalizations l10n, MapStopRisk risk) {
    final (label, icon, color) = switch (risk) {
      MapStopRisk.clear => (
        l10n.routeMapClear,
        Icons.check_circle_outline,
        AonwColorTokens.successLight,
      ),
      MapStopRisk.nearby => (
        l10n.routeMapNearby,
        Icons.warning_amber_rounded,
        AonwColorTokens.warning,
      ),
      MapStopRisk.withdrawal => (
        l10n.routeMapWithdrawal,
        Icons.hexagon_outlined,
        AonwColorTokens.warning,
      ),
      MapStopRisk.threat => (
        l10n.routeMapThreat,
        Icons.warning_rounded,
        const Color(0xFFFF9696),
      ),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AonwSpacing.xs,
      children: [
        Icon(icon, size: 15, color: color),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AonwTextStyles.bodySmall.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

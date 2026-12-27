part of 'turn_route_map_overlay.dart';

/// Both columns always refer to the same calendar turn. The forecast for a
/// promise is fixed by the planned exit, not the current slider position.
final class _TimelineSummary extends StatelessWidget {
  const _TimelineSummary(this.overlay);

  final TurnRouteMapOverlay overlay;

  @override
  Widget build(BuildContext context) {
    final preview = overlay.preview;
    final turn = preview.simulationTurn!;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _ForecastColumn(
              route: preview,
              number: overlay.number,
              turn: turn,
              secondary: false,
            ),
          ),
          const VerticalDivider(
            width: 14,
            color: AonwColorTokens.chipSurfaceDim,
          ),
          Expanded(
            child: _ForecastColumn(
              route: preview.secondary!,
              number: overlay.comparison!.number,
              turn: turn,
              secondary: true,
            ),
          ),
        ],
      ),
    );
  }
}

final class _ForecastColumn extends StatelessWidget {
  const _ForecastColumn({
    required this.route,
    required this.number,
    required this.turn,
    required this.secondary,
  });

  final MapRouteReview route;
  final int number;
  final int turn;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final color = secondary
        ? MapPalette.routeSecondary
        : MapPalette.withdrawalTarget;
    return Column(
      key: ValueKey(('route-timeline-plan', number)),
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AonwSpacing.xs,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AonwSpacing.xs,
              children: [
                Icon(
                  secondary ? Icons.square_rounded : Icons.circle,
                  size: 12,
                  color: color,
                ),
                Flexible(
                  child: Text(
                    l10n.routeMapNumber(number),
                    textAlign: TextAlign.center,
                    style: AonwTextStyles.bodyStrong.copyWith(color: color),
                  ),
                ),
              ],
            ),
            _position(l10n, color),
          ],
        ),
        ..._assessment(l10n),
      ],
    );
  }

  Widget _position(AonwLocalizations l10n, Color color) {
    final tile = route.positionAt(turn);
    final arrived = turn >= route.stops.last.turn;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AonwSpacing.xs,
      children: [
        Flexible(
          child: Text(
            l10n.routeTimelinePosition(tile.col, tile.row),
            textAlign: TextAlign.center,
            style: AonwTextStyles.bodyStrong,
          ),
        ),
        // Keep the panel and camera steady when a unit arrives.
        SizedBox.square(
          dimension: 15,
          child: arrived
              ? Tooltip(
                  message: l10n.routeMapDestination,
                  child: Icon(Icons.flag_rounded, size: 15, color: color),
                )
              : null,
        ),
      ],
    );
  }

  List<Widget> _assessment(AonwLocalizations l10n) {
    if (route.route == null) return [_line(l10n.routeMapMerchant)];
    final exit = route.exitTurn;
    final window = route.withdrawalWindow;
    return [
      if (exit != null)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AonwSpacing.xs),
          decoration: turn == exit
              ? BoxDecoration(
                  color: AonwColorTokens.successLight.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(4),
                )
              : null,
          child: _line(
            l10n.routeTimelineExit(exit),
            color: turn >= exit
                ? AonwColorTokens.successLight
                : AonwColorTokens.textPrimary,
          ),
        )
      else if (!route.avoidsPromise)
        _line(l10n.routeTimelineOutside),
      if (window != null) ...[
        _line(
          window.exitTurn == exit
              ? l10n.routeTimelineDue(window.city, window.due)
              : l10n.withdrawalPlanTiming(
                  window.city,
                  window.exitTurn,
                  window.due,
                ),
        ),
        _margin(l10n, window.margin),
      ] else if (route.avoidsPromise)
        _line(l10n.routeTimelineAvoided, color: AonwColorTokens.successLight),
    ];
  }

  Widget _margin(AonwLocalizations l10n, int turns) {
    final duration = l10n.moveTurnCost(turns.abs());
    final (label, color) = switch (turns) {
      > 0 => (l10n.routeTimelineMargin(duration), AonwColorTokens.successLight),
      0 => (l10n.routeTimelineTight, AonwColorTokens.warning),
      _ => (l10n.routeTimelineLate(duration), const Color(0xFFFF9696)),
    };
    return Text(
      label,
      textAlign: TextAlign.center,
      style: AonwTextStyles.bodyStrong.copyWith(color: color),
    );
  }

  Widget _line(String label, {Color color = AonwColorTokens.textSecondary}) =>
      Text(
        label,
        textAlign: TextAlign.center,
        style: AonwTextStyles.bodySmall.copyWith(color: color),
      );
}

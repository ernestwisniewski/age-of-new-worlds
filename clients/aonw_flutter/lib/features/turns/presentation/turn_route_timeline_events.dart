part of 'turn_route_map_overlay.dart';

typedef _RouteEvent = ({IconData icon, String label});

/// Several events may share a turn, including entering and leaving a zone
/// during the same march. The markers and the picker use the same dates.
Map<int, List<_RouteEvent>> _eventsFor(
  MapRouteReview route,
  AonwLocalizations l10n,
) {
  final dates = <int, List<_RouteEvent>>{};
  void add(int? turn, IconData icon, String label) {
    if (turn != null) (dates[turn] ??= []).add((icon: icon, label: label));
  }

  add(
    route.firstDangerTurn,
    Icons.warning_amber_rounded,
    l10n.routeTimelineDanger,
  );
  add(route.exitTurn, Icons.shield_outlined, l10n.routeTimelineClear);
  if (route.withdrawalWindow case final window?) {
    if (window.exitTurn != route.exitTurn) {
      add(
        window.exitTurn,
        Icons.exit_to_app_rounded,
        '${l10n.routeTimelineDeparture} · ${window.city}',
      );
    }
    add(
      window.due,
      Icons.hourglass_bottom_rounded,
      '${l10n.routeTimelineDeadline} · ${window.city}',
    );
  }
  add(route.stops.last.turn, Icons.flag_rounded, l10n.routeTimelineArrival);
  return dates;
}

final class _TimelineEvents extends StatelessWidget {
  const _TimelineEvents(this.overlay, this.onClose);

  final TurnRouteMapOverlay overlay;
  final ValueChanged<int?> onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final plan = overlay.preview;
    final first = _eventsFor(plan, l10n);
    final second = _eventsFor(plan.secondary!, l10n);
    final turns = {...first.keys, ...second.keys}.toList()..sort();
    void cancel() => onClose(null);
    return MapGamepadRegion(
      priority: MapGamepadPriority.modal,
      section: MapHudSection.globalActions,
      onCancel: cancel,
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): cancel},
        child: ColoredBox(
          color: const Color(0x55000000),
          child: SafeArea(
            minimum: const EdgeInsets.all(8),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: AonwModalSurface(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _header(context, cancel),
                      Flexible(
                        child: SingleChildScrollView(
                          primary: false,
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                          child: Column(
                            spacing: AonwSpacing.xs,
                            children: [
                              for (final turn in turns)
                                _row(l10n, turn, first[turn], second[turn]),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, VoidCallback cancel) => Padding(
    padding: const EdgeInsets.all(AonwSpacing.sm),
    child: Row(
      children: [
        Expanded(
          child: Text(
            context.aonwL10n.routeTimelineEvents,
            style: AonwTextStyles.bodyStrong.copyWith(fontSize: 15),
          ),
        ),
        IconButton(
          key: const ValueKey('route-timeline-events-close'),
          autofocus: true,
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: cancel,
          icon: const Icon(Icons.close_rounded),
        ),
      ],
    ),
  );

  Widget _row(
    AonwLocalizations l10n,
    int turn,
    List<_RouteEvent>? first,
    List<_RouteEvent>? second,
  ) {
    final current = overlay.preview.simulationTurn == turn;
    final past = turn < overlay.preview.firstTurn;
    return Semantics(
      selected: current,
      child: TextButton(
        key: ValueKey(('route-timeline-event', turn)),
        style: TextButton.styleFrom(
          backgroundColor: current
              ? AonwColorTokens.brand.withValues(alpha: .14)
              : AonwColorTokens.chipSurfaceDim.withValues(alpha: .38),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: past ? null : () => onClose(turn),
        child: Column(
          spacing: AonwSpacing.xs,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    past
                        ? '${l10n.activityTurn(turn)} · ${l10n.routeTimelinePast}'
                        : l10n.activityTurn(turn),
                    style: AonwTextStyles.bodyStrong.copyWith(
                      color: past
                          ? AonwColorTokens.textSecondary
                          : AonwColorTokens.brandLight,
                    ),
                  ),
                ),
                if (!past)
                  Icon(
                    current ? Icons.check_rounded : Icons.chevron_right_rounded,
                    size: 18,
                  ),
              ],
            ),
            if (first != null)
              _route(l10n.routeMapNumber(overlay.number), first, false),
            if (second != null)
              _route(
                l10n.routeMapNumber(overlay.comparison!.number),
                second,
                true,
              ),
          ],
        ),
      ),
    );
  }

  Widget _route(String label, List<_RouteEvent> events, bool secondary) {
    final color = secondary
        ? MapPalette.routeSecondary
        : MapPalette.withdrawalTarget;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AonwSpacing.xs,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Icon(
            secondary ? Icons.square_rounded : Icons.circle,
            size: 11,
            color: color,
          ),
        ),
        Expanded(
          child: Wrap(
            runSpacing: AonwSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AonwSpacing.sm,
            children: [
              Text(
                label,
                style: AonwTextStyles.bodyStrong.copyWith(color: color),
              ),
              for (final event in events)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AonwSpacing.xs,
                  children: [
                    Icon(
                      event.icon,
                      size: 14,
                      color: AonwColorTokens.textSecondary,
                    ),
                    Flexible(
                      child: Text(event.label, style: AonwTextStyles.bodySmall),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

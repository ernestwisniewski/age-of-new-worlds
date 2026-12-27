part of 'turn_route_comparison.dart';

/// Numbers identify destinations across priority changes, not their rank.
final class TurnRouteChoices extends StatelessWidget {
  const TurnRouteChoices({
    required this.preview,
    required this.alternatives,
    required this.ranked,
    required this.priority,
    required this.onPrioritize,
    required this.optionsScroll,
    required this.onChoose,
    super.key,
  });

  final TurnRouteComparison preview;
  final List<TurnRouteAlternative> alternatives;
  final List<TurnRouteAlternative> ranked;
  final TurnRoutePriority priority;
  final ScrollController optionsScroll;
  final ValueChanged<TurnRoutePriority> onPrioritize;
  final ValueChanged<TurnRouteAlternative> onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final paired =
        MediaQuery.sizeOf(context).width >= 762 &&
        MediaQuery.textScalerOf(context).scale(12) <= 15;
    final compareAcross =
        MediaQuery.sizeOf(context).width >= 490 &&
        MediaQuery.textScalerOf(context).scale(14) <= 15;
    final current = preview.alternative;
    final numbers = {for (final (i, plan) in alternatives.indexed) plan: i + 1};
    final options = _options(l10n, numbers);
    final selection = l10n.routeSelected(numbers[current]!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AonwSpacing.md,
      children: [
        _Priorities(priority, onPrioritize),
        if (paired)
          _columns(context, l10n, options, selection)
        else ...[
          if (compareAcross)
            preview._sideBySide(preview._summaries(l10n))
          else
            preview._current(l10n),
          _heading(l10n.routeAlternatives(ranked.length), selection),
          if (ranked.length > 3) _details(l10n, compareAcross),
          options,
          if (ranked.length <= 3) _details(l10n, compareAcross),
        ],
        Text(l10n.routePriorityHint, style: AonwTextStyles.bodySmall),
      ],
    );
  }

  Widget _columns(
    BuildContext context,
    AonwLocalizations l10n,
    Widget options,
    String selection,
  ) {
    final available = MediaQuery.sizeOf(context).height - 282;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Expanded(
          flex: 10,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AonwSpacing.sm,
            children: [
              _heading(l10n.routeAlternatives(ranked.length)),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: available.clamp(250, 380),
                ),
                child: SingleChildScrollView(
                  controller: optionsScroll,
                  primary: false,
                  child: options,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 11,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AonwSpacing.sm,
            children: [_heading(selection), preview],
          ),
        ),
      ],
    );
  }

  Widget _heading(String label, [String? selection]) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AonwSpacing.sm,
    children: [
      Text(label, style: AonwTextStyles.cardTitle),
      if (selection != null)
        Text(
          selection,
          style: AonwTextStyles.bodyStrong.copyWith(
            color: MapPalette.withdrawalTarget,
          ),
        ),
    ],
  );

  Widget _details(AonwLocalizations l10n, bool compareAcross) => Semantics(
    key: compareAcross ? null : const ValueKey('turn-route-proposed'),
    liveRegion: true,
    child: Column(
      spacing: AonwSpacing.sm,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!compareAcross)
          Text(
            l10n.saferRouteLower,
            style: AonwTextStyles.bodyStrong.copyWith(
              color: MapPalette.withdrawalTarget,
            ),
          ),
        preview._advice(l10n),
        preview._inset(),
      ],
    ),
  );

  Widget _options(
    AonwLocalizations l10n,
    Map<TurnRouteAlternative, int> numbers,
  ) => Column(
    spacing: AonwSpacing.sm,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [for (final plan in ranked) _option(l10n, plan, numbers[plan]!)],
  );

  Widget _option(
    AonwLocalizations l10n,
    TurnRouteAlternative plan,
    int number,
  ) {
    final selected = plan == preview.alternative;
    final accent = selected
        ? MapPalette.withdrawalTarget
        : AonwColorTokens.textPrimary;
    return _selectable(
      selected: selected,
      onTap: () => onChoose(plan),
      background: selected
          ? MapPalette.withdrawalBacking
          : AonwColorTokens.card,
      outline: selected ? accent : null,
      child: Padding(
        // Keep focus nodes in visual order when ranking changes. The
        // destination identifies the content, not the position in the list.
        key: ValueKey(('turn-route-option', plan.target)),
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AonwSpacing.sm,
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? accent : AonwColorTokens.textSecondary,
              size: 18,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AonwSpacing.xs,
                children: [
                  _name(l10n, plan, number, accent),
                  preview._metrics(
                    l10n,
                    plan.proposedTurns,
                    plan.proposedCostUnits,
                  ),
                  Text(
                    l10n.routeNearDanger(plan.nearDangerStops),
                    style: AonwTextStyles.bodySmall,
                  ),
                  Text(
                    plan.changedTarget
                        ? l10n.routeTargetDistance(plan.targetDistance)
                        : l10n.routeSameTarget,
                    style: AonwTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _name(
    AonwLocalizations l10n,
    TurnRouteAlternative plan,
    int number,
    Color ink,
  ) => Wrap(
    spacing: AonwSpacing.sm,
    children: [
      Text(
        '$number. ${preview._destination(l10n, plan.target)}',
        style: AonwTextStyles.bodyStrong.copyWith(color: ink),
      ),
      if (plan == ranked.first)
        Text(
          l10n.routeRecommended,
          style: AonwTextStyles.bodyStrong.copyWith(
            color: AonwColorTokens.warning,
          ),
        ),
    ],
  );
}

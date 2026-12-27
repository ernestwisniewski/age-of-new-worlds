part of 'turn_route_comparison.dart';

/// Each priority is a button with its own keyboard and gamepad target.
final class _Priorities extends StatelessWidget {
  const _Priorities(this.priority, this.onSelect);

  final TurnRoutePriority priority;
  final ValueChanged<TurnRoutePriority> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final width =
        (MediaQuery.sizeOf(context).width - 64).clamp(0, 820) *
        12 /
        MediaQuery.textScalerOf(context).scale(12);
    final stacked = width < 255;
    final showIcons = stacked || width >= 426;
    final labels = [
      l10n.routePrioritySafety,
      l10n.routePrioritySpeed,
      l10n.routePriorityCost,
    ];
    final buttons = [
      for (final item in TurnRoutePriority.values)
        _button(labels[item.index], item, showIcons),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.routePriorityLabel,
      child: stacked
          ? Column(
              spacing: AonwSpacing.xs,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: buttons,
            )
          : IntrinsicHeight(
              child: Row(
                spacing: AonwSpacing.xs,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (width > 570)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(right: AonwSpacing.md),
                        child: Text(
                          l10n.routePriorityLabel,
                          style: AonwTextStyles.cardTitle,
                        ),
                      ),
                    ),
                  for (final (i, button) in buttons.indexed)
                    Expanded(
                      flex: showIcons ? 1 : _labelWidth(context, labels[i]),
                      child: button,
                    ),
                ],
              ),
            ),
    );
  }

  // On compact screens the longest label varies with the language.
  int _labelWidth(BuildContext context, String label) =>
      16 +
      TextPainter.computeWidth(
        text: TextSpan(text: label, style: AonwTextStyles.bodyStrong),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      ).ceil();

  Widget _button(String label, TurnRoutePriority item, bool showIcons) {
    final icon = switch (item) {
      TurnRoutePriority.safety => Icons.shield_outlined,
      TurnRoutePriority.speed => Icons.speed_rounded,
      TurnRoutePriority.cost => Icons.directions_walk_rounded,
    };
    final selected = item == priority;
    final ink = selected
        ? AonwColorTokens.background
        : AonwColorTokens.textPrimary;
    return _selectable(
      key: ValueKey(('turn-route-priority', item.name)),
      selected: selected,
      onTap: () => onSelect(item),
      background: selected
          ? AonwColorTokens.warning
          : AonwColorTokens.cardAccent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.all(AonwSpacing.xs),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AonwSpacing.xs,
            children: [
              if (showIcons) Icon(icon, size: 18, color: ink),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AonwTextStyles.bodyStrong.copyWith(color: ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _selectable({
  Key? key,
  required bool selected,
  required VoidCallback onTap,
  required Color background,
  required Widget child,
  Color? outline,
}) => Semantics(
  key: key,
  container: true,
  button: true,
  selected: selected,
  inMutuallyExclusiveGroup: true,
  child: Material(
    color: background,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AonwRadii.panel),
      side: BorderSide(color: outline ?? AonwMapStyle.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(onTap: onTap, child: child),
  ),
);

part of 'city_selection_panel.dart';

final class _CityManagementControls extends StatelessWidget {
  const _CityManagementControls({
    required this.mode,
    required this.expansionAvailable,
    required this.enabled,
    required this.onStart,
    required this.onCancel,
    this.showActions = true,
  });

  final CityManagementMode? mode;
  final bool expansionAvailable;
  final bool enabled;
  final ValueChanged<CityManagementMode> onStart;
  final VoidCallback onCancel;
  final bool showActions;

  VoidCallback? get _startWorkedHexes =>
      enabled ? () => onStart(CityManagementMode.workedHexes) : null;

  VoidCallback? get _startExpansion => enabled && expansionAvailable
      ? () => onStart(CityManagementMode.expansion)
      : null;

  VoidCallback? get _cancel => enabled ? onCancel : null;

  List<Widget> toolbarActions(BuildContext context) {
    final copy = CityCopy.of(context);
    if (mode != null) {
      final live = AonwHudFrame.reservesMenu(context);
      return [
        AonwToolbarButton(
          key: const ValueKey('cancel-city-management'),
          label: live ? copy.text(CityText.finish) : null,
          tooltip: copy.text(CityText.managementCancel),
          icon: live
              ? AonwToolbarIconData.checkCircle
              : AonwToolbarIconData.close,
          prominent: live,
          selected: !live,
          danger: !live,
          showLabel: true,
          onPressed: _cancel,
        ),
      ];
    }
    return [
      AonwToolbarButton(
        key: const ValueKey('start-worked-hex-management'),
        label: context.aonwL10n.selectionAction('tiles'),
        tooltip: copy.text(CityText.workedHexSelect),
        icon: AonwToolbarIconData.workedHexes,
        onPressed: _startWorkedHexes,
      ),
      AonwToolbarButton(
        key: const ValueKey('start-expansion-management'),
        label: context.aonwL10n.selectionAction('expand'),
        tooltip: copy.text(CityText.expansionSelect),
        icon: AonwToolbarIconData.growth,
        onPressed: _startExpansion,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final copy = CityCopy.of(context);
    final activeMode = mode;
    if (activeMode != null) {
      final hint = activeMode == CityManagementMode.workedHexes
          ? CityText.workedHexHint
          : CityText.expansionHint;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            copy.text(hint),
            style: AonwTextStyles.bodyStrong.copyWith(
              color: AonwColorTokens.brandLight,
            ),
          ),
          if (showActions)
            OutlinedButton.icon(
              key: const ValueKey('cancel-city-management'),
              onPressed: _cancel,
              icon: const Icon(Icons.close),
              label: Text(copy.text(CityText.managementCancel)),
            ),
        ],
      );
    }
    if (!showActions) return const SizedBox.shrink();
    return Wrap(
      spacing: AonwSpacing.xs,
      runSpacing: AonwSpacing.xs,
      children: [
        FilledButton.icon(
          key: const ValueKey('start-worked-hex-management'),
          onPressed: _startWorkedHexes,
          icon: const Icon(Icons.grid_view),
          label: Text(copy.text(CityText.workedHexSelect)),
        ),
        OutlinedButton.icon(
          key: const ValueKey('start-expansion-management'),
          onPressed: _startExpansion,
          icon: const Icon(Icons.open_in_full),
          label: Text(copy.text(CityText.expansionSelect)),
        ),
      ],
    );
  }
}

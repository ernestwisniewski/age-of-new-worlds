part of 'worker_panel.dart';

final class _WorkerRoadPicker extends StatelessWidget {
  const _WorkerRoadPicker({
    required this.state,
    required this.options,
    required this.selected,
    required this.enabled,
    required this.onAction,
    required this.onOpenChanged,
    required this.showDecisionActions,
  });

  final WorkerState state;
  final WorkerOptionsView options;
  final RoadPlanView selected;
  final bool enabled;
  final ValueChanged<WorkerActionView> onAction;
  final ValueChanged<bool> onOpenChanged;
  final bool showDecisionActions;

  @override
  Widget build(BuildContext context) {
    if (!options.roadPlans.contains(selected)) return const SizedBox.shrink();
    final l10n = context.aonwL10n;
    return Column(
      key: const ValueKey('worker-road-preview'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AonwSpacing.sm,
      children: [
        _destination(context),
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${l10n.turnCountLabel(selected.turns)} · ${l10n.workerRoadSegments(selected.buildHexes.length)}',
                style: AonwTextStyles.bodyStrong,
              ),
              Text(
                l10n.empireRoadBenefit(selected.gold, selected.supply),
                style: AonwTextStyles.body.copyWith(
                  color: AonwColorTokens.brandLight,
                ),
              ),
            ],
          ),
        ),
        Text(l10n.workerRoadSafety, style: AonwTextStyles.body),
        if (showDecisionActions) ...[
          WorkerImprovementConfirmation(
            state: state,
            enabled: enabled,
            onAction: onAction,
          ),
          TextButton(
            onPressed: enabled ? () => onOpenChanged(false) : null,
            child: Text(l10n.cancelDialog),
          ),
        ],
      ],
    );
  }

  Widget _destination(BuildContext context) {
    final l10n = context.aonwL10n;
    if (options.roadPlans.length == 1) {
      return Text(
        l10n.workerRoadActive(selected.destinationName),
        style: AonwTextStyles.cardTitle,
      );
    }
    return Semantics(
      label: l10n.workerRoadChoose,
      child: DropdownButton<RoadPlanView>(
        key: const ValueKey('worker-road-destination'),
        isExpanded: true,
        value: selected,
        itemHeight: null,
        menuMaxHeight: MediaQuery.sizeOf(context).height * .6,
        dropdownColor: AonwColorTokens.surface,
        borderRadius: BorderRadius.circular(AonwRadii.button),
        iconEnabledColor: AonwColorTokens.brand,
        style: AonwTextStyles.commandLabel.copyWith(
          color: AonwColorTokens.brandLight,
        ),
        items: [
          for (final option in options.roadPlans)
            DropdownMenuItem(
              key: ValueKey(('worker-road-target', option.destination)),
              value: option,
              child: Text(
                '${option.destinationName} · ${l10n.turnCountLabel(option.turns)}',
              ),
            ),
        ],
        selectedItemBuilder: (context) => [
          for (final option in options.roadPlans)
            Container(
              constraints: const BoxConstraints(
                minHeight: kMinInteractiveDimension,
              ),
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.workerRoadActive(option.destinationName),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: enabled ? _select : null,
      ),
    );
  }

  void _select(RoadPlanView? plan) {
    if (plan == null || plan == selected) return;
    onAction(PreviewRoadPlanActionView(unitId: options.unitId, plan: plan));
  }
}

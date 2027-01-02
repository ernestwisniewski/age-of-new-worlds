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
        if (options.bypassReview case final review?) ...[
          _BypassReviewSummary(review: review),
          Text(l10n.workerBypassAlternative, style: AonwTextStyles.bodyStrong),
        ],
        _destination(context),
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_summary(l10n), style: AonwTextStyles.bodyStrong),
              for (final benefit in _benefits(l10n))
                Text(
                  benefit,
                  style: AonwTextStyles.body.copyWith(
                    color: AonwColorTokens.brandLight,
                  ),
                ),
            ],
          ),
        ),
        Text(
          WorkerCopy.of(context).roadSafety(selected),
          style: AonwTextStyles.body,
        ),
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

  String _summary(AonwLocalizations l10n) {
    final time = WorkerCopy.fromLocalizations(l10n).roadTime(selected);
    if (selected.repair != null) return time;
    return '$time · ${l10n.workerRoadSegments(selected.buildHexes.length)}';
  }

  List<String> _benefits(AonwLocalizations l10n) => selected.repair != null
      ? WorkerCopy.fromLocalizations(l10n).repairBenefits(selected)
      : [
          if (selected.bypass != null)
            l10n.workerBypassRestored(selected.restoredUnits),
          if (selected.bypass == null ||
              selected.gold > 0 ||
              selected.supply > 0)
            l10n.empireRoadBenefit(selected.gold, selected.supply),
        ];

  Key _targetKey(RoadPlanView option) {
    if (option.repair case final site?) {
      return ValueKey((
        option.fieldRepair == null
            ? 'worker-repair-target'
            : 'worker-improvement-repair-target',
        site,
      ));
    }
    return option.bypass == null
        ? ValueKey(('worker-road-target', option.destination!))
        : ValueKey(('worker-bypass-target', option.bypass!));
  }

  Widget _destination(BuildContext context) {
    final l10n = context.aonwL10n;
    final copy = WorkerCopy.fromLocalizations(l10n);
    if (options.roadPlans.length == 1) {
      return Text(copy.roadTarget(selected), style: AonwTextStyles.cardTitle);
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
              key: _targetKey(option),
              value: option,
              child: Text(
                [
                  if (option.destination != null && option.bypass == null)
                    option.destinationName
                  else
                    copy.roadTarget(option),
                  copy.roadTime(option),
                  if (option.bypass != null)
                    l10n.workerBypassRestored(option.restoredUnits),
                ].join(' · '),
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
                copy.roadTarget(option),
                maxLines: option.repair == null ? 2 : null,
                overflow: option.repair == null ? TextOverflow.ellipsis : null,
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

final class _BypassReviewSummary extends StatelessWidget {
  const _BypassReviewSummary({required this.review});

  final BypassReviewView review;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return Column(
      key: const ValueKey('worker-bypass-review'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AonwSpacing.xs,
      children: [
        Text(
          l10n.workerBypassReason(review.reason.name),
          style: AonwTextStyles.body,
        ),
        Text(l10n.workerBypassCurrent, style: AonwTextStyles.bodyStrong),
        Text(
          [
            l10n.turnCountLabel(review.turns),
            l10n.workerRoadSegments(review.segments),
            l10n.workerBypassRestored(review.restoredUnits),
          ].join(' · '),
          style: AonwTextStyles.body,
        ),
      ],
    );
  }
}

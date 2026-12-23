part of 'worker_panel.dart';

final class _WorkerImprovementSelection extends StatelessWidget {
  const _WorkerImprovementSelection({
    required this.state,
    this.readOnly = false,
    required this.options,
    required this.enabled,
    required this.onOpenChanged,
    required this.onPreview,
    required this.onAction,
    required this.showDecisionActions,
    required this.showCommands,
  });

  final bool readOnly;
  final WorkerState state;
  final WorkerOptionsView options;
  final bool enabled;
  final ValueChanged<bool> onOpenChanged;
  final ValueChanged<FieldImprovementKind> onPreview;
  final ValueChanged<WorkerActionView> onAction;
  final bool showDecisionActions;
  final bool showCommands;

  @override
  Widget build(BuildContext context) {
    final copy = WorkerCopy.of(context);
    return CallbackShortcuts(
      bindings: {
        if (enabled && state.actionsOpen)
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              onOpenChanged(false),
      },
      child: Wrap(
        spacing: AonwSpacing.sm,
        runSpacing: AonwSpacing.sm,
        children: [
          if (showCommands &&
              (!state.actionsOpen || showDecisionActions || readOnly))
            _toggle(copy),
          if (state.actionsOpen) ..._choices(context, copy),
        ],
      ),
    );
  }

  Widget _toggle(WorkerCopy copy) => OutlinedButton.icon(
    key: const ValueKey('worker-actions-toggle'),
    onPressed: enabled ? () => onOpenChanged(!state.actionsOpen) : null,
    icon: Icon(state.actionsOpen ? Icons.close : Icons.handyman_outlined),
    label: Text(
      copy.text(
        state.actionsOpen ? WorkerText.closeActions : WorkerText.openActions,
      ),
    ),
  );

  List<Widget> _choices(BuildContext context, WorkerCopy copy) => [
    for (final option in options.improvements)
      _improvement(context, copy, option),
    if (showDecisionActions)
      WorkerImprovementConfirmation(
        state: state,
        enabled: enabled,
        readOnly: readOnly,
        onAction: onAction,
      ),
    if (options.blockedImprovements.isNotEmpty ||
        options.roadRejectionCode != null)
      _BlockedImprovements(
        key: ValueKey((
          options.unitId,
          options.coordinate,
          options.improvements.isEmpty,
        )),
        options: options,
      ),
  ];

  Widget _improvement(
    BuildContext context,
    WorkerCopy copy,
    WorkerImprovementOptionView option,
  ) {
    final selected = state.previewedImprovement == option.improvement;
    if (option.yieldDelta != null || option.recommended) {
      return _WorkerImprovementCard(
        option: option,
        selected: selected,
        onPressed: enabled ? () => onPreview(option.improvement) : null,
      );
    }
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      child: OutlinedButton.icon(
        key: ValueKey(('worker-improvement', option.improvement)),
        style: selected
            ? OutlinedButton.styleFrom(
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.onPrimaryContainer,
              )
            : null,
        icon: Icon(selected ? Icons.check_circle : Icons.circle_outlined),
        onPressed: enabled ? () => onPreview(option.improvement) : null,
        label: Text(
          '${copy.text(WorkerText.selectImprovement)} '
          '${copy.improvement(option.improvement.name)} (${option.buildTurns})',
        ),
      ),
    );
  }
}

/// Keep the legal choices first. A shared requirement is explained once,
/// even if most of the ruleset's improvements are unavailable on this hex.
final class _BlockedImprovements extends StatelessWidget {
  const _BlockedImprovements({required this.options, super.key});

  final WorkerOptionsView options;

  @override
  Widget build(BuildContext context) {
    final copy = WorkerCopy.of(context);
    final groups = <WorkerImprovementBlockView, List<FieldImprovementKind>>{};
    final blocked =
        options.blockedImprovements.length +
        (options.roadRejectionCode == null ? 0 : 1);
    for (final item in options.blockedImprovements) {
      (groups[item.reason] ??= []).add(item.improvement);
    }
    return ExpansionTile(
      key: const ValueKey('worker-blocked-improvements'),
      initiallyExpanded: options.improvements.isEmpty,
      tilePadding: const EdgeInsets.symmetric(horizontal: AonwSpacing.sm),
      childrenPadding: const EdgeInsets.symmetric(horizontal: AonwSpacing.sm),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      title: Text(
        '${copy.text(WorkerText.blocked)} ($blocked)',
        style: AonwTextStyles.bodyStrong,
      ),
      children: [
        if (options.roadRejectionCode case final reason?)
          Padding(
            padding: const EdgeInsets.only(bottom: AonwSpacing.md),
            child: Text(
              copy.failure(WorkerFailureView.rejected(reason)),
              key: const ValueKey('worker-road-blocked'),
              style: AonwTextStyles.bodyStrong.copyWith(
                color: AonwColorTokens.warning,
              ),
            ),
          ),
        for (final entry in groups.entries)
          _group(copy, entry.key, entry.value),
      ],
    );
  }

  Widget _group(
    WorkerCopy copy,
    WorkerImprovementBlockView reason,
    List<FieldImprovementKind> improvements,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: AonwSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AonwSpacing.xs,
      children: [
        Text(
          copy.blocked(reason),
          key: ValueKey(('worker-blocked-reason', reason)),
          style: AonwTextStyles.bodyStrong.copyWith(
            color: AonwColorTokens.warning,
          ),
        ),
        Wrap(
          spacing: AonwSpacing.xs,
          runSpacing: AonwSpacing.xs,
          children: [
            for (final kind in improvements)
              Semantics(
                key: ValueKey(('worker-blocked', kind)),
                enabled: false,
                child: _ImprovementTag(
                  label: copy.improvement(kind.name),
                  color: AonwColorTokens.textSecondary,
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

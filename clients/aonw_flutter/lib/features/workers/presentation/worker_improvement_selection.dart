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
  ];

  Widget _improvement(
    BuildContext context,
    WorkerCopy copy,
    WorkerImprovementOptionView option,
  ) {
    final selected = state.previewedImprovement == option.improvement;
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

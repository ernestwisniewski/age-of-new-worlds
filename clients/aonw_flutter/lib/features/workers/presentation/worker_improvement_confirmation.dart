import 'package:flutter/material.dart';

import '../application/worker_state.dart';
import '../read_model/worker_view.dart';
import 'worker_copy.dart';

/// One confirmation control shared by the inline editor and the map dock.
/// The action always carries the current option's unit and improvement identity.
final class WorkerImprovementConfirmation extends StatelessWidget {
  const WorkerImprovementConfirmation({
    required this.state,
    required this.onAction,
    this.enabled = true,
    this.readOnly = false,
    super.key,
  });

  final WorkerState state;
  final ValueChanged<WorkerActionView> onAction;
  final bool enabled;
  final bool readOnly;

  bool get _acceptsInput =>
      enabled && !readOnly && !state.loading && !state.commandPending;

  @override
  Widget build(BuildContext context) {
    final options = state.options;
    final kind = state.previewedImprovement;
    final selected = options?.improvements
        .where((option) => option.improvement == kind)
        .firstOrNull;
    if (!state.actionsOpen ||
        options == null ||
        kind == null ||
        options.unitId != state.unitId ||
        selected == null) {
      return const SizedBox.shrink();
    }
    final copy = WorkerCopy.of(context);
    final label = copy.text(WorkerText.confirmImprovement);
    final fullLabel = '$label · ${copy.improvement(kind.name)}';
    final button = OutlinedButton.icon(
      key: const ValueKey('worker-improvement-confirm'),
      onPressed: _acceptsInput
          ? () => onAction(
              ConfirmWorkerImprovementActionView(
                unitId: options.unitId,
                improvement: kind,
              ),
            )
          : null,
      icon: const Icon(Icons.check_circle_outline),
      label: Text(fullLabel),
    );
    final delta = selected.yieldDelta;
    if (delta == null) return button;
    return Tooltip(
      message: [
        fullLabel,
        copy.buildTime(selected.buildTurns),
        ...copy.benefits(delta),
      ].join(' · '),
      child: button,
    );
  }
}
